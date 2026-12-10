-- EWMA baseline, deliberately does not interpret time away as lost knowledge
local Recency = {WEIGHT=0.3, VERSION=1}
function Recency.initial()
 return {value=0.5,count=0,partialHistory=false}
end
function Recency.update(state,correct)
 return {value=Recency.WEIGHT*(correct and 1 or 0)+(1-Recency.WEIGHT)*state.value,
  count=state.count+1,partialHistory=state.partialHistory==true}
end
function Recency.restore(profile,stored)
 local result={}
 for skill,counts in pairs(profile.evidence or {}) do
  local state=type(stored)=='table' and stored[skill]
  if type(state)=='table' and type(state.value)=='number' and state.value>=0 and state.value<=1
   and type(state.count)=='number' and state.count>=0 and state.count<math.huge and state.count==math.floor(state.count)
   and state.count<=(counts.satEligibleAttempts or 0) then
   result[skill]={value=state.value,count=state.count,partialHistory=state.partialHistory==true}
  else
   state=Recency.initial()
   for _,row in ipairs((profile.skillHistory or {})[skill] or {}) do
    if row.satEligible then state=Recency.update(state,row.correct) end
   end
   state.partialHistory=state.count~=(counts.satEligibleAttempts or 0)
   result[skill]=state
  end
 end
 return result
end
return Recency
