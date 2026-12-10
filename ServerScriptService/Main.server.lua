local handlers={}
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Players = game:GetService('Players')
local HttpService = game:GetService('HttpService')
local Services = script.Parent.Services
local PlayerData = require(Services.PlayerDataService)
local Mastery = require(Services.MasteryService)
local Review = require(Services.ReviewService)
local Items = require(Services.ItemService)
local Selector = require(Services.AdaptiveSelector)
local Support = require(Services.PracticeSupport)
local PatternFeedback = require(Services.ReasoningFeedback).new(Items,require(Services.ScoringService).parseNumber)
local Sessions = require(Services.TaskSessionService).new(
	Items, require(Services.ScoringService),
	function(player,attempt)
        local snapshot=Mastery.recordAttempt(player,attempt)
        attempt.patternFeedback=PatternFeedback.feedback(PlayerData.get(player),Items.getById(attempt.itemId),attempt)
        return snapshot
    end, function() return HttpService:GenerateGUID(false) end,
	{read=PlayerData.getPracticeProgress,select=PlayerData.setActivePracticeScope,
	 summary=function(player,scope,answered)
	  local summary=Support.summary(PlayerData.get(player),scope,answered)
	  for _,row in ipairs(summary.skills) do
	   local item=Items.candidates("skill:"..row.skillId)[1]; row.label=item and item.skillLabel or row.skillId
	  end
	  return summary
	 end},
	{choose=function(player,scope,position)
		return Selector.choose(Items.candidates(scope,position),PlayerData.get(player),Mastery.getModelSnapshot(player),os.time(),position)
	end,log=function(player,decision,attemptId,scope)
		local profile=PlayerData.get(player)
		decision.attemptId,decision.scopeId=attemptId,scope
		profile.selectionLog=profile.selectionLog or {}
		table.insert(profile.selectionLog,decision)
		if #profile.selectionLog>Selector.MAX_LOG then table.remove(profile.selectionLog,1) end
		PlayerData.requestSave(player)
	end},Support)
local Remotes = ReplicatedStorage:WaitForChild('Remotes')
local Assessment = require(Services.AssessmentService).new(Items,require(Services.ScoringService),PlayerData,function() return HttpService:GenerateGUID(false) end)
local Bookshop=require(Services.BookshopService)
task.spawn(function() Bookshop.start(PlayerData,Assessment) end)
local Telemetry=require(Services.TelemetryService).new(PlayerData,function() return HttpService:GenerateGUID(false) end)
local limits = {}
local function guard(player, channel)
	if not PlayerData.isReady(player) then return {status='unavailable', message='Your practice session is loading. Please retry.'} end
	local id, now = player.UserId, os.clock()
	limits[id] = limits[id] or {}
	if now - (limits[id][channel] or -math.huge) < 0.2 then return {status='busy', message='Please wait a moment, then retry.'} end
	limits[id][channel] = now
end
local function loadPlayer(player)
 PlayerData.load(player)
 if PlayerData.isReady(player) then Telemetry.begin(player);Telemetry.record(player,'session_started') end
end
Players.PlayerAdded:Connect(loadPlayer)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(loadPlayer, player) end
Players.PlayerRemoving:Connect(function(player) Telemetry.remove(player); Sessions.remove(player); Assessment.remove(player); limits[player.UserId] = nil end)
handlers[Remotes.RequestItem] = function(player)
	if PlayerData.isReady(player) and Assessment.active(player) then return {status='unavailable',message='Finish your current assessment before opening practice.'} end
	return guard(player, 'request') or Sessions.request(player)
end
local catalogRemote = Instance.new('RemoteFunction')
catalogRemote.Name = 'GetPracticeCatalog'
catalogRemote.Parent = Remotes
handlers[catalogRemote] = function(player)
	local errorResult=guard(player, 'catalog')
	if errorResult then return errorResult end
	local groups,activeScope=PlayerData.getPracticeProgress(player)
	local positions={}
	for scopeId,row in pairs(groups) do positions[scopeId]=row.position end
	return {status='catalog', subjects=Items.getCatalog(), positions=positions,
		activeScope=activeScope, persistent=PlayerData.isPersistent(player),profileKind=PlayerData.profileKind()}
end
local selectRemote = Instance.new('RemoteFunction')
selectRemote.Name = 'SelectPracticeModule'
selectRemote.Parent = Remotes
handlers[selectRemote] = function(player, scopeId)
	if PlayerData.isReady(player) and Assessment.active(player) then return {status='unavailable',message='Finish your current assessment before opening practice.'} end
	return guard(player, 'select') or Sessions.select(player, scopeId)
end
handlers[Remotes.SubmitAnswer] = function(player, payload)
	if PlayerData.isReady(player) and Assessment.active(player) then return {status='unavailable',message='Finish your current assessment before opening practice.'} end
	return guard(player, 'submit') or Sessions.submit(player, payload)
end
handlers[Remotes.GetMasterySnapshot] = function(player)
	local errorResult = guard(player, 'snapshot')
	if errorResult then return errorResult end
	return Mastery.getSnapshot(player)
