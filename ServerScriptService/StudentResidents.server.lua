-- Small, bounded ambient routines
-- Missing scenery disables this feature gracefully
local PathfindingService=game:GetService('PathfindingService')
local RunService=game:GetService('RunService')
local config=require(game:GetService('ReplicatedStorage'):WaitForChild('NPCResidents'))
local environment=workspace:WaitForChild('Environment',15)
local folder=environment and environment:WaitForChild('StudentResidents',15)
if not folder then warn('Student residents: scene has not been installed');return end
for index,c in ipairs(config) do
 local npc=folder:FindFirstChild(c.Id)
 if not npc then warn('Missing resident '..c.Id);continue end
 local hum=npc:FindFirstChildOfClass('Humanoid')
 local root=npc:FindFirstChild('HumanoidRootPart')
 if not hum or not root then continue end
 root.Anchored=false;root:SetNetworkOwner(nil);hum.WalkSpeed=7;hum.AutoJumpEnabled=false
 local pauseUntil=0
 local prompt=npc.Head:FindFirstChild('GreetResident')
 if prompt then prompt.Triggered:Connect(function(player)
  local character=player.Character;local p=character and character:FindFirstChild('HumanoidRootPart')
  if p and (p.Position-root.Position).Magnitude<=12 then pauseUntil=os.clock()+7 end
 end) end
 -- Asset-free R6 walking animation; original joint positions are preserved
 local joints={}
 for _,name in ipairs({'Left Hip','Right Hip','Left Shoulder','Right Shoulder'}) do
  local joint=npc.Torso:FindFirstChild(name)
  if joint then table.insert(joints,{Joint=joint,Base=joint.C0,Sign=(name=='Left Hip' or name=='Right Shoulder') and 1 or -1}) end
 end
 local animation=RunService.Heartbeat:Connect(function()
  if not npc.Parent then return end
  local v=root.AssemblyLinearVelocity
  local moving=Vector3.new(v.X,0,v.Z).Magnitude>1
  for _,j in ipairs(joints) do j.Joint.C0=j.Base*CFrame.Angles(0,0,moving and math.sin(os.clock()*7)*.35*j.Sign or 0) end
 end)
 task.spawn(function()
  local function alive() return npc.Parent~=nil and hum.Health>0 end
  local function walk(destination)
   if not alive() then return false end
   local path=PathfindingService:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=false,WaypointSpacing=3})
   local ok=pcall(function() path:ComputeAsync(root.Position,destination) end)
   if not ok or path.Status~=Enum.PathStatus.Success then path:Destroy();return false end
   local points=path:GetWaypoints()
   -- Ground-floor study routes; reject unexpected upper-floor detours
   for _,point in ipairs(points) do if point.Position.Y>12 or point.Position.Y< -5 then path:Destroy();return false end end
   local blocked=false;local current=1
   local connection=path.Blocked:Connect(function(i) if i>=current then blocked=true end end)
   local success=true
   for i,point in ipairs(points) do
    current=i
    if not alive() or blocked then success=false;break end
    while alive() and os.clock()<pauseUntil do hum:MoveTo(root.Position);task.wait(.2) end
    hum:MoveTo(point.Position)
    local deadline=os.clock()+6
    while alive() and not blocked and os.clock()<deadline do
     local d=root.Position-point.Position
     if Vector3.new(d.X,0,d.Z).Magnitude<1.6 then break end
     if os.clock()<pauseUntil then
      hum:MoveTo(root.Position)
      while alive() and os.clock()<pauseUntil do task.wait(.2) end
      deadline=os.clock()+6;hum:MoveTo(point.Position)
     end
     task.wait(.1)
    end
    local delta=root.Position-point.Position
    if not alive() or blocked or Vector3.new(delta.X,0,delta.Z).Magnitude>=1.6 then success=false;break end
   end
   connection:Disconnect();path:Destroy();hum:MoveTo(root.Position)
   return success
  end
  task.wait(index*6)
  while alive() do
   npc:SetAttribute('Activity','Studying');task.wait(math.random(18,30))
   for _,point in ipairs(c.Route) do
    if not alive() then break end
    npc:SetAttribute('Activity','Walking')
    if not walk(point) then npc:SetAttribute('Activity','Waiting for a clear path');task.wait(10);break end
    npc:SetAttribute('Activity','Taking a break');task.wait(math.random(3,7))
   end
   if alive() then
    npc:SetAttribute('Activity','Returning to study')
    if walk(c.Home) then root.CFrame=CFrame.lookAt(root.Position,root.Position+Vector3.new(1,0,0))
    else npc:SetAttribute('Activity','Waiting for a clear path');task.wait(15) end
   end
  end
  animation:Disconnect()
 end)
end

