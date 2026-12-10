-- Pure, deterministic rule-based policy
-- Scores are priorities, not proficiency
local Selector = {VERSION=1, SESSION_LENGTH=10, MIN_EVIDENCE=3, COVERAGE_EVERY=5,
 REVIEW_EVERY=3, REVIEW_DAYS=7, MAX_SKILL_STREAK=2, MAX_LOG=50}
local reasons={coverage='Gather more independent evidence for this skill.',
 recent_difficulty='Recent independent answers suggest this skill needs practice.',
 developing='The learner models suggest more practice on this skill.',
 overdue_review='Revisit a skill that has not been practiced for at least a week.',
 maintenance='Continue practice and strengthen evidence for this skill.'}
function Selector.rankSkills(bestBySkill,profile,snapshot,now,position)
 local rows={}
 for skill,item in pairs(bestBySkill) do
  local model=snapshot[skill] or {}
  local n=model.eligibleAttempts or 0
  local bkt=model.BKT and model.BKT.estimate or 0.3
  local beta=model.BetaBernoulli and model.BetaBernoulli.estimate or 0.5
  local rec=model.Recency or {estimate=0.5,observations=0}
  local practicedAt
  for _,attempt in ipairs((profile.skillHistory or {})[skill] or {}) do
   if type(attempt.answeredAt)=='number' and attempt.answeredAt>0 and attempt.answeredAt<=now then
    practicedAt=math.max(practicedAt or 0,attempt.answeredAt)
   end
  end
  local days=practicedAt and (now-practicedAt)/86400
  local code,rank='maintenance',1
  local priority=1-beta
  if n<Selector.MIN_EVIDENCE then
   code,rank,priority='coverage',3,-n
   if position==1 or position%Selector.COVERAGE_EVERY==0 then rank=6 end
  elseif (rec.observations or 0)>=Selector.MIN_EVIDENCE and rec.estimate<0.5 then
   code,rank,priority='recent_difficulty',5,1-rec.estimate
  elseif bkt<0.6 or beta<0.6 then
   code,rank,priority='developing',4,1-math.min(bkt,beta)
  end
  if days and days>=Selector.REVIEW_DAYS and position%Selector.REVIEW_EVERY==0 and rank<6 then
   code,rank,priority='overdue_review',5.5,days
  end
  table.insert(rows,{item=item,skillId=skill,rank=rank,priority=priority,reasonCode=code,reason=reasons[code],
   eligibleAttempts=n,BKT=bkt,BetaBernoulli=beta,Recency=rec.estimate,
   recencyObservations=rec.observations or 0,recencyPartialHistory=rec.partialHistory==true,daysSincePractice=days})
 end
 table.sort(rows,function(a,b)
  if a.rank~=b.rank then return a.rank>b.rank end
  if a.priority~=b.priority then return a.priority>b.priority end
  local ar=a.recencyObservations>=Selector.MIN_EVIDENCE and a.Recency or 0.5
  local br=b.recencyObservations>=Selector.MIN_EVIDENCE and b.Recency or 0.5
  if ar~=br then return ar<br end
  return a.skillId<b.skillId
 end)
 return rows
end
function Selector.choose(candidates,profile,snapshot,now,position)
 local recent=profile.recentAttempts or {}
 local last=recent[#recent]
 local streak=0
 if last then
  for i=#recent,1,-1 do
   if recent[i].skillId~=last.skillId then break end
   streak=streak+1
  end
 end
 local pool={}
 for _,item in ipairs(candidates) do
  if not last or item.itemId~=last.itemId then table.insert(pool,item) end
 end
 -- Never force an immediate repeat, including a one-item exhausted scope.
 if #pool==0 then return nil,{reasonCode='no_nonrepeating_item'} end
 local alternative=false
 for _,item in ipairs(pool) do
  if not last or item.primarySkillId~=last.skillId then alternative=true end
 end
 local capApplied=last~=nil and streak>=Selector.MAX_SKILL_STREAK and alternative
 local capped={}
 for _,item in ipairs(pool) do
  if not capApplied or item.primarySkillId~=last.skillId then table.insert(capped,item) end
 end
 local unseen={}
 for _,item in ipairs(capped) do
  if ((profile.itemExposure or {})[item.itemId] or 0)==0 then table.insert(unseen,item) end
 end
 local repeatFallback=#unseen==0
 pool=repeatFallback and capped or unseen
 local bestBySkill={}
 for _,item in ipairs(pool) do
  local old=bestBySkill[item.primarySkillId]
  local exposure=(profile.itemExposure or {})[item.itemId] or 0
  local oldExposure=old and ((profile.itemExposure or {})[old.itemId] or 0)
  if not old or exposure<oldExposure or (exposure==oldExposure and item.itemId<old.itemId) then
   bestBySkill[item.primarySkillId]=item
  end
 end
 local rows=Selector.rankSkills(bestBySkill,profile,snapshot,now,position)
 local best=rows[1]
 local log={policyVersion=Selector.VERSION,selectedAt=now,itemId=best.item.itemId,skillId=best.skillId,
  reasonCode=best.reasonCode,reason=reasons[best.reasonCode],eligibleAttempts=best.eligibleAttempts,
  BKT=best.BKT,BetaBernoulli=best.BetaBernoulli,Recency=best.Recency,
  recencyObservations=best.recencyObservations,recencyPartialHistory=best.recencyPartialHistory,
  daysSincePractice=best.daysSincePractice,repeatFallback=repeatFallback,skillCapApplied=capApplied,
  exposureHistoryComplete=profile.exposureHistoryComplete~=false,candidateSkills=#rows}
 if repeatFallback then log.reason=log.reason..' Reviewing an earlier question because no unseen question meets the current restrictions.' end
 return best.item,log
end
function Selector.cleanLog(source)
 local result={}
 if type(source)~='table' then return result end
 for _,row in ipairs(source) do
  if type(row)=='table' and type(row.attemptId)=='string' and type(row.itemId)=='string'
   and type(row.skillId)=='string' and reasons[row.reasonCode] then
   local clean={}
   for _,key in ipairs({'attemptId','itemId','skillId','scopeId','reasonCode','reason'}) do
    if type(row[key])=='string' then clean[key]=row[key]:sub(1,400) end
   end
   for _,key in ipairs({'policyVersion','selectedAt','eligibleAttempts','BKT','BetaBernoulli','Recency',
    'recencyObservations','daysSincePractice','candidateSkills'}) do
    local value=row[key]
    if type(value)=='number' and value==value and value>=0 and value<math.huge then clean[key]=value end
   end
   for _,key in ipairs({'repeatFallback','skillCapApplied','exposureHistoryComplete','recencyPartialHistory'}) do clean[key]=row[key]==true end
   table.insert(result,clean)
   if #result>Selector.MAX_LOG then table.remove(result,1) end
  end
 end
 return result
end
return Selector
