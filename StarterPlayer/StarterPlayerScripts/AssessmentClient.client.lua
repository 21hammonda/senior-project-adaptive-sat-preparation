local Players=game:GetService('Players')
local RS=game:GetService('ReplicatedStorage')
local player=Players.LocalPlayer
local remote=RS:WaitForChild('Remotes'):WaitForChild('Assessment')
local Figure=require(script.Parent.FigureRenderer)
local Expression=require(RS.Modules.MathExpression)
local View=require(script.Parent.AssessmentExamView)
local C={white=Color3.new(1,1,1),ink=Color3.fromRGB(25,25,25),blue=Color3.fromRGB(0,117,187),gray=Color3.fromRGB(240,241,243)}
local function make(kind,parent,p) local o=Instance.new(kind);for k,v in pairs(p) do o[k]=v end;o.Parent=parent;return o end
local gui=make('ScreenGui',player:WaitForChild('PlayerGui'),{Name='AssessmentUI',ResetOnSpawn=false,DisplayOrder=60,Enabled=false})
local background=make('Frame',gui,{Name='SetupAndResults',Size=UDim2.fromScale(1,1),BackgroundColor3=C.white,BorderSizePixel=0})
local scroll=make('ScrollingFrame',background,{Name='Content',Position=UDim2.fromScale(.08,.06),Size=UDim2.fromScale(.84,.88),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=6,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
make('UIListLayout',scroll,{Padding=UDim.new(0,12),SortOrder=Enum.SortOrder.LayoutOrder})
local current,response,busy,navigating=nil,'',false,false
local exam,render,setup
local version,lastCall,lastPoll=0,-math.huge,0
local function text(value,order,size)
 return make('TextLabel',scroll,{LayoutOrder=order,Size=UDim2.new(1,-8,0,0),AutomaticSize=Enum.AutomaticSize.Y,Text=value,TextSize=size or 19,Font=Enum.Font.BuilderSans,TextColor3=C.ink,TextWrapped=true,BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(name,value,order,fn)
 local b=make('TextButton',scroll,{Name=name,LayoutOrder=order,Size=UDim2.new(1,-8,0,48),Text=value,TextSize=18,Font=Enum.Font.BuilderSansBold,TextColor3=C.white,TextWrapped=true,BackgroundColor3=C.blue,BorderSizePixel=0})
 make('UICorner',b,{CornerRadius=UDim.new(0,8)});b.Activated:Connect(function() if not navigating then fn() end end);return b
end
local function clear()
 for _,v in ipairs(scroll:GetChildren()) do if v:IsA('GuiObject') then v:Destroy() end end
 scroll.CanvasPosition=Vector2.zero;background.Visible=true;if exam then exam.show(false) end
end
local function errorMessage(message)
 if exam and current and current.status=='item' then exam.message(message) else text(message,990,17) end
end
local function invoke(payload,quiet)
 while busy do task.wait() end
 busy=true
 local waitFor=.24-(os.clock()-lastCall);if waitFor>0 then task.wait(waitFor) end
 local ok,result=pcall(function() return remote:InvokeServer(payload) end);lastCall=os.clock()
 if ok and type(result)=='table' and result.status=='busy' then task.wait(.26);ok,result=pcall(function() return remote:InvokeServer(payload) end);lastCall=os.clock() end
 busy=false
 local message
 if not ok or type(result)~='table' then message='Connection problem. Please retry.'
 elseif result.status=='invalid_input' or result.status=='unavailable' or result.status=='busy' then message=result.message or 'Please retry.' end
 if message then
  if not quiet then errorMessage(message) end
  return nil,message
 end
 return result
end
local function close()
 gui.Enabled=false
 local notebook=player.PlayerGui:FindFirstChild('SATNotebook');if notebook then notebook.Enabled=true end
end
local function returnToGuide()
 close()
 local welcome=player.PlayerGui:FindFirstChild('LearnerWelcome')
 local event=welcome and welcome:FindFirstChild('OpenWelcome')
 if event then event:Fire() end
end
local function studyNotebook(subject)
 close()
 local notebook=player.PlayerGui:FindFirstChild('SATNotebook')
 local event=notebook and notebook:FindFirstChild('WelcomeNavigate')
 if event then event:Fire({kind='notebook',subject=subject}) end
end
local function commit(nextNumber,showNext)
 if not current or current.status~='item' then return end
 local before=current;local value=response
 exam.message('Saving…')
 local r=invoke({action='answer',sessionId=before.sessionId,number=before.number,response=value,nextNumber=nextNumber or before.number})
 if not r then return end
 if r.status=='complete' then render(r);return r end
 if current==before then
  current.questionStates=r.questionStates;exam.updateStates(r.questionStates)
  current.localDeadline=os.clock()+r.remaining
  exam.message(response==value and 'Saved' or 'Saving latest answer…')
  if showNext then render(r) end
 end
 return r
end
local function navigate(number)
 if navigating or not current or current.status~='item' then return end
 navigating=true;commit(math.clamp(number,1,current.total),true);navigating=false
end
local function review()
 if navigating or not current or current.status~='item' then return end
 navigating=true;local saved=commit(current.number,false);navigating=false
 if saved and saved.status=='item' then exam.review(false) end
end
exam=View.new(gui,{
 name=player.DisplayName,
 response=function() return response end,
 choose=function(value)
  if navigating or not current or current.status~='item' then return false end
  response=value;version=version+1;local token=version;local question=current
  exam.message('Saving…')
  task.delay(.4,function() if current==question and version==token and not navigating then commit(nil,false) end end)
  return true
 end,
 metadata=function(marked,eliminated)
  if not current or current.status~='item' then return end
  local before=current
  local r=invoke({action='metadata',sessionId=before.sessionId,number=before.number,marked=marked==true,eliminated=eliminated})
  if r and r.status=='complete' then render(r)
  elseif r and current==before then current.questionStates=r.questionStates;exam.updateStates(r.questionStates) end
 end,
 navigate=navigate,review=review,
 abandonPlacement=function()
  if navigating or not current or current.status~='item' or current.format~='placement' then return end
  navigating=true
  local result=invoke({action='abandonPlacement',sessionId=current.sessionId})
  navigating=false
  if result and result.status=='abandoned' then
   current=nil
   version+=1
   exam.show(false)
   returnToGuide()
  end
 end,
 finish=function()
  if navigating or not current or current.status~='item' then return end
  navigating=true;local saved=commit(current.number,false)
  if saved and saved.status=='item' then local result=invoke({action='finish',sessionId=current.sessionId});if result then render(result) end end
  navigating=false
 end,
},Figure,Expression.parse)
render=function(r)
 if r.status=='item' then
  if not current or current.sessionId~=r.sessionId then exam.reset() end
  current=r;response=r.response or '';version=version+1
  current.localDeadline=os.clock()+r.remaining;background.Visible=false;exam.render(r);return
 end
 clear();current=r;version=version+1
 if r.status=='none' then setup();return end
 if r.status=='history' then
  text('Exam room history',1,28)
  if not r.persistent then text('Temporary session: history will not survive leaving.',2,16) end
  button('BackToSetup','Back to setup',3,setup)
  if #r.history==0 then text('No completed exam room sessions yet.',4) end
  for i=#r.history,1,-1 do local h=r.history[i]
   text(h.section..' · '..(h.format=='placement' and 'Placement check' or h.format=='transfer' and 'Transfer check' or h.minutes..' minutes')..' · '..h.correct..' / '..h.total..' correct · '..h.answered..' answered',5+#r.history-i)
  end
 elseif r.status=='complete' then
  text(r.format=='placement' and 'Placement check complete' or r.format=='transfer' and 'Transfer check complete' or 'Practice complete',1,30)
  if not r.persistent then text('Temporary session: this result will not survive leaving.',2,16) end
  if r.format=='placement' then
   local result=r.placement
   local reading,mathScore=result.RW,result.M
   text(string.format('Reading & Writing: %d / %d correct  ·  Math: %d / %d correct',reading.correct,reading.total,mathScore.correct,mathScore.total),3,22)
   local suggestion=result.suggested
   text(suggestion and ('Try Recommended practice in the '..(suggestion=='M' and 'Math' or 'Reading & Writing')..' notebook first. This brief sample is a starting point, not a predicted SAT score.') or
    'Choose whichever subject you want to work on first and try Recommended practice. This brief sample does not predict an SAT score.',4,17)
   if suggestion then
    button('OpenRecommendedNotebook',suggestion=='M' and 'Open Math notebook' or 'Open Reading & Writing notebook',6,function() studyNotebook(suggestion) end)
   else
    button('OpenReadingNotebook','Open Reading & Writing notebook',6,function() studyNotebook('RW') end)
    button('OpenMathNotebook','Open Math notebook',7,function() studyNotebook('M') end)
   end
   button('ReturnToGuide','Back to Getting Started',8,returnToGuide)
  else
   text(r.format=='transfer' and string.format('%d / %d correct · %d answered · Untimed transfer check',r.correct,r.total,r.answered) or string.format('%d / %d correct · %d answered\nTime used: %d:%02d of %d minutes',r.correct,r.total,r.answered,math.floor(r.elapsed/60),r.elapsed%60,r.minutes),3,22)
   text('These are practice results, not an SAT score. Accuracy and pace remain separate from your independent skill estimates.',4,17)
   button('ReturnToRoom','Return to the room',6,close)
   button('ChoosePractice','Choose another practice session',7,setup)
  end
  if r.quillsEarned then text('Earned '..r.quillsEarned..' Learner Credits (LC)',5,18) end
  for i,row in ipairs(r.rows or {}) do
   text('Question '..i..' · '..(row.correct and 'Correct' or row.response=='' and 'Unanswered' or 'Review')..'\nYour answer: '..(row.response~='' and row.response or '(blank)')..'\nAnswer: '..row.answer..'\n'..(row.explanation or ''),10+i)
  end
 else setup() end
end
local taxonomy = require(RS.Data.SkillTaxonomy)
local minutes, moduleSection = 10, 'RW'
local sectionNames = {RW='Reading and Writing', M='Math'}
local picked, skills = {}, {}
for id in pairs(taxonomy.Skills) do
 table.insert(skills, id)
 picked[id] = true
end
table.sort(skills)

local function choice(name, label, order, callback, selected)
 local row = button(name, label, order, callback)
 row.BackgroundColor3 = selected and Color3.fromRGB(208,225,205) or Color3.fromRGB(248,243,232)
 row.TextColor3 = Color3.fromRGB(61,49,40)
 return row
end

local function start(format, duration, section, filter)
 local result = invoke({action='start', format=format, minutes=duration, section=section, skills=filter})
 if result then render(result) end
end

local function configure(mode, topicsOpen, expanded, offset)
 clear()
 local order = 0
 local function nextOrder()
  order += 1
  return order
 end
 local function redraw(open, group)
  configure(mode, open, group, scroll.CanvasPosition)
 end
 choice('Back','‹  Exam room',nextOrder(),setup)
 if mode=='short' then
  text('Timed practice',nextOrder(),30)
  local board = make('Frame',scroll,{Name='PracticePanels',LayoutOrder=nextOrder(),BackgroundTransparency=1,Size=UDim2.new(1,-8,0,184)})
  local function panel(name,title,tint)
   local card=make('Frame',board,{Name=name,BackgroundColor3=tint,BorderSizePixel=0})
   make('UICorner',card,{CornerRadius=UDim.new(0,12)})
   make('TextLabel',card,{Position=UDim2.fromOffset(16,10),Size=UDim2.new(1,-32,0,28),BackgroundTransparency=1,Text=title,TextSize=21,TextColor3=C.ink,Font=Enum.Font.BuilderSansBold,TextXAlignment=Enum.TextXAlignment.Left})
   return card
  end
  local timeCard=panel('Duration','Time',Color3.fromRGB(248,243,232))
  local subjectCard=panel('Subjects','Subjects',Color3.fromRGB(236,243,235))
  local function layout()
   local narrow=board.AbsoluteSize.X<560
   timeCard.Size=narrow and UDim2.new(1,0,0,116) or UDim2.new(.43,-6,0,184)
   subjectCard.Position=narrow and UDim2.fromOffset(0,126) or UDim2.new(.43,6,0,0)
   subjectCard.Size=narrow and UDim2.new(1,0,0,184) or UDim2.new(.57,-6,0,184)
   board.Size=UDim2.new(1,-8,0,narrow and 310 or 184)
  end
  layout()
  board:GetPropertyChangedSignal('AbsoluteSize'):Connect(layout)
  local function control(parent,name,label,pos,size,active,fn)
   local b=choice(name,label,0,fn,active)
   b.Parent=parent
   b.Position=pos
   b.Size=size
   b.TextSize=16
   b.BackgroundColor3=active and Color3.fromRGB(211,226,207) or C.white
   return b
  end
  for i,m in ipairs({5,10,20,30}) do
   control(timeCard,'Minutes'..m,(minutes==m and '✓ ' or '')..m..'m',
    UDim2.new((i-1)/4,5,0,53),UDim2.new(.25,-10,0,46),minutes==m,function()
     minutes=m
     redraw(topicsOpen,expanded)
    end)
  end
  local ids, counts = {}, {RW=0,M=0}
  for _,id in ipairs(skills) do
   if picked[id] then
    table.insert(ids,id)
    counts[id:match('^[^-]+')]+=1
   end
  end
  for i,section in ipairs({'RW','M'}) do
   local active=counts[section]>0
   local b=control(subjectCard,'Toggle'..section,(active and '☑  ' or '☐  ')..sectionNames[section],
    UDim2.fromOffset(14,40+(i-1)*42),UDim2.new(1,-28,0,40),active,function()
     for _,id in ipairs(skills) do
      if id:match('^[^-]+')==section then picked[id]=not active end
     end
     redraw(topicsOpen,expanded)
    end)
   b.BackgroundTransparency=1
   b.TextXAlignment=Enum.TextXAlignment.Left
  end
  local toggle=control(subjectCard,'Topics',topicsOpen and '▴  Hide skills' or '▾  Choose specific skills',
   UDim2.fromOffset(14,130),UDim2.new(1,-28,0,40),false,function() redraw(not topicsOpen,nil) end)
  toggle.BackgroundTransparency=1
  toggle.TextXAlignment=Enum.TextXAlignment.Left
  if topicsOpen then
   for _,section in ipairs({'RW','M'}) do
    local group={}
    for _,id in ipairs(skills) do
     if id:match('^[^-]+')==section then table.insert(group,id) end
    end
    choice('Expand'..section,(expanded==section and '▾  ' or '▸  ')..sectionNames[section]..'  ('..counts[section]..'/'..#group..')',nextOrder(),function()
     if expanded==section then redraw(true,nil) else redraw(true,section) end
    end)
    if expanded==section then
     local all=counts[section]==#group
     choice('All'..section,all and 'Clear this subject' or 'Select entire subject',nextOrder(),function()
      for _,id in ipairs(group) do picked[id]=not all end
      redraw(true,section)
     end)
     choice('Only'..section,'Focus on this subject only',nextOrder(),function()
      for _,id in ipairs(skills) do picked[id]=id:match('^[^-]+')==section end
      redraw(true,section)
     end)
     for _,id in ipairs(group) do
      choice(id,(picked[id] and '✓  ' or '○  ')..taxonomy.Skills[id].displayName,nextOrder(),function()
       picked[id]=not picked[id]
       redraw(true,section)
      end,picked[id])
     end
    end
   end
  end
  if #ids>0 then
   local section=counts.M==0 and 'RW' or counts.RW==0 and 'M' or 'both'
   button('StartShort','Start '..minutes..'-minute practice',nextOrder(),function() start('short',minutes,section,#ids<#skills and picked or nil) end)
  else
   text('Select a skill or subject to start.',nextOrder())
  end
 else
  local module=mode=='module'
  text(module and 'Practice module' or 'Transfer check',nextOrder(),30)
  text(module and 'Choose one standalone section. Timing begins at Start.' or 'Six unseen questions on practiced skills. Untimed, with feedback after submission.',nextOrder())
  for _,id in ipairs({'RW','M'}) do
   local detail=module and (id=='RW' and ' · 27 questions · 32 min' or ' · 22 questions · 35 min') or ''
   choice(id,(moduleSection==id and '✓  ' or '')..sectionNames[id]..detail,nextOrder(),function()
    moduleSection=id
    redraw(false,nil)
   end,moduleSection==id)
  end
  button('Start',module and 'Start module' or 'Start transfer check',nextOrder(),function()
   start(mode,module and (moduleSection=='RW' and 32 or 35) or 0,moduleSection)
  end)
 end
 if offset then scroll.CanvasPosition=offset end
end

setup=function()
 clear()
 current=nil
 version+=1
 text('Exam room',1,30)
 choice('Timed','Timed practice  ›',2,function() configure('short') end)
 text('Choose a duration and optionally focus on specific skills.',3,16)
 choice('Module','Practice module  ›',4,function() configure('module') end)
 text('Complete one timed Reading and Writing or Math module.',5,16)
 for i,entry in ipairs({
  {'Transfer','Transfer check',function() configure('transfer') end},
  {'History','Practice history',function() local r=invoke({action='history'}) if r then render(r) end end},
  {'Leave','Return to room',close}
 }) do
  local link=choice(entry[1],entry[2],5+i,entry[3])
  link.BackgroundTransparency=1
  link.TextXAlignment=Enum.TextXAlignment.Left
  link.TextSize=16
 end
end
local function showAssessment()
 gui.Enabled=true
 local notebook=player.PlayerGui:FindFirstChild('SATNotebook');if notebook then notebook.Enabled=false end
 local blur=game:GetService('Lighting'):FindFirstChild('SATNotebookBackpackBlur');if blur then blur.Enabled=false end
end
local openingPlacement=false
local function open()
 if gui.Enabled or openingPlacement then return end
 showAssessment()
 local r=invoke({action='status'});if r then render(r) else setup() end
end
local placementLauncher=make('BindableFunction',gui,{Name='StartPlacement'})
placementLauncher.OnInvoke=function()
 if gui.Enabled or openingPlacement then return false,'An exam is already open.' end
 openingPlacement=true
 local result,message=invoke({action='start',format='placement',minutes=0,section='both'},true)
 openingPlacement=false
 if not result or result.status~='item' or result.format~='placement' then
  return false,message or 'Finish your current exam before taking placement.'
 end
 showAssessment()
 render(result)
 return true
end
local inside=false
game:GetService('RunService').Heartbeat:Connect(function()
 local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
 if root then local p=root.Position;local nowInside=p.Z< -210 and p.Z> -257 and math.abs(p.X+1.25)<32 and p.Y<30
  if nowInside and not inside then open() end;inside=nowInside
 end
 if current and current.status=='item' and current.format~='transfer' and current.format~='placement' then
  local seconds=math.max(0,math.ceil(current.localDeadline-os.clock()));exam.tick(seconds)
  if seconds==0 and not busy and os.clock()-lastPoll>1 then lastPoll=os.clock();task.spawn(function() local r=invoke({action='status'});if r then render(r) end end) end
 end
end)
game:GetService('ProximityPromptService').PromptTriggered:Connect(function(prompt) if prompt.Name=='OpenAssessment' then open() end end)
