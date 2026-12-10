-- Timed practice is a separate record: no speed multiplier or inferred SAT score.
local ShopEconomy=require(script.Parent.ShopEconomy)
local Service={}
function Service.new(items,scoring,profiles,newId,clock)
 clock=clock or os.time
 local sessions={}
 local api={}
 local durations={[5]=true,[10]=true,[20]=true,[30]=true}
 local function finish(player,s,reason)
  if s.result then return s.result end
  local rows,correct,answered={},0,0
  for i,item in ipairs(s.items) do
   local response=s.answers[i]
   local right=response and scoring.score(item,response)==true or false
   if response then answered=answered+1 end
   if right then correct=correct+1 end
   table.insert(rows,{number=i,skillId=item.primarySkillId,itemId=item.itemId,correct=right,response=response or '',answer=tostring(type(item.correctAnswer)=='table' and item.correctAnswer[1] or item.correctAnswer),explanation=item.explanation})
  end
  local untimed=s.format=='transfer' or s.format=='placement'
  local elapsed=math.max(0,math.min(clock()-s.started,untimed and math.huge or s.minutes*60))
  s.result={persistent=profiles.isPersistent and profiles.isPersistent(player) or false,status='complete',format=s.format,sessionId=s.id,correct=correct,answered=answered,total=#s.items,elapsed=elapsed,minutes=s.minutes,section=s.section,reason=reason,rows=rows}
  if s.format=='placement' then
   local counts={RW={correct=0,answered=0,total=0},M={correct=0,answered=0,total=0}}
   for _,row in ipairs(rows) do
    local subject=row.skillId:match('^[^-]+')
    local count=counts[subject]
    count.total+=1
    if row.response~='' then count.answered+=1 end
    if row.correct then count.correct+=1 end
   end
   local rw,m=counts.RW,counts.M
   local gap=rw.correct*m.answered-m.correct*rw.answered
   s.result.placement={RW=rw,M=m,suggested=rw.answered>=3 and m.answered>=3 and gap~=0 and (gap<0 and 'RW' or 'M') or nil}
  end
  local p=profiles.get(player)
  p.assessmentHistory=p.assessmentHistory or {}
  local earned=0
  for i,item in ipairs(s.items) do
   if s.answers[i] then
    earned=earned+ShopEconomy.attempt(p,{itemId=item.itemId,firstAttempt=(p.itemExposure[item.itemId] or 0)==0,correct=rows[i].correct},clock())
   end
   if s.format~='transfer' then p.itemExposure[item.itemId]=(p.itemExposure[item.itemId] or 0)+1 end
  end
  earned=earned+ShopEconomy.test(p,s.result,clock())
  s.result.quillsEarned=earned
  player:SetAttribute('Quills',p.shop.quills)
  table.insert(p.assessmentHistory,{id=s.id,at=clock(),correct=correct,answered=answered,total=#s.items,elapsed=elapsed,minutes=s.minutes,section=s.section,reason=reason,format=s.format})
  while #p.assessmentHistory>20 do table.remove(p.assessmentHistory,1) end
  profiles.requestSave(player)
  return s.result
 end
 function api.active(player)
  local s=sessions[player.UserId]
  if s and not s.result and clock()>=s.deadline then finish(player,s,'time_expired') end
  return s~=nil and s.result==nil
 end
 local function view(s,index)
  local item=s.items[index]
  local choices
  if item.choices then choices={} for i,v in ipairs(item.choices) do choices[i]={id=string.char(64+i),text=v} end end
  local states={}
  for i=1,#s.items do states[i]={number=i,answered=s.answers[i]~=nil,marked=s.review[i]==true} end
  local eliminated={}
  for id,value in pairs(s.eliminated[index] or {}) do eliminated[id]=value end
  return {status='item',sessionId=s.id,number=index,total=#s.items,remaining=s.deadline==math.huge and 0 or math.max(0,s.deadline-clock()),minutes=s.minutes,section=s.section,
   format=s.format,itemId=item.itemId,itemSection=item.primarySkillId:sub(1,2)=='RW' and 'RW' or 'M',
   marked=s.review[index]==true,eliminated=eliminated,questionStates=states,
   stemText=item.stemText,stimulusText=item.stimulusText,figureId=item.figureId,choices=choices,response=s.answers[index] or ''}
 end
 function api.call(player,payload)
  if type(payload)~='table' then return {status='invalid_input',message='Invalid test request.'} end
  local action=payload.action
  if action=='history' then return {persistent=profiles.isPersistent and profiles.isPersistent(player) or false,status='history',history=profiles.get(player).assessmentHistory or {}} end
  local s=sessions[player.UserId]
  if action=='start' then
   if api.active(player) then return view(s,s.index) end
   local module=payload.format=='module'
   local transfer=payload.format=='transfer'
   local placement=payload.format=='placement'
   local untimed=transfer or placement
   local validDuration=untimed and payload.minutes==0 or module and ((payload.section=='RW' and payload.minutes==32) or (payload.section=='M' and payload.minutes==35)) or (not module and not untimed and durations[payload.minutes])
   if (payload.format~=nil and payload.format~='short' and payload.format~='module' and payload.format~='transfer' and not placement) or not validDuration or (placement and payload.section~='both') or (payload.section~='RW' and payload.section~='M' and payload.section~='both') then return {status='invalid_input',message='Choose a duration and section.'} end
   local filter = payload.skills
   if filter ~= nil and (module or untimed or type(filter) ~= 'table') then
    return {status='invalid_input',message='Choose skills for timed practice.'}
   end
   -- Domain round-robin gives short sessions breadth; items remain prototype content
   local pools,keys={},{}
   local profile=profiles.get(player)
   local seenStimuli={}
   if transfer then for _,candidate in ipairs(items.candidates('all')) do if (profile.itemExposure[candidate.itemId] or 0)>0 and (candidate.stimulusText or '')~='' then seenStimuli[candidate.stimulusText]=true end end end
   for _,item in ipairs(items.candidates(payload.section=='both' and 'all' or 'subject:'..payload.section)) do
    if filter and filter[item.primarySkillId] ~= true then continue end
    if not transfer or ((profile.itemExposure[item.itemId] or 0)==0 and not seenStimuli[item.stimulusText] and profile.evidence and profile.evidence[item.primarySkillId] and (profile.evidence[item.primarySkillId].attempts or 0)>0) then
    local domain=item.primarySkillId:match('^(.-)%-%d+$')
    if not pools[domain] then pools[domain]={};table.insert(keys,domain) end
    table.insert(pools[domain],item)
    end
   end
   table.sort(keys)
   if placement then
    local reading,mathCount={},0
    for _,domain in ipairs(keys) do
     if domain:sub(1,2)=='RW' then table.insert(reading,domain) else mathCount+=1 end
    end
    if #reading~=4 or mathCount~=4 then
     return {status='unavailable',message='The placement check needs four domains in each subject. You can still start with regular practice.'}
    end
    for _,domain in ipairs(keys) do if domain:sub(1,2)~='RW' then table.insert(reading,domain) end end
    keys=reading
   elseif payload.section=='both' then
    local ordered={} local a,b={},{}
    for _,k in ipairs(keys) do table.insert(k:sub(1,2)=='RW' and a or b,k) end
    for i=1,math.max(#a,#b) do if a[i] then table.insert(ordered,a[i]) end if b[i] then table.insert(ordered,b[i]) end end
    keys=ordered
   end
   for _,pool in pairs(pools) do for i=#pool,2,-1 do local j=math.random(i);pool[i],pool[j]=pool[j],pool[i] end end
   local target=math.max(3,math.floor(payload.minutes*60/(payload.section=='RW' and 71 or payload.section=='M' and 95 or 83)))
   if transfer then target=6 end
   if placement then target=8 end
   if module then target=payload.section=='RW' and 27 or 22 end
   local chosen={} local round=1
   while #chosen<target do
    local found=false
    for _,key in ipairs(keys) do local item=pools[key][round] if item and #chosen<target then table.insert(chosen,item);found=true end end
    if not found then break end round=round+1
   end
   if #chosen==0 then return {status='unavailable',message='No questions are available.'} end
   if (module or transfer) and #chosen~=target then return {status='unavailable',message='Not enough eligible questions. For transfer, practice more skills first; six unseen questions on practiced skills are required.'} end
   s={id=newId(),minutes=payload.minutes,section=payload.section,format=placement and 'placement' or transfer and 'transfer' or module and 'module' or 'short',started=clock(),deadline=untimed and math.huge or clock()+payload.minutes*60,items=chosen,answers={},index=1,review={},eliminated={}}
   sessions[player.UserId]=s
   if transfer then
    for _,item in ipairs(chosen) do profile.itemExposure[item.itemId]=(profile.itemExposure[item.itemId] or 0)+1 end
    profiles.requestSave(player)
   end
   return view(s,1)
  end
  if not s then return {status='none'} end
  if s.result then return s.result end
  if clock()>=s.deadline then return finish(player,s,'time_expired') end
  if action=='status' then return view(s,s.index) end
  if payload.sessionId~=s.id then return {status='invalid_input',message='This test is no longer active.'} end
  if action=='abandonPlacement' and s.format=='placement' then
   sessions[player.UserId]=nil
   return {status='abandoned'}
  elseif action=='metadata' then
   local n=payload.number
   if type(n)~='number' or n~=math.floor(n) or not s.items[n] or type(payload.marked)~='boolean' or type(payload.eliminated)~='table' then
    return {status='invalid_input',message='Invalid question tools.'}
   end
   local clean={};local count=0;local choices=s.items[n].choices
   for id,value in pairs(payload.eliminated) do
    count=count+1;local index=type(id)=='string' and ({A=1,B=2,C=3,D=4})[id]
    if count>4 or not index or not choices or not choices[index] or type(value)~='boolean' then return {status='invalid_input',message='Invalid answer option.'} end
    if value then clean[id]=true end
   end
   s.review[n]=payload.marked;s.eliminated[n]=clean
   return view(s,s.index)
  elseif action=='answer' then
   local n=payload.number
   if type(n)~='number' or n~=math.floor(n) or not s.items[n] then return {status='invalid_input',message='Invalid question number.'} end
   if payload.response=='' then s.answers[n]=nil else
    local valid,message=scoring.score(s.items[n],payload.response)
    if valid==nil then return {status='invalid_input',message=message} end
    s.answers[n]=payload.response
   end
   local nextIndex=payload.nextNumber or n
   if type(nextIndex)~='number' or nextIndex~=math.floor(nextIndex) then nextIndex=n end
   s.index=math.clamp(nextIndex,1,#s.items)
   return view(s,s.index)
  elseif action=='finish' then return finish(player,s,'submitted') end
  return {status='invalid_input',message='Unknown test action.'}
 end
 function api.remove(player) sessions[player.UserId]=nil end
 return api
end
return Service

