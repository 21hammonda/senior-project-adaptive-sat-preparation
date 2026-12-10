local RS=game:GetService('ReplicatedStorage')
local Players=game:GetService('Players')
local Catalog=require(RS.Data.ShopCatalog)
local Economy=require(script.Parent.ShopEconomy)
local Factory=require(script.Parent.ShopAssetFactory)
local Rooms=require(script.Parent.PersonalRoomService)
local Developer=require(script.Parent.ShopDeveloper)
local Stock=require(script.Parent.BookshopStock)
local Bookshop={}
function Bookshop.start(profiles,assessment)
 local assets=Factory.ensure(game:GetService('ServerStorage'),Catalog)
 local preview=RS:FindFirstChild('ShopPreviews')
 if preview then preview:Destroy() end
 preview=assets:Clone();preview.Name='ShopPreviews'
 for _,v in ipairs(preview:GetDescendants()) do if v:IsA('ProximityPrompt') or v:IsA('Light') then v:Destroy() end end
 preview.Parent=RS
 local rooms=Rooms.new(workspace:WaitForChild('Environment'),assets)
 local remotes=RS:WaitForChild('Remotes')
 local remote=Instance.new('RemoteFunction');remote.Name='Bookshop';remote.Parent=remotes
 local open=Instance.new('RemoteEvent');open.Name='OpenBookshop';open.Parent=remotes
 local last={}
 local rotation=Stock.new(Catalog)
 local function attributes(player,p)
  player:SetAttribute('Quills',p.shop.quills)
  player:SetAttribute('NotebookCover',p.shop.equipped.BP1 or '')
  player:SetAttribute('FlashcardBack',p.shop.equipped.BP3 or '')
 end
 local function snapshot(player,message)
  local p=profiles.get(player);attributes(player,p)
  local lineup,restockAt=rotation.window(workspace:GetServerTimeNow())
  local list={}
  for id,item in pairs(Catalog.items) do if item.active then
   local fits={} for slot in pairs(item.fits) do if Catalog.slots[slot] then table.insert(fits,{id=slot,name=Catalog.slots[slot].name}) end end
   table.sort(fits,function(a,b) return a.id<b.id end)
   table.insert(list,{id=id,name=item.name,category=item.category,group=Stock.group(item),inStock=rotation.includes(id,lineup),price=item.price,acquisition=item.acquisition,requirement=item.requirement,slots=fits,owned=p.shop.owned[id]==true})
  end end
  table.sort(list,function(a,b) if a.category~=b.category then return a.category<b.category end return a.id<b.id end)
  return {status='ok',message=message,quills=p.shop.quills,items=list,restockAt=restockAt,restockInterval=Stock.interval,equipped=p.shop.equipped,developerTools=Developer.isAuthorized(player),
   roomId=player:GetAttribute('PersonalRoomId'),persistent=profiles.isPersistent(player),
   notice=profiles.isPersistent(player) and 'Progress saves with your profile.' or 'Temporary session: purchases and decorations will not survive leaving.',
   rewards='Learner Credits (LC): 50 welcome LC · 10 per newly rewarded question + 5 if correct · 20 per five questions · 20 daily practice bonus · 20 per completed test (up to three daily). Hints are welcome. Review: 2 per question daily, up to 50.'}
 end
 remote.OnServerInvoke=function(player,payload)
  if not profiles.isReady(player) then return {status='unavailable',message='Your profile is loading. Try again shortly.'} end
  if type(payload)~='table' then return {status='invalid_input',message='Invalid shop request.'} end
  if assessment.active(player) then return {status='unavailable',message='Finish your timed practice before visiting the shop or decorating.'} end
  local now=os.clock();if now-(last[player.UserId] or -math.huge)<.25 then return {status='busy',message='Please wait a moment.'} end
  last[player.UserId]=now
  local p=profiles.get(player);local action=payload.action;local ok,message=true,nil
  if action=='devCredits' then
   ok,message=Developer.grant(player,p,payload.amount)
  elseif action=='buy' then
   if type(payload.itemId)~='string' or #payload.itemId>16 then return {status='invalid_input',message='Choose a catalog item.'} end
   local itemId=payload.itemId
   local item=Catalog.items[itemId]
   local lineup=rotation.window(workspace:GetServerTimeNow())
   if item and item.active and item.acquisition=='Buy' and not p.shop.owned[itemId] and not rotation.includes(itemId,lineup) then
    ok,message=false,'That item is out of stock. Check the current lineup.'
   else
    ok,message=Economy.purchase(p,itemId)
   end
  elseif action=='equip' then
   if type(payload.itemId)~='string' or type(payload.slotId)~='string' then return {status='invalid_input',message='Choose an item and slot.'} end
   ok,message=Economy.equip(p,payload.itemId,payload.slotId)
   if ok then rooms.render(player,p) end
  elseif action=='unequip' then
   local slot=payload.slotId
   if type(slot)~='string' or not Catalog.slots[slot] or slot=='S06' or slot=='S15' then ok=false;message='Your basic desk and seat stay available.'
   else p.shop.equipped[slot]=nil;rooms.render(player,p);message='Put away.' end
  elseif action=='go' then ok,message=rooms.go(player)
  elseif action~='snapshot' then return {status='invalid_input',message='Unknown shop action.'} end
  if ok and action~='snapshot' and action~='go' then profiles.requestSave(player) end
  local result=snapshot(player,message);result.actionSucceeded=ok;return result
 end
 Developer.start(profiles)
 local function added(player)
  task.spawn(function()
   while player.Parent==Players and not profiles.isReady(player) do task.wait(.25) end
   if player.Parent~=Players then return end
   local p=profiles.get(player);rooms.assign(player,p);attributes(player,p)
  end)
 end
 Players.PlayerAdded:Connect(added);for _,p in ipairs(Players:GetPlayers()) do added(p) end
 Players.PlayerRemoving:Connect(function(player) rooms.remove(player);last[player.UserId]=nil end)
 local shop=workspace.Environment:FindFirstChild('StudyShopPreview',true)
 if shop then
  shop:SetAttribute('PreviewOnly',false);shop:SetAttribute('PurchasesEnabled',true)
  local cf=shop:GetBoundingBox();local anchor=shop:FindFirstChild('BookshopInteraction')
  if not anchor then anchor=Instance.new('Part');anchor.Name='BookshopInteraction';anchor.Size=Vector3.new(1,1,1);anchor.CFrame=CFrame.new(cf.Position.X,27,5);anchor.Transparency=1;anchor.Anchored=true;anchor.CanCollide=false;anchor.Parent=shop end
  local prompt=anchor:FindFirstChild('BrowseShop') or Instance.new('ProximityPrompt');prompt.Name='BrowseShop';prompt.ActionText='Browse shop';prompt.ObjectText="The Scholar's Bookshop";prompt.MaxActivationDistance=12;prompt.RequiresLineOfSight=false;prompt.Parent=anchor
  prompt.Triggered:Connect(function(player)
   local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
   if root and (root.Position-anchor.Position).Magnitude<=14 then open:FireClient(player) end
  end)
  local notice=shop:FindFirstChild('PreviewNotice',true)
  if notice then
   local lines={}
   for _,v in ipairs(notice:GetDescendants()) do if v:IsA('TextLabel') then table.insert(lines,v) end end
   table.sort(lines,function(a,b) return a.Position.Y.Scale<b.Position.Y.Scale end)
   if lines[1] then lines[1].Text='MAKE IT YOURS' end
   if lines[2] then lines[2].Text='Earn Learner Credits (LC) through practice. Browse here or open My room · Shop.' end
  end
 end
 return {rooms=rooms}
end
return Bookshop

