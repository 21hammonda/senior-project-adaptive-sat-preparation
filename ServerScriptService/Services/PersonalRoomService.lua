local Players=game:GetService('Players')
local Layout=require(script.Parent.PersonalRoomLayout)
local Catalog=require(game:GetService('ReplicatedStorage').Data.ShopCatalog)
local Rooms={}
function Rooms.new(environment,assets)
 local assigned={};local available={};local frames={};local overflow=0
 local root=environment:WaitForChild('PersonalRoomWings')
 for _,room in ipairs(root:GetDescendants()) do
  if room:IsA('Model') and room:GetAttribute('RoomId') and room:FindFirstChild('Shell') and not room:GetAttribute('ReservedForNPC') then
   local frame=Layout.prepare(room);frames[room]=frame
   room:SetAttribute('OwnerUserId',0);room:SetAttribute('OwnerName','');table.insert(available,room)
   task.wait()
  end
 end
 table.sort(available,function(a,b) return a:GetAttribute('RoomId')<b:GetAttribute('RoomId') end)
 local template=assert(available[1],'No personal room template found')
 local api={}
 function api.assign(player,profile)
  if assigned[player.UserId] then return assigned[player.UserId] end
  local room
  for _,candidate in ipairs(available) do if candidate:GetAttribute('OwnerUserId')==0 then room=candidate;break end end
  if not room then
   -- Overflow studios are reached with My room
   -- ownership never depends on server capacity.
   overflow=overflow+1;room=template:Clone();room.Name='Annex_'..overflow
   room:SetAttribute('RoomId',room.Name);room:SetAttribute('OwnerUserId',0)
   room:PivotTo(CFrame.new(400+overflow*24,37,-80));room.Parent=root
   frames[room]=Layout.prepare(room);table.insert(available,room)
  end
  room:SetAttribute('OwnerUserId',player.UserId);room:SetAttribute('OwnerName',player.DisplayName);room:SetAttribute('ShowroomSample',false)
  assigned[player.UserId]=room;player:SetAttribute('PersonalRoomId',room:GetAttribute('RoomId'))
  local floor=room.Shell.RoomFloor
  local ceiling=room.Shell:FindFirstChild('Ceiling')
  local top=ceiling and ceiling.Position.Y-ceiling.Size.Y/2 or floor.Position.Y+14
  player:SetAttribute('DecorFloorFrame',floor.CFrame)
  player:SetAttribute('DecorRoomSize',Vector3.new(floor.Size.X,top-floor.Position.Y,floor.Size.Z))
  local sign=room:FindFirstChild('OwnerSign')
  if sign then sign:Destroy() end
  local p=Instance.new('Part');p.Name='OwnerSign';p.Size=Vector3.new(.1,.1,.1);p.CFrame=frames[room]*CFrame.new(0,12,.8);p.Transparency=1;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=room
  local g=Instance.new('BillboardGui');g.Size=UDim2.fromOffset(220,46);g.MaxDistance=45;g.AlwaysOnTop=false;g.Parent=p
  local t=Instance.new('TextLabel');t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(52,68,54);t.TextColor3=Color3.fromRGB(248,236,206);t.Font=Enum.Font.Garamond;t.TextSize=22;t.TextWrapped=true;t.Text=player.DisplayName.."'s study";t.Parent=g
  api.render(player,profile)
  return room
 end
 function api.render(player,profile)
  local room=assigned[player.UserId];if not room then return end
  local contents=room:FindFirstChild('EditableContents');local slots=room:FindFirstChild('DecorSlots')
  if not contents or not slots then return end
  for _,old in ipairs(contents:GetChildren()) do if old:GetAttribute('ShopEquipped') then old:Destroy() end end
  for slot,id in pairs(profile.shop.equipped) do
   local item=Catalog.items[id];local anchor=slots:FindFirstChild(slot);local asset=assets:FindFirstChild(id)
   if item and item.active and profile.shop.owned[id] and item.fits[slot] and anchor and asset then
    local m=asset:Clone();m.Name='Equipped_'..slot;m:SetAttribute('ShopEquipped',true);m:SetAttribute('CatalogId',id);m:SetAttribute('SlotId',slot);m:PivotTo(anchor.CFrame);m.Parent=contents
    -- Collection tags are retained by clones
    -- bind their live seat handlers
    for _,seat in ipairs(m:GetDescendants()) do if seat:IsA('Seat') then require(script.Parent.FurnitureSeating).bind(seat) end end
   end
  end
 end
 function api.go(player)
  local room=assigned[player.UserId];local character=player.Character
  if not room or not character then return false,'Your room is still loading.' end
  local humanoid=character:FindFirstChildOfClass('Humanoid');if not humanoid or humanoid.Health<=0 then return false,'Wait for your character to respawn.' end
  humanoid.Sit=false;character:PivotTo(frames[room]*CFrame.new(0,3,-7));return true,'Welcome to your study.'
 end
 function api.remove(player)
  local room=assigned[player.UserId]
  if room then
   room:SetAttribute('OwnerUserId',0);room:SetAttribute('OwnerName','')
   for _,old in ipairs(room.EditableContents:GetChildren()) do if old:GetAttribute('ShopEquipped') then old:Destroy() end end
   local sign=room:FindFirstChild('OwnerSign');if sign then sign:Destroy() end
  end
  assigned[player.UserId]=nil
 end
 return api
end
return Rooms
