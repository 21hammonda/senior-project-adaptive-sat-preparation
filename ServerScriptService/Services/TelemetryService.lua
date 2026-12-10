-- Versioned journal with a rolling checkpoint
-- No free-text notes or player names
local T={MAX_EVENTS=400,MAX_WEIGHT=1000000}
local function weight(x)
 if type(x)=='table' then local n=16;for k,v in pairs(x) do n=n+weight(k)+weight(v) end;return n end
 return type(x)=='string' and #x*2+8 or 24
end
local fields={'mastery','evidence','modelStates','practiceGroups','activePracticeScope','itemExposure','onboarding','assessmentHistory'}
local function copy(x) if type(x)~='table' then return x end local t={} for k,v in pairs(x) do t[k]=copy(v) end return t end
function T.snapshot(profile)
 local out={} for _,k in ipairs(fields) do out[k]=copy(profile[k]) end
 out.credits=profile.shop and profile.shop.quills or 0
 return out
end
local function diff(a,b,path,out)
 if type(a)=='table' and type(b)=='table' then
  for k,v in pairs(a) do local p=copy(path);table.insert(p,k);if b[k]==nil then table.insert(out,{path=p,delete=true}) else diff(v,b[k],p,out) end end
  for k,v in pairs(b) do if a[k]==nil then local p=copy(path);table.insert(p,k);table.insert(out,{path=p,value=copy(v)}) end end
 elseif a~=b then table.insert(out,{path=copy(path),value=copy(b),delete=b==nil}) end
end
function T.apply(state,changes)
 for _,c in ipairs(changes) do
  local parent=state
  for i=1,#c.path-1 do local k=c.path[i];parent[k]=parent[k] or {};parent=parent[k] end
  local key=c.path[#c.path];if c.delete then parent[key]=nil else parent[key]=copy(c.value) end
 end
 return state
end
function T.restore(saved)
 if type(saved)~='table' or saved.schema~=1 or type(saved.events)~='table' or type(saved.baseline)~='table' or type(saved.sequence)~='number' then return nil end
 return copy(saved)
end
function T.new(profiles,newId,clock)
 clock=clock or os.time
 local last,session={},{}
 local api={}
 function api.begin(player)
  local p=profiles.get(player)
  if not p.telemetry then p.telemetry={schema=1,sequence=0,checkpointSequence=0,baseline=T.snapshot(p),events={},trimmed=0,startedAt=clock()} end
  local state=copy(p.telemetry.baseline);p.telemetry.weight=0
  for _,event in ipairs(p.telemetry.events) do T.apply(state,event.changes);p.telemetry.weight=p.telemetry.weight+weight(event) end
  last[player.UserId]=state;session[player.UserId]=newId()
 end
 function api.record(player,event,data)
  if not last[player.UserId] then api.begin(player) end
  local p=profiles.get(player);local log=p.telemetry;local now=T.snapshot(p);local changes={}
  diff(last[player.UserId],now,{},changes)
  log.sequence=log.sequence+1
  table.insert(log.events,{sequence=log.sequence,eventId=newId(),sessionId=session[player.UserId],at=clock(),event=event,data=copy(data or {}),changes=changes})
  log.weight=(log.weight or 0)+weight(log.events[#log.events])
  while #log.events>T.MAX_EVENTS or log.weight>T.MAX_WEIGHT and #log.events>1 do local old=table.remove(log.events,1);log.weight=log.weight-weight(old);T.apply(log.baseline,old.changes);log.checkpointSequence=old.sequence;log.trimmed=log.trimmed+1 end
  last[player.UserId]=now;profiles.requestSave(player)
 end
 function api.export(player)
  if not last[player.UserId] then api.begin(player) end
  api.record(player,'export_requested')
  local p=profiles.get(player);local result=copy(p.telemetry)
  result.current=T.snapshot(p);result.exportedAt=clock();result.persistent=profiles.isPersistent(player)
  result.profileKind=profiles.profileKind();result.coverage='Progression from checkpoint plus retained events. Earlier interaction details are unavailable after trimming; pre-install interactions were never captured.'
  return result
 end
 function api.remove(player) last[player.UserId]=nil;session[player.UserId]=nil end
 return api
end
return T
