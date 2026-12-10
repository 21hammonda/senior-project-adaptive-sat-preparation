local Mastery = {}
local function band(estimate)
 if estimate>=.8 then return 'Strong',3 end
 if estimate>=.6 then return 'Building',2 end
 return 'Developing',1
end
function Mastery.skillStatus(row,available)
 if not available then return 'Progress unavailable',0 end
 if not row or (row.attempts or 0)==0 then return 'Not started',0 end
 if not row.masteryEstimate then return 'Gathering evidence',0 end
 return band(row.masteryEstimate)
end
function Mastery.domainStatus(domain,history)
 if not history then return 'Progress unavailable',0,nil end
 local estimate,rated,practiced=0,0,0
 for _,skill in ipairs(domain.skills) do
  local row=history.skills[skill.id]
  if row and row.attempts>0 then practiced+=1 end
  if row and row.masteryEstimate then estimate+=row.masteryEstimate;rated+=1 end
 end
 local coverage=string.format('%d of %d skills rated',rated,#domain.skills)
 if rated==0 then return practiced>0 and 'Gathering evidence' or 'Not started',0,coverage end
 local name,level=band(estimate/rated)
 return name,level,coverage
end

return Mastery
