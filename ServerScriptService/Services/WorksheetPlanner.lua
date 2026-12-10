local Items = require(script.Parent.ItemService)
local Selector = require(script.Parent.AdaptiveSelector)

local Planner = {}
local lengths = {RW=54, M=44}
local countLimit = 50
local subjectIds = {'RW','M'}
local bySkill, bySubject = {}, {}
local catalog = {}

local function printable(item)
 return not item.figureId and type(item.stemText)=='string'
  and (item.choices and table.find(item.choices,item.correctAnswer)
   or not item.choices and (type(item.correctAnswer)=='string' or type(item.correctAnswer)=='table'))
end

for _,subject in ipairs(Items.getCatalog()) do
 local info={id=subject.id,name=subject.id=='RW' and 'Reading & Writing' or 'Math',count=0,domains={}}
 local record={info=info,domains={},skills={}}
 for _,domain in ipairs(subject.domains) do
  local group={id=domain.id,name=domain.name,skills={}}
  local pool={}
  for _,skill in ipairs(domain.skills) do
   local list={}
   for _,item in ipairs(Items.candidates('skill:'..skill.id)) do
    if printable(item) then table.insert(list,item);table.insert(pool,item) end
   end
   if #list>0 then
    local row={id=skill.id,name=skill.name,subject=subject.id,count=#list}
    bySkill[skill.id]={row=row,pool=list}
    table.insert(group.skills,row)
    table.insert(record.skills,skill.id)
   end
  end
  if #pool>0 then
   table.insert(info.domains,group)
   table.insert(record.domains,pool)
   info.count+=#pool
  end
 end
 info.domainCount=#subject.domains
 info.coveredDomains=#info.domains
 info.target=lengths[subject.id]
 info.sectionCount=math.min(info.count,info.coveredDomains==info.domainCount and info.target or math.floor(info.target/2))
 info.fullLength=info.sectionCount==info.target and info.coveredDomains==info.domainCount
 bySubject[subject.id]=record
 table.insert(catalog,info)
end

local priorityLabels={recent_difficulty='High priority',developing='Needs review',overdue_review='Due for review',maintenance='Keep fresh'}

function Planner.options(profile,snapshot,now)
 local eligible={}
 for id,entry in pairs(bySkill) do
  if (snapshot[id] and snapshot[id].eligibleAttempts or 0)>=Selector.MIN_EVIDENCE then
   eligible[id]=entry.pool[1]
  end
 end
 -- Uses the same priorities as a practice review turn, without item-exposure or streak rules
 local ranked=Selector.rankSkills(eligible,profile,snapshot,now,Selector.REVIEW_EVERY)
 local suggestions={}
 for i=1,math.min(3,#ranked) do
  local rank=ranked[i]
  table.insert(suggestions,{id=rank.skillId,reason=rank.reason,priority=priorityLabels[rank.reasonCode]})
 end
 return {status='ok',catalog=catalog,recommendations=suggestions,countLimit=countLimit}
end

local function selection(ids,lookup,limit)
 if type(ids)~='table' then return end
 local values={}
 local seen={}
 for key,id in pairs(ids) do
  if type(key)~='number' or key<1 or key>limit or key%1~=0
   or type(id)~='string' or #id>40 or not lookup[id] or seen[id] then return end
  seen[id]=true
  table.insert(values,id)
 end
 if #values==0 then return end
 table.sort(values)
 return values
end

local function pick(groups,count,exposure)
 local random=Random.new()
 local shuffled={}
 for _,pool in ipairs(groups) do
  local ranked={}
  for _,item in ipairs(pool) do
   table.insert(ranked,{item=item,exposures=exposure[item.itemId] or 0,tie=random:NextNumber()})
  end
  table.sort(ranked,function(a,b)
   if a.exposures~=b.exposures then return a.exposures<b.exposures end
   return a.tie<b.tie
  end)
  table.insert(shuffled,ranked)
 end
 local picked={}
 local depth=1
 while #picked<count do
  local before=#picked
  for _,pool in ipairs(shuffled) do
   if pool[depth] then table.insert(picked,pool[depth].item) end
   if #picked==count then break end
  end
  if #picked==before then break end
  depth+=1
 end
 return picked
end

local function subjectPlan(subject,items,modules)
 return {id=subject,items=items,modules=modules}
end

function Planner.plan(payload,profile)
 if type(payload)~='table' or not table.find({'Omit','Answers','Explained'},payload.key) then
  return nil,'Choose a valid answer key option.'
 end
 local exposure=profile.itemExposure or {}
 local plan={}
 if payload.mode=='section' then
  local ids=selection(payload.sections,bySubject,2)
  if not ids then return nil,'Choose at least one available section.' end
  for _,subject in ipairs(subjectIds) do
   if table.find(ids,subject) then
    local record=bySubject[subject]
    if record.info.sectionCount==0 then return nil,'The selected section has no printable questions.' end
    table.insert(plan,subjectPlan(subject,pick(record.domains,record.info.sectionCount,exposure),record.info.fullLength))
   end
  end
 elseif payload.mode=='recommended' or payload.mode=='custom' then
  local ids=selection(payload.skills,bySkill,countLimit)
  if not ids then return nil,'Choose at least one available skill.' end
  local count=payload.count
  if type(count)~='number' or count%1~=0 or count<#ids or count>countLimit then
   return nil,'Choose a question count that includes all selected skills.'
  end
  local groups={}
  local available=0
  for _,id in ipairs(ids) do
   local pool=bySkill[id].pool
   table.insert(groups,pool)
   available+=#pool
  end
  if count>available then return nil,'There are only '..available..' printable questions for these skills.' end
  local sections={RW={},M={}}
  for _,item in ipairs(pick(groups,count,exposure)) do
   local subject=bySkill[item.primarySkillId].row.subject
   table.insert(sections[subject],item)
  end
  for _,subject in ipairs(subjectIds) do
   if #sections[subject]>0 then table.insert(plan,subjectPlan(subject,sections[subject],false)) end
  end
 else
  return nil,'Choose a practice goal.'
 end
 return plan
end

function Planner.legacy(subject,count,profile)
 local plan={}
 for _,id in ipairs(subjectIds) do
  local record=bySubject[id]
  local length=0
  if subject=='Mix' then length=id=='RW' and math.ceil(count/2) or math.floor(count/2)
  elseif subject==(id=='RW' and 'Reading/Writing' or 'Math') then length=count end
  if length>0 then
   if length>record.info.count then return nil end
   table.insert(plan,subjectPlan(id,pick(record.domains,length,profile.itemExposure or {}),false))
  end
 end
 return plan
end

return Planner
