-- Matches my Convex two-step welcome
-- Comfort never updates model evidence
local S={VERSION=2}
function S.cleanAnswers(raw)
 raw=type(raw)=='table' and raw or {}
 return {comfort=({new=true,building=true,confident=true})[raw.comfort] and raw.comfort or nil,
 path=raw.path=='focused' and 'focused' or 'checkin',
 scope=type(raw.scope)=='string' and #raw.scope<=64 and raw.scope or nil}
end
function S.restore(raw)
 if type(raw)~='table' or raw.version~=S.VERSION then return {version=2,state='new',step=1,answers={path='checkin'}} end
 return {version=2,state=({new=true,in_progress=true,completed=true,skipped=true})[raw.state] and raw.state or 'new',
 step=raw.step==2 and 2 or 1,answers=S.cleanAnswers(raw.answers)}
end
function S.recommend(a)
 a=S.cleanAnswers(a)
 local check=a.path=='checkin'
 local scope=check and 'adaptive:checkin' or 'adaptive:'..(a.scope or 'subject:RW')
 return {kind='practice',scope=scope,subject=check and 'M' or (scope:find('RW',1,true) and 'RW' or 'M'),
 label=check and 'Starting-point check-in' or 'Focused practice'}
end
function S.new(data,assessmentActive,items,selectScope)
 local function catalog()
  local rows={}
  for _,subject in ipairs(items.getCatalog()) do
   table.insert(rows,{scope='subject:'..subject.id,label=subject.name,group='Sections',subject=subject.id})
  end
  for _,subject in ipairs(items.getCatalog()) do
   for _,domain in ipairs(subject.domains) do
    table.insert(rows,{scope='domain:'..domain.id,label=domain.name,group='Topics',subject=subject.id})
   end
  end
  for _,subject in ipairs(items.getCatalog()) do
   for _,domain in ipairs(subject.domains) do for _,skill in ipairs(domain.skills) do
    table.insert(rows,{scope='skill:'..skill.id,label=skill.name,group='Skills',subject=subject.id})
   end end
  end
  return rows
 end
 local function focusedScope(a)
  for _,row in ipairs(catalog()) do if row.scope==a.scope then return row end end
 end
 return function(player,payload)
  if assessmentActive(player) then return {status='blocked',message='Finish your current assessment before opening the welcome guide.'} end
  if type(payload)~='table' then return {status='invalid',message='Please try again.'} end
  local profile=data.get(player)
  local row=S.restore(profile.onboarding)
  if payload.action=='finishGuide' or payload.action=='dismissGuide' then
   local nextState=payload.action=='finishGuide' and 'completed' or row.state=='completed' and 'completed' or 'skipped'
   if nextState~=row.state then
    row.state=nextState
    row.step=2
    profile.onboarding=row
    data.requestSave(player)
   end
  elseif payload.action=='save' or payload.action=='complete' or payload.action=='skip' then
   if payload.step~=1 and payload.step~=2 then return {status='invalid',message='Please try again.'} end
   local a=S.cleanAnswers(payload.answers)
   if payload.action~='skip' and (not a.comfort or (payload.action=='complete' and a.path=='focused' and not focusedScope(a))) then
    return {status='invalid',message='Choose your comfort level and an available practice focus.'}
   end
   if payload.action=='complete' then
    local selected=selectScope(player,S.recommend(a).scope)
    if selected.status~='selected' then return selected end
   end
   row={version=2,step=payload.step,answers=a,state=payload.action=='complete' and 'completed' or payload.action=='skip' and 'skipped' or 'in_progress'}
   profile.onboarding=row data.requestSave(player)
  elseif payload.action~='get' then return {status='invalid',message='Please try again.'} end
  local recommendation=S.recommend(row.answers)
  local focus=focusedScope(row.answers)
  if row.answers.path=='focused' and focus then recommendation.subject=focus.subject recommendation.label='Focused '..focus.label end
  local saved=profile.practiceGroups and profile.practiceGroups[recommendation.scope]
  local position=saved and saved.position or 1
  if recommendation.scope=='adaptive:checkin' then recommendation.subject=position>12 and 'RW' or 'M' end
  local resume=row.state=='completed' and profile.activePracticeScope==recommendation.scope and position<=items.count(recommendation.scope)
  return {status='ok',onboarding=row,recommendation=recommendation,resume=resume,catalog=catalog(),persistent=data.isPersistent(player)}
 end
end
return S
