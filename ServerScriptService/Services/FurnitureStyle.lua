-- Applies the notebook furniture collection to existing world furniture
-- Models keep their positions and their original geometry for rollback test
local CollectionService = game:GetService('CollectionService')
local Style = {}
local VERSION = 1
local function kindOf(model)
 local n=model.Name:lower()
 if model:FindFirstChild('SeatCollision') then
  if n:find('stool') then return 'stool' end
  if n:find('stonebench') then return 'stonebench' end
  if n:find('bench') or n:find('window') then return 'bench' end
  return 'chair'
 end
 if n:find('bookshelf') or n:find('bookcase') then return 'bookshelf' end
 if model:FindFirstChild('TableTopCollision') and n~='centralindex' and n~='geometricinstrument' then return 'desk' end
end

function Style.apply(model,templates)
 if model:GetAttribute('NotebookFurnitureVersion') == VERSION then return false end
 local kind=kindOf(model)
 local original=model:FindFirstChild('Visual')
 if not kind or not original or not original:IsA('BasePart') then return false end
 local template=templates:FindFirstChild(kind)
 assert(template,'Missing furniture template: '..kind)
 local pivot=model:GetPivot()
 local target=original.Size
 local bounds=template:GetAttribute('TemplateSize')
 local center=template:GetAttribute('TemplateCenter')
 local origin=center-Vector3.new(0,bounds.Y/2,0)
 local ratio=target/bounds
 local oldSeat=model:FindFirstChild('SeatCollision')
 local seatTop=oldSeat and (pivot:PointToObjectSpace(oldSeat.Position).Y+oldSeat.Size.Y/2)
 local fromSeat=template:GetAttribute('SeatTop')
 local function mapY(y)
  local h=y-origin.Y
  if seatTop and fromSeat and fromSeat<bounds.Y-.01 then
   if y<=fromSeat then return h*seatTop/(fromSeat-origin.Y) end
   return seatTop+(y-fromSeat)*(target.Y-seatTop)/(bounds.Y+origin.Y-fromSeat)
  end
  return h*ratio.Y
 end
 local styled=template:Clone() styled.Name='NotebookStyle'
 for _,p in ipairs(styled:GetDescendants()) do
  if p:IsA('BasePart') then
   local cf=p.CFrame local v=cf.Position
   local sy=mapY(v.Y+p.Size.Y/2)-mapY(v.Y-p.Size.Y/2)
   p.Size=Vector3.new(p.Size.X*ratio.X,math.max(.015,sy),p.Size.Z*ratio.Z)
   p.CFrame=pivot*CFrame.new((v.X-origin.X)*ratio.X,mapY(v.Y),(v.Z-origin.Z)*ratio.Z)*cf.Rotation
   p.Anchored=true p.CanCollide=true p.CanTouch=false p.CanQuery=true
   if p.Name:find('Book') or p.Name:find('Pages') or p.Name:find('Pull') or p.Name=='WritingMat' then p.CanCollide=false end
   if p:IsA('UnionOperation') then p.CollisionFidelity=Enum.CollisionFidelity.Box end
  end
 end
 styled.WorldPivot=pivot
 -- Hide and disable originals only after the replacement is fully prepared.
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA('BasePart') then
   p:SetAttribute('NotebookOriginalTransparency',p.Transparency)
   p:SetAttribute('NotebookOriginalCanCollide',p.CanCollide)
   p:SetAttribute('NotebookOriginalCanTouch',p.CanTouch)
   p:SetAttribute('NotebookOriginalCanQuery',p.CanQuery)
   p.Transparency=1 p.CanCollide=false p.CanTouch=false p.CanQuery=false
  end
 end
 styled.Parent=model
 if oldSeat then
  local count=(kind=='bench' or kind=='stonebench') and 3 or 1
  for i=1,count do
   local seat=Instance.new('Seat') seat.Name='SitSeat'..i
   seat.Size=Vector3.new(math.min(2.1,target.X/count-.1),.2,math.min(1.6,target.Z*.7))
   local x=count==1 and 0 or (i-2)*target.X*.32
   seat.CFrame=pivot*CFrame.new(x,seatTop-.1,-target.Z*.07)
   seat.Anchored=true seat.Transparency=1 seat.CanCollide=false seat.CanTouch=false seat.CanQuery=false
   seat:SetAttribute('FurnitureKind',kind)
   local attachment=Instance.new('Attachment') attachment.Name='SitPromptAnchor'
   attachment.Position=Vector3.new(0,1.25,-.15) attachment.Parent=seat
   local prompt=Instance.new('ProximityPrompt') prompt.Name='SitPrompt'
   prompt.ActionText='Sit down' prompt.ObjectText=count>1 and 'Bench' or (kind=='stool' and 'Stool' or 'Chair')
   prompt.KeyboardKeyCode=Enum.KeyCode.E prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
   prompt.HoldDuration=0 prompt.MaxActivationDistance=7 prompt.RequiresLineOfSight=true
   prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton
   prompt.Parent=attachment seat.Parent=styled
   CollectionService:AddTag(seat,'StudyFurnitureSeat')
  end
 end
 model:SetAttribute('NotebookFurnitureVersion',VERSION)
 model:SetAttribute('NotebookFurnitureKind',kind)
 return true
end

function Style.applyAll(root,templates)
 local count=0
 for _,m in ipairs(root:GetDescendants()) do
  if m:IsA('Model') and Style.apply(m,templates) then count+=1 end
 end
 return count
end

function Style.restore(model)
 local styled=model:FindFirstChild('NotebookStyle')
 if styled then styled:Destroy() end
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA('BasePart') and p:GetAttribute('NotebookOriginalTransparency')~=nil then
   p.Transparency=p:GetAttribute('NotebookOriginalTransparency')
   p.CanCollide=p:GetAttribute('NotebookOriginalCanCollide')
   p.CanTouch=p:GetAttribute('NotebookOriginalCanTouch')
   p.CanQuery=p:GetAttribute('NotebookOriginalCanQuery')
   for _,key in ipairs({'Transparency','CanCollide','CanTouch','CanQuery'}) do p:SetAttribute('NotebookOriginal'..key,nil) end
  end
 end
 model:SetAttribute('NotebookFurnitureVersion',nil)
 model:SetAttribute('NotebookFurnitureKind',nil)
end
return Style
