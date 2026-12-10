-- Isolated scripted learners: never reads or writes player profiles/DataStores
-- Studio server Command Bar: require(game.ServerScriptService.Tests.AlgebraAdaptiveSpec)()
return function(dependencies)
 local d=dependencies
 if not d then
  local services=script.Parent.Parent.Services
  local modules=game:GetService('ReplicatedStorage').Modules
  d={Items=require(services.ItemService),Selector=require(services.AdaptiveSelector),
   Models=require(modules.LearnerModels),Evidence=require(modules.Evidence)}
 end
 local Items,Selector,Models,Evidence=d.Items,d.Selector,d.Models,d.Evidence
 local scope='adaptive:domain:ALG'
 local now=1791302400 
 -- Fixed simulated clock for reproducible results
 local candidates=Items.candidates(scope)
 local skills,bySkill={},{}
 local ids={}
 for _,item in ipairs(candidates) do
  assert(item.primarySkillId:sub(1,6)=='M-ALG-', 'Question outside Algebra')
  assert(not ids[item.itemId], 'Duplicate question ID')
  ids[item.itemId]=true
  if not bySkill[item.primarySkillId] then
   bySkill[item.primarySkillId]={}
   table.insert(skills,item.primarySkillId)
  end
  table.insert(bySkill[item.primarySkillId],item)
 end
 table.sort(skills)
 assert(#skills==5,'Expected all five Algebra skills')
 for _,skill in ipairs(skills) do
  table.sort(bySkill[skill],function(a,b) return a.itemId<b.itemId end)
  assert(#bySkill[skill]>=10,'Not enough items for seeded Algebra histories')
 end
 local function fresh()
  return {evidence={},modelStates={},itemExposure={},recentAttempts={},skillHistory={},exposureHistoryComplete=true}
 end
 local serial=0
 local function answer(profile,item,correct,time,hint)
  serial=serial+1
  local attempt={attemptId='algebra-fixture-'..serial,itemId=item.itemId,skillId=item.primarySkillId,
   correct=correct,answeredAt=time,taskMode='sat_format',hintUsed=hint==true,
   responseFormat=item.choices and 'multiple_choice' or 'numeric'}
  Evidence.annotate(profile,attempt)
  profile.modelStates=Models.nextStates(profile.modelStates,item.primarySkillId,correct,attempt.satEligible)
  Evidence.record(profile,attempt)
 end
 local function seed(kind)
  local profile=fresh()
  if kind=='new' then return profile end
  -- Interleave skills so initial recommendations are not driven by a seed-created streak
  for i=1,8 do
   for _,skill in ipairs(skills) do
    local correct=true
    if skill=='M-ALG-01' then
     if kind=='struggling' then correct=i<=4 else correct=i>4 end
    elseif skill=='M-ALG-02' then correct=i%2==0 end
    answer(profile,bySkill[skill][i],correct,now-3600+i*10)
   end
  end
  return profile
 end
 local report={scope=scope,policyVersion=Selector.VERSION,itemCount=#candidates,skills={},scenarios={}}
 for _,skill in ipairs(skills) do
  table.insert(report.skills,{skillId=skill,label=bySkill[skill][1].skillLabel,count=#bySkill[skill]})
 end
 for _,kind in ipairs({'new','struggling','improving'}) do
  local profile=seed(kind)
  local initial=Models.snapshot(profile)
  local scenario={name=kind,initial=initial,steps={}}
  local seen,counts={},{}
  local lastSkill,streak=nil,0
  for position=1,Selector.SESSION_LENGTH do
   local item,decision=Selector.choose(candidates,profile,Models.snapshot(profile),now+position,position)
   assert(item and ids[item.itemId],'Missing or out-of-scope recommendation')
   assert(not seen[item.itemId],'Question repeated within the round')
   assert((profile.itemExposure[item.itemId] or 0)==0,'Repeated a historical question while unseen items are available')
   assert(decision.reason and decision.reason~='' and decision.itemId==item.itemId,'Missing or mismatched reason')
   streak=item.primarySkillId==lastSkill and streak+1 or 1
   assert(streak<=Selector.MAX_SKILL_STREAK,'Exceeded consecutive-skill limit')
   lastSkill=item.primarySkillId
   seen[item.itemId]=true
   counts[item.primarySkillId]=(counts[item.primarySkillId] or 0)+1
   local correct=not (kind=='struggling' and item.primarySkillId=='M-ALG-01')
   table.insert(scenario.steps,{position=position,itemId=item.itemId,skillId=item.primarySkillId,
    label=item.skillLabel,reasonCode=decision.reasonCode,reason=decision.reason,
    BKT=decision.BKT,BetaBernoulli=decision.BetaBernoulli,Recency=decision.Recency,
    eligibleAttempts=decision.eligibleAttempts,simulatedCorrect=correct})
   answer(profile,item,correct,now+position)
  end
  scenario.counts=counts
  scenario.final=Models.snapshot(profile)
  if kind=='new' then
   local firstFive={}
   for i=1,5 do firstFive[scenario.steps[i].skillId]=true end
   for _,skill in ipairs(skills) do assert(firstFive[skill],'New learner missed initial Algebra skill coverage') end
   assert(scenario.steps[1].reasonCode=='coverage')
  elseif kind=='struggling' then
   assert(scenario.steps[1].skillId=='M-ALG-01' and scenario.steps[1].reasonCode=='recent_difficulty')
  else
   assert(scenario.steps[1].skillId=='M-ALG-02','Improving learner should move to the remaining weaker skill')
  end
  table.insert(report.scenarios,scenario)
 end
 local struggling,improving=report.scenarios[2],report.scenarios[3]
 assert(struggling.initial['M-ALG-01'].BetaBernoulli.estimate==improving.initial['M-ALG-01'].BetaBernoulli.estimate)
 assert(struggling.initial['M-ALG-01'].Recency.estimate<improving.initial['M-ALG-01'].Recency.estimate)
 assert((struggling.counts['M-ALG-01'] or 0)>(improving.counts['M-ALG-01'] or 0),'Recent difficulty should receive more practice')
 -- An Algebra review/hint must not silently become fresh model evidence
 local p=seed('improving')
 local prior=p.modelStates.Recency['M-ALG-01'].count
 answer(p,bySkill['M-ALG-01'][1],false,now)
 answer(p,bySkill['M-ALG-01'][9],true,now,true)
 assert(p.modelStates.Recency['M-ALG-01'].count==prior,'Review or hint inflated model evidence')
 for _,scenario in ipairs(report.scenarios) do
  print('Algebra pilot PASS: '..scenario.name..' -> '..scenario.steps[1].label..' ('..scenario.steps[1].reasonCode..')')
 end
 print('Algebra pilot PASS: 30 selections, five skills, scope, coverage, repetition, recent trends, and evidence rules')
 return report
end
