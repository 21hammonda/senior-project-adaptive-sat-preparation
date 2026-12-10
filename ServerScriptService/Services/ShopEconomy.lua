-- Currency rewards measure participation but they never change learning estimates
local Catalog=require(game:GetService('ReplicatedStorage').Data.ShopCatalog)
local E={}
local function integer(n,max)
 return type(n)=='number' and n==n and n>=0 and n<=max and n==math.floor(n)
end
local function day(now) return math.floor(now/86400) end
function E.restore(raw,now)
 local s={version=1,quills=50,owned={JN05=true,JN01=true},equipped={S06='JN05',S15='JN01'},paidItems={},answered=0,claimed={},day=day(now),reviewed={},reviewCount=0,testCount=0,testIds={},dailyBonus=false}
 if type(raw)~='table' then return s end
 if integer(raw.quills,10000000) then s.quills=raw.quills end
 if integer(raw.answered,1000000) then s.answered=raw.answered end
 for id in pairs(Catalog.items) do
  if type(raw.owned)=='table' and raw.owned[id]==true then s.owned[id]=true end
 end
 if type(raw.equipped)=='table' then
  for slot,id in pairs(raw.equipped) do
   local item=Catalog.items[id]
   if item and item.active and s.owned[id] and Catalog.slots[slot] and item.fits[slot] then s.equipped[slot]=id end
  end
 end
 local n=0
 if type(raw.paidItems)=='table' then for id,v in pairs(raw.paidItems) do
  if n<2000 and type(id)=='string' and #id<=64 and v==true then s.paidItems[id]=true;n=n+1 end
 end end
 if type(raw.claimed)=='table' then for id in pairs(Catalog.items) do if raw.claimed[id]==true then s.claimed[id]=true end end end
 if raw.day==s.day then
  s.dailyBonus=raw.dailyBonus==true
  if integer(raw.reviewCount,25) then s.reviewCount=raw.reviewCount end
  if integer(raw.testCount,3) then s.testCount=raw.testCount end
  n=0
  if type(raw.reviewed)=='table' then for id,v in pairs(raw.reviewed) do if n<25 and type(id)=='string' and #id<=64 and v==true then s.reviewed[id]=true;n=n+1 end end end
  n=0
  if type(raw.testIds)=='table' then for id,v in pairs(raw.testIds) do if n<64 and type(id)=='string' and #id<=64 and v==true then s.testIds[id]=true;n=n+1 end end end
 end
 return s
end
local function current(profile,now)
 local s=profile.shop
 if not s then s=E.restore(nil,now);profile.shop=s end
 if s.day~=day(now) then s.day=day(now);s.reviewed={};s.reviewCount=0;s.testCount=0;s.testIds={};s.dailyBonus=false end
 return s
end
function E.attempt(profile,a,now)
 local s=current(profile,now);local amount=0
 if not s.dailyBonus then amount=amount+20;s.dailyBonus=true end
 if a.firstAttempt and not s.paidItems[a.itemId] then
  s.paidItems[a.itemId]=true;s.answered=s.answered+1
  amount=amount+10+(a.correct and 5 or 0)
  if s.answered%5==0 then amount=amount+20 end
 elseif not s.paidItems[a.itemId] then
  -- Previously exposed questions can still earn one first participation reward
  -- Marking them paid too, preventing later submissions from claiming it again
  s.paidItems[a.itemId]=true;s.answered=s.answered+1
  amount=amount+10+(a.correct and 5 or 0)
  if s.answered%5==0 then amount=amount+20 end
 elseif not s.reviewed[a.itemId] and s.reviewCount<25 then
  s.reviewed[a.itemId]=true;s.reviewCount=s.reviewCount+1;amount=amount+2
 end
 s.quills=s.quills+amount
 -- A transparent practice milestone; this is not a validated mastery judgment.
 local c=profile.evidence and profile.evidence['M-ALG-01']
 if c and (c.satEligibleAttempts or 0)>=8 and (c.satEligibleCorrect or 0)>=5 and not s.claimed.RQ01 then
  s.claimed.RQ01=true;s.owned.RQ01=true;s.quills=s.quills+30;amount=amount+30
 end
 return amount
end
function E.test(profile,result,now)
 local s=current(profile,now)
 if s.testIds[result.sessionId] then return 0 end
 -- Every finish is memoized in AssessmentService too
 -- bound stored IDs per day
 local count=0 for _ in pairs(s.testIds) do count=count+1 end
 if count>=64 then return 0 end
 s.testIds[result.sessionId]=true
 if result.answered>=3 and result.answered>=math.ceil(result.total*.8) and s.testCount<3 then
  s.testCount=s.testCount+1;s.quills=s.quills+20;return 20
 end
 return 0
end
function E.purchase(profile,id)
 local s=profile.shop;local item=Catalog.items[id]
 if not item or not item.active or item.acquisition~='Buy' then return false,'This item is not for sale yet.' end
 if s.owned[id] then return true,'Already owned.' end
 if s.quills<item.price then return false,'Keep practicing to earn '..(item.price-s.quills)..' more LC.' end
 s.quills=s.quills-item.price;s.owned[id]=true
 return true,'Purchased. Choose Equip to use it.'
end
function E.equip(profile,id,slot)
 local s=profile.shop;local item=Catalog.items[id]
 if not item or not item.active or not s.owned[id] or not item.fits[slot] or not Catalog.slots[slot] then return false,'Choose an owned item and a compatible slot.' end
 s.equipped[slot]=id;return true,'Equipped.'
end
return E