end
local evidenceRemote = Instance.new('RemoteFunction')
evidenceRemote.Name = 'GetEvidenceSnapshot'
evidenceRemote.Parent = Remotes
handlers[evidenceRemote] = function(player)
	local errorResult = guard(player, 'evidence')
	if errorResult then return errorResult end
	return Mastery.getEvidenceSnapshot(player)
end
local modelRemote = Instance.new('RemoteFunction')
modelRemote.Name = 'GetModelSnapshot'
modelRemote.Parent = Remotes
handlers[modelRemote] = function(player)
	local errorResult = guard(player, 'models')
	if errorResult then return errorResult end
	return Mastery.getModelSnapshot(player)
end
local historyRemote = Instance.new('RemoteFunction')
historyRemote.Name = 'GetSkillHistorySnapshot'
historyRemote.Parent = Remotes
handlers[historyRemote] = function(player)
	local errorResult=guard(player,'skillHistory')
	if errorResult then return errorResult end
	return Mastery.getSkillHistorySnapshot(player)
end
local hintRemote = Instance.new('RemoteFunction')
hintRemote.Name = 'RequestHint'
hintRemote.Parent = Remotes
handlers[hintRemote] = function(player, attemptId, level)
	local errorResult = guard(player, 'hint')
	if errorResult then return errorResult end
	if Assessment.active(player) then return {status='unavailable',message='Hints are off during your current assessment.'} end
	return Sessions.requestHint(player, attemptId, level)
end
local reviewSnapshotRemote = Instance.new('RemoteFunction')
reviewSnapshotRemote.Name = 'GetReviewSnapshot'
reviewSnapshotRemote.Parent = Remotes
handlers[reviewSnapshotRemote] = function(player)
	if PlayerData.isReady(player) and Assessment.active(player) then return {status='unavailable',message='Flashcards are off during your current assessment.'} end
	return guard(player, 'reviewSnapshot') or Review.snapshot(player)
end
local reviewMutationRemote = Instance.new('RemoteFunction')
reviewMutationRemote.Name = 'MutateReview'
reviewMutationRemote.Parent = Remotes
handlers[reviewMutationRemote] = function(player, payload)
	if PlayerData.isReady(player) and Assessment.active(player) then return {status='unavailable',message='Flashcards are off during your current assessment.'} end
	return guard(player, 'reviewMutation') or Review.mutate(player,payload,Sessions.isCurrentItem)
end

-- Only the requesting learner's bounded decision history is returned
local selectionLogRemote = Instance.new('RemoteFunction')
selectionLogRemote.Name = 'GetAdaptiveSelectionLog'
selectionLogRemote.Parent = Remotes
handlers[selectionLogRemote] = function(player)
 local errorResult=guard(player,'selectionLog')
 if errorResult then return errorResult end
 return {status='ok',decisions=PlayerData.get(player).selectionLog or {}}
end


local assessmentRemote=Instance.new('RemoteFunction')
assessmentRemote.Name='Assessment';assessmentRemote.Parent=Remotes
handlers[assessmentRemote] =function(player,payload)
 return guard(player,'assessment') or Assessment.call(player,payload)
end



local onboardingRemote=Instance.new('RemoteFunction')
onboardingRemote.Name='Onboarding';onboardingRemote.Parent=Remotes
local onboardingCall=require(Services.OnboardingService).new(PlayerData,function(player) return Assessment.active(player) end,Items,function(player,scope) return Sessions.select(player,scope) end)
handlers[onboardingRemote] =function(player,payload)
 return guard(player,'onboarding') or onboardingCall(player,payload)
end

