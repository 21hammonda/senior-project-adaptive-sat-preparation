-- Depth expansion keeps the hallway-facing doors at their original positions 
local Layout={VERSION=2}
local function part(parent,name,size,cf,color)
 local p=Instance.new('Part');p.Name=name;p.Size=size;p.CFrame=cf;p.Anchored=true;p.Color=color or Color3.fromRGB(173,140,103);p.Material=Enum.Material.Wood;p.Parent=parent;return p
end
function Layout.prepare(room)
 local shell=room:FindFirstChild('Shell');if not shell then return end
 local floor=shell:FindFirstChild('RoomFloor');if not floor then return end
 if (room:GetAttribute('ShopRoomVersion') or 0)<Layout.VERSION then
  local window=shell:FindFirstChild('ScholarWindow')
  local door=shell:FindFirstChild('DoorHead')
  assert(window and door,'Missing room shell markers')
  local wcf=window:GetBoundingBox();local sign=wcf.Position.Z<floor.Position.Z and -1 or 1
  -- The source rooms are 24 studs deep - extend eight studs toward the window
  for _,p in ipairs(shell:GetChildren()) do
   if p==window then window:PivotTo(window:GetPivot()+Vector3.new(0,0,sign*8))
   elseif p:IsA('BasePart') and (p.Name=='RoomFloor' or p.Name=='SideWall' or p.Name=='Cornice' or p.Name=='Ceiling') then
    p.Size=p.Size+Vector3.new(0,0,8);p.CFrame=p.CFrame+Vector3.new(0,0,sign*4)
   end
  end
  room:SetAttribute('ShopRoomVersion',Layout.VERSION)
 end
 local door=shell:FindFirstChild('DoorHead')
 local origin=Vector3.new(floor.Position.X,floor.Position.Y+floor.Size.Y/2,door.Position.Z)
 local frame=CFrame.lookAt(origin,Vector3.new(floor.Position.X,origin.Y,floor.Position.Z))
 local anchors=room:FindFirstChild('DecorSlots')
 if not anchors then
  anchors=Instance.new('Folder');anchors.Name='DecorSlots';anchors.Parent=room
 end
 local ceiling=shell:FindFirstChild('Ceiling')
 local ceilingY=ceiling and ceiling.Position.Y-ceiling.Size.Y/2-origin.Y or 13
 local definitions={
  S06={0,0,-23},S15={0,0,-18},S07={-2.2,3.3,-23},S08={2.2,3.3,-23},
  S14={0,.025,-12},S05={7.84,7,-21},S20={7.84,7,-10},S18={-7,7.5,-23},S19={-7,10.8,-24},S01={0,ceilingY-.15,-17},DR2={0,door.Position.Y-origin.Y,-.65},S03={-3,3.1,-30.4},S02={0,3.5,-30.8},
  S11={-7,0,-16},S09={-7,4.2,-24},S10={-7,0,-24},S12={6,0,-25},S16={5,0,-12},
 }
 for id,v in pairs(definitions) do
  local p=anchors:FindFirstChild(id) or part(anchors,id,Vector3.new(.1,.1,.1),frame*CFrame.new(v[1],v[2],v[3]));p.CFrame=frame*CFrame.new(v[1],v[2],v[3]);p.Transparency=1;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
  if id=='S05' or id=='S20' then p.CFrame=frame*CFrame.new(v[1],v[2],v[3])*CFrame.Angles(0,math.rad(90),0) end
  if id=='S02' then p.CFrame=frame*CFrame.new(v[1],v[2],v[3])*CFrame.Angles(0,math.pi,0) end
 end
 -- Match stool orientation to the desk in either wing and in cloned annex rooms
 local seatPosition=anchors.S15.Position
 local deskPosition=anchors.S06.Position
 anchors.S15.CFrame=CFrame.lookAt(seatPosition,Vector3.new(deskPosition.X,seatPosition.Y,deskPosition.Z))
 -- A sill supports plants and a small pedestal holds the first earned relic
 local oldFixed=room:FindFirstChild('ShopFixedFurniture')
 if oldFixed then oldFixed:Destroy() end
 local fixed=Instance.new('Folder');fixed.Name='ShopFixedFurniture';fixed.Parent=room
 part(fixed,'WindowSill',Vector3.new(12,.25,1.6),frame*CFrame.new(0,2.95,-30.3))
 part(fixed,'RelicPedestal',Vector3.new(2.5,2.5,2.5),frame*CFrame.new(-7,1.25,-16))
 part(fixed,'DisplayShelf',Vector3.new(2,.2,3),frame*CFrame.new(-7,4.1,-24))
 for _,id in ipairs({'S18','S19'}) do
  part(fixed,'DisplayShelf'..id,Vector3.new(2,.2,3),anchors[id].CFrame*CFrame.new(0,-.1,0))
 end
 -- Mount on the actual door panel when the shell supplies one lol
 for _,panel in ipairs(room:GetDescendants()) do
  if panel:IsA('BasePart') and panel.Name:lower():find('door') and panel.Size.Y>5 and math.min(panel.Size.X,panel.Size.Z)<1.5 and math.max(panel.Size.X,panel.Size.Z)>2 then
   local normal=panel.Size.X<panel.Size.Z and panel.CFrame.RightVector or panel.CFrame.LookVector
   if normal:Dot(floor.Position-panel.Position)<0 then normal=-normal end
   local center=panel.Position+Vector3.new(0,panel.Size.Y*.14,0)+normal*(math.min(panel.Size.X,panel.Size.Z)/2+.18)
   anchors.DR2.CFrame=CFrame.lookAt(center,center+normal)
   break
  end
 end
 anchors.S11.CFrame=frame*CFrame.new(-7,2.5,-16)
 return frame,anchors
end
return Layout
