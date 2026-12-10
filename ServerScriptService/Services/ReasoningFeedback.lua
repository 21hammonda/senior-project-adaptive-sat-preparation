-- Selected, authored response associations and these suggest a strategy to review,
-- never establish the learner's actual thought process or alter mastery scores
local Rules = require(script.Parent.ReasoningRules)
local Feedback = {}
Feedback.WINDOW_SECONDS = 30 * 24 * 60 * 60
Feedback.MAX_OPPORTUNITIES = 5
Feedback.THRESHOLD = 2
function Feedback.new(items, parseNumber)
 local function ruleFor(item)
  local rule = item and Rules.items[item.itemId]
  if not rule or rule.stem ~= item.stemText or rule.stimulus ~= (item.stimulusText or '') then return nil end
  if rule.skillId ~= item.primarySkillId then return nil end
  if rule.choices then
   if not item.choices or #rule.choices ~= #item.choices then return nil end
   for i,v in ipairs(rule.choices) do if item.choices[i] ~= v then return nil end end
  elseif item.choices then return nil end
  local answer=type(item.correctAnswer)=='table' and item.correctAnswer[1] or item.correctAnswer
  if tostring(answer) ~= rule.answer then return nil end
  return rule
 end
 local function matches(rule, response)
  if rule.choice then return response == rule.choice end
  local value=parseNumber(response)
  return value ~= nil and math.abs(value-rule.value) <= 1e-9
 end
 local function evidenceKey(item)
  return item.stimulusText and item.stimulusText~='' and item.stimulusText or item.itemId
 end
 local service={}
 function service.feedback(profile,item,attempt,now)
  local rule=ruleFor(item)
  if not rule or attempt.correct or not matches(rule,attempt.response) then return nil end
  now=now or os.time()
  local count,opportunities=0,0
  local seen,seenAttempts={},{}
  for i=#(profile.recentAttempts or {}),1,-1 do
   local row=profile.recentAttempts[i]
   if row.satEligible==true and row.hintUsed~=true and row.taskMode=='sat_format' and
    type(row.answeredAt)=='number' and row.answeredAt<=now and row.answeredAt>=now-Feedback.WINDOW_SECONDS and
    not seenAttempts[row.attemptId] then
    seenAttempts[row.attemptId]=true
    local pastItem=items.getById(row.itemId)
    local pastRule=ruleFor(pastItem)
    if pastRule and pastRule.patternId==rule.patternId and row.skillId==pastRule.skillId then
     local key=evidenceKey(pastItem)
     if not seen[key] then
      seen[key]=true;opportunities=opportunities+1
      if not row.correct and matches(pastRule,row.response) then count=count+1 end
      if opportunities>=Feedback.MAX_OPPORTUNITIES then break end
     end
    end
   end
  end
  local recurring=count>=Feedback.THRESHOLD and attempt.satEligible==true and not attempt.hintUsed
  local pattern=Rules.patterns[rule.patternId]
  return {patternId=rule.patternId,label=pattern.label,recurring=recurring,
   evidenceCount=count,opportunities=opportunities,
   message=recurring and ('A similar answer pattern appeared on '..count..' different recent questions. This suggests a strategy to review; it does not tell us exactly how you reasoned.') or
    'This answer could come from the reasoning step below. One response alone does not establish a recurring pattern.',
   explanation=pattern.explanation,remediation=pattern.remediation,
   workedExample=recurring and pattern.workedExample or nil,
   check=recurring and pattern.check or nil,
   evidenceNote=(attempt.satEligible==true and not attempt.hintUsed) and 'Based on first, unassisted answers to distinct questions or passages within 30 days (up to five recent opportunities).' or
    'This assisted or repeated answer does not add independent pattern evidence.'}
 end
 return service
end
return Feedback