-- Wrap validated interaction endpoints. Never log private notebook text or answer keys.
local observed={RequestItem=true,SelectPracticeModule=true,SubmitAnswer=true,RequestHint=true,MutateReview=true,Assessment=true,Onboarding=true}
local allowed={action=true,attemptId=true,sessionId=true,number=true,nextNumber=true,response=true,marked=true,format=true,section=true,minutes=true,itemId=true,step=true}
for _,remote in ipairs(Remotes:GetChildren()) do
 if observed[remote.Name] and remote:IsA('RemoteFunction') then
  local handler=handlers[remote]
  remote.OnServerInvoke=function(player,...)
   local args={...}
   local result=handler(player,...)
   if PlayerData.isReady(player) and type(result)=='table' and result.status~='busy' then
    local input=args[1]
    if not (remote.Name=='Assessment' and type(input)=='table' and (input.action=='status' or input.action=='history')) then
     local data={status=result.status}
     if type(input)=='table' then for k,v in pairs(input) do if allowed[k] and (type(v)=='number' or type(v)=='boolean' or type(v)=='string' and #v<=256) then data[k]=v end end
     elseif type(input)=='string' and #input<=64 then data.argument=input end
     for _,k in ipairs({'attemptId','sessionId','itemId','scopeId','position','total','correct','hintUsed','hintLevel','satEligible','reason','format'}) do
      local v=result[k];if type(v)=='string' or type(v)=='number' or type(v)=='boolean' then data[k]=v end
     end
     if remote.Name=='RequestHint' then data.level=args[2] end
     if result.status=='complete' and result.rows then
      data.rows={} for _,row in ipairs(result.rows) do table.insert(data.rows,{itemId=row.itemId,skillId=row.skillId,response=row.response,correct=row.correct}) end
     end
     Telemetry.record(player,remote.Name,data)
    end
   end
   return result
  end
 elseif handlers[remote] then remote.OnServerInvoke=handlers[remote]
 end
end
local buildWorksheet=require(Services.PaperExport)
local Worksheets=require(Services.WorksheetPlanner)
local paperExport=Instance.new('RemoteFunction')
paperExport.Name='ExportWorksheet'
paperExport.OnServerInvoke=function(player,subject,count,mode)
 local failure=guard(player,'worksheet')
 if failure then return failure end
 if Assessment.active(player) then return {status='unavailable',message='Finish your current check before exporting.'} end
 local profile=PlayerData.get(player)
 local plan,message
 if type(subject)=='table' then
  if subject.action=='options' then
   return Worksheets.options(profile,Mastery.getModelSnapshot(player),os.time())
  end
  if subject.action~='create' then return {status='invalid_input',message='Choose a worksheet action.'} end
  plan,message=Worksheets.plan(subject,profile)
  mode=subject.key
 elseif table.find({'Mix','Reading/Writing','Math'},subject) and table.find({5,10,20,30,40,50},count) and table.find({'Omit','Answers','Explained'},mode) then
  plan=Worksheets.legacy(subject,count,profile)
 end
 if not plan then return {status='invalid_input',message=message or 'Choose valid worksheet options.'} end
 local address,ids=buildWorksheet(plan,mode)
 for _,id in ipairs(ids) do profile.itemExposure[id]=(profile.itemExposure[id] or 0)+1 end
 PlayerData.requestSave(player)
 return {status='ok',address=address,questionCount=#ids}
end
paperExport.Parent=Remotes

local export=Instance.new('RemoteFunction');export.Name='ExportStudyData';export.Parent=Remotes
export.OnServerInvoke=function(player)
 local failure=guard(player,'export');if failure then return failure end
 if Assessment.active(player) then return {status='unavailable',message='Finish the current check before exporting.'} end
 local payload=Telemetry.export(player)
 local saved=PlayerData.save(player)
 payload.saveConfirmed=saved==true
 return {status='ok',json=HttpService:JSONEncode(payload),persistent=payload.persistent,saveConfirmed=payload.saveConfirmed}
end

PlayerData.beforeRemove=function(player)
 if PlayerData.isReady(player) then Telemetry.record(player,'session_ended') end
end
local interaction=Instance.new('RemoteEvent');interaction.Name='StudyInteraction';interaction.Parent=Remotes
local uiEvents={backpack_open=true,backpack_close=true,notebook_open=true,tab_open=true}
interaction.OnServerEvent:Connect(function(player,event,value)
 if not uiEvents[event] or type(value)~='string' or #value>32 then return end
 if guard(player,'ui') or Assessment.active(player) then return end
 Telemetry.record(player,event,{value=value,source='client'})
end)

-- Campus map travel accepts destination names only
-- Landing points are measured in the campus
local campusDestinations={
 RW=Vector3.new(-75,12,-65),
 M=Vector3.new(75,12,-65),
 Foyer=Vector3.new(0,12,-21),
 Court=Vector3.new(14,12,-160),
 Test=Vector3.new(0,12,-224),
 Gallery=Vector3.new(40,34,-57),
 Shop=Vector3.new(0,32,-5),
}
local campusTravel=Instance.new('RemoteFunction')
campusTravel.Name='CampusTravel'
campusTravel.OnServerInvoke=function(player,destination)
 local failure=guard(player,'campusTravel')
 if failure then return failure end
 if Assessment.active(player) then
  return {status='unavailable',message='Finish your current assessment before traveling.'}
 end
 local origin=type(destination)=='string' and campusDestinations[destination]
 if not origin then return {status='invalid_input',message='Choose a public campus location.'} end
 local character=player.Character
 local humanoid=character and character:FindFirstChildOfClass('Humanoid')
 local root=character and character:FindFirstChild('HumanoidRootPart')
 if not humanoid or not root or humanoid.Health<=0 then
  return {status='unavailable',message='Wait for your character to respawn.'}
 end
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Include
 params.FilterDescendantsInstances={workspace.Environment}
 params.RespectCanCollide=true
 local floor=workspace:Raycast(origin,Vector3.new(0,-13,0),params)
 if not floor or floor.Normal.Y<0.9 then
  return {status='unavailable',message='This destination is unavailable right now.'}
 end
 humanoid.Sit=false
 local height=math.max(3,humanoid.HipHeight+root.Size.Y/2)
 local target=floor.Position+Vector3.new(0,height+.25,0)
 character:PivotTo(character:GetPivot()+target-root.Position)
 root.AssemblyLinearVelocity=Vector3.zero
 root.AssemblyAngularVelocity=Vector3.zero
 return {status='ok'}
end
campusTravel.Parent=Remotes
