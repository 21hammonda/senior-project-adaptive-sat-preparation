-- Shared nonmodal, viewport-constrained tool shell and content survives closing
local UIS=game:GetService('UserInputService')
local Tool={}
function Tool.new(parent,name,title,width,height,C)
 local connections={}
 local function make(kind,p,props) local o=Instance.new(kind) for k,v in pairs(props) do o[k]=v end o.Parent=p return o end
 local root=make('Frame',parent,{Name=name,Size=UDim2.fromOffset(width,height),Position=UDim2.fromOffset(20,110),Visible=false,BackgroundColor3=C.paper,BorderSizePixel=0,ZIndex=60})
 make('UICorner',root,{CornerRadius=UDim.new(0,12)}) make('UIStroke',root,{Color=Color3.fromRGB(111,79,50),Thickness=2})
 local scale=make('UIScale',root,{Scale=1})
 local header=make('TextButton',root,{Name='DragHeader',Size=UDim2.new(1,-48,0,44),BackgroundTransparency=1,Text='  '..title,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=C.ink,Font=Enum.Font.BuilderSansBold,TextSize=19,AutoButtonColor=false})
 local close=make('TextButton',root,{Name='Close',Position=UDim2.new(1,-42,0,6),Size=UDim2.fromOffset(34,32),BackgroundColor3=C.cream,Text='×',TextColor3=C.ink,Font=Enum.Font.BuilderSans,TextSize=25,BorderSizePixel=0}) make('UICorner',close,{CornerRadius=UDim.new(0,8)})
 local body=make('Frame',root,{Name='Body',Position=UDim2.fromOffset(0,46),Size=UDim2.new(1,0,1,-46),BackgroundTransparency=1,ClipsDescendants=true})
 local surface=parent:IsA('ScreenGui') and parent:FindFirstChild('Backdrop') or parent
 local function viewport() return surface and surface.AbsoluteSize or workspace.CurrentCamera.ViewportSize end
 local desired=Vector2.new(width,height)
 local function clamp()
  local v=viewport() scale.Scale=math.min(.8,(v.X-16)/width,(v.Y*.78)/height)
  root.Size=UDim2.fromOffset(math.min(desired.X,(v.X-16)/scale.Scale),math.min(desired.Y,(v.Y-16)/scale.Scale))
  root.Position=UDim2.fromOffset(math.clamp(root.Position.X.Offset,8,math.max(8,v.X-root.AbsoluteSize.X-8)),math.clamp(root.Position.Y.Offset,8,math.max(8,v.Y-root.AbsoluteSize.Y-8)))
 end
 local drag,start,origin,resizeAxis,initialSize
 local function resizeHandle(name,pos,size,axis,glyph)
  local h=make('TextButton',root,{Name=name,Position=pos,Size=size,BackgroundTransparency=1,Text=glyph or '',Font=Enum.Font.BuilderSansBold,TextSize=22,TextColor3=C.ink,ZIndex=10,Active=true})
  table.insert(connections,h.InputBegan:Connect(function(i)
   if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=i resizeAxis=axis start=Vector2.new(i.Position.X,i.Position.Y) initialSize=Vector2.new(root.Size.X.Offset,root.Size.Y.Offset) end
  end))
 end
 resizeHandle('ResizeWidth',UDim2.new(1,-10,0,44),UDim2.new(0,10,1,-66),Vector2.new(1,0))
 resizeHandle('ResizeHeight',UDim2.new(0,10,1,-10),UDim2.new(1,-36,0,10),Vector2.new(0,1))
 resizeHandle('ResizeCorner',UDim2.new(1,-28,1,-28),UDim2.fromOffset(28,28),Vector2.new(1,1),'◢')
 table.insert(connections,header.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=i resizeAxis=nil start=Vector2.new(i.Position.X,i.Position.Y) origin=Vector2.new(root.Position.X.Offset,root.Position.Y.Offset) end end))
 table.insert(connections,UIS.InputChanged:Connect(function(i) if drag and (i==drag or i.UserInputType==Enum.UserInputType.MouseMovement) then local delta=Vector2.new(i.Position.X,i.Position.Y)-start if resizeAxis then
   local v=viewport() local pos=Vector2.new(root.Position.X.Offset,root.Position.Y.Offset)
   local candidate=initialSize+delta/scale.Scale*resizeAxis
   desired=Vector2.new(math.clamp(candidate.X,width,(v.X-16)/scale.Scale),math.clamp(candidate.Y,height,(v.Y-16)/scale.Scale))
  else root.Position=UDim2.fromOffset(origin.X+delta.X,origin.Y+delta.Y) end clamp() end end))
 table.insert(connections,UIS.InputEnded:Connect(function(i) if i==drag or i.UserInputType==Enum.UserInputType.MouseButton1 then drag=nil end end))
 if surface then table.insert(connections,surface:GetPropertyChangedSignal('AbsoluteSize'):Connect(clamp)) end
 close.Activated:Connect(function() root.Visible=false drag=nil end)
 root.Destroying:Connect(function() for _,c in ipairs(connections) do c:Disconnect() end end)
 local api={Root=root,Body=body}
 function api.open() root.Visible=true clamp() end
 function api.close() root.Visible=false drag=nil end
 function api.isOpen() return root.Visible end
 return api
end
return Tool

