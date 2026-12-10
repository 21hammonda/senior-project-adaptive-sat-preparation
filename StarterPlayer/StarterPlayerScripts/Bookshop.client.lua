local Players=game:GetService('Players')
local RS=game:GetService('ReplicatedStorage')
local PromptService=game:GetService('ProximityPromptService')
local player=Players.LocalPlayer
local remotes=RS:WaitForChild('Remotes');local remote=remotes:WaitForChild('Bookshop')
local C={green=Color3.fromRGB(79,119,100),white=Color3.fromRGB(255,249,231),edge=Color3.fromRGB(213,188,145),paper=Color3.fromRGB(248,239,216),ink=Color3.fromRGB(36,58,48),sage=Color3.fromRGB(146,177,149),cream=Color3.fromRGB(230,216,185),gold=Color3.fromRGB(191,153,80)}
local function make(kind,parent,p) local o=Instance.new(kind);for k,v in pairs(p) do o[k]=v end;o.Parent=parent;return o end
local function label(parent,name,text,pos,size,fontSize)
 return make('TextLabel',parent,{Name=name,Text=text,Position=pos,Size=size,BackgroundTransparency=1,TextSize=fontSize or 18,Font=Enum.Font.BuilderSans,TextColor3=C.ink,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(parent,name,text,pos,size)
 local b=make('TextButton',parent,{Name=name,Text=text,Position=pos,Size=size,TextSize=17,Font=Enum.Font.BuilderSansMedium,TextColor3=C.ink,TextWrapped=true,BackgroundColor3=C.sage,BorderSizePixel=0});make('UICorner',b,{CornerRadius=UDim.new(0,12)});make('UIStroke',b,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C.edge,Thickness=1,Transparency=.35});make('UIGradient',b,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(223,218,200)),Rotation=90});return b
end
local gui=make('ScreenGui',player:WaitForChild('PlayerGui'),{Name='BookshopUI',ResetOnSpawn=false,DisplayOrder=95,IgnoreGuiInset=false})
local hud=button(gui,'MyStudy','My room · Shop',UDim2.new(1,-190,1,-64),UDim2.fromOffset(174,44))
require(script.Parent.HudButtonStyle).apply(hud,'Shop')
local decorHud=button(gui,'RoomInventory','',UDim2.new(),UDim2.fromOffset(78,78))
decorHud.Visible=false
decorHud.BackgroundColor3=Color3.fromRGB(79,49,34)
local shelfView=make('ViewportFrame',decorHud,{Name='Bookshelf',BackgroundTransparency=1,Position=UDim2.fromScale(.06,.01),Size=UDim2.fromScale(.88,.70),Ambient=Color3.fromRGB(185,173,171),LightColor=Color3.fromRGB(255,241,216),LightDirection=Vector3.new(-1,-2,-3)})
local camera=make('Camera',shelfView,{FieldOfView=24,CFrame=CFrame.lookAt(Vector3.new(4,3,10),Vector3.new(0,.12,0))})
shelfView.CurrentCamera=camera
local function piece(name,x,y,z,w,h,d,color)
 make('Part',shelfView,{Name=name,Anchored=true,CanCollide=false,CastShadow=false,Material=Enum.Material.SmoothPlastic,Color=Color3.fromHex(color),Size=Vector3.new(w,h,d),Position=Vector3.new(x,y,z)})
end
piece('Back',0,0,-.43,3.1,3.45,.16,'916749')
for _,x in ipairs({-1.51,1.51}) do piece('Lavender side',x,0,0,.18,3.5,1,'AE91C5') end
for _,y in ipairs({-1.65,-.65,.46,1.65}) do piece('Maple shelf',0,y,0,3.14,.14,1.04,'E8B488') end
piece('Divider',0,0,.02,.12,3.25,.95,'CA9366')
local colors={'6EA1D0','8EC4DC','9DA842','DD713E','F4C247','E9A83D'}
for row,base in ipairs({-.58,.53}) do
 for i,x in ipairs({-1.20,-.88,-.55,.40,.74,1.09}) do
  local height=.79+(i%3)*.07
  piece('Book',x,base+height/2,.14,.29,height,.58,colors[(i-1+(row-1)*3)%6+1])
 end
end
piece('Violet storage box',-.78,-1.25,.12,1.13,.65,.7,'A47CC0')
piece('Gold storage box',.78,-1.25,.12,1.13,.65,.7,'E8AA42')
for _,x in ipairs({-.73,.68}) do piece('Top book',x,1.82,0,.95,.19,.61,'F8CE62') end
local function insideOwnRoom()
 local floor=player:GetAttribute('DecorFloorFrame')
 local size=player:GetAttribute('DecorRoomSize')
 local character=player.Character
 local root=character and character:FindFirstChild('HumanoidRootPart')
 if not (root and floor and size and player:GetAttribute('PersonalRoomId')) then return false end
 local pos=floor:PointToObjectSpace(root.Position)
 return math.abs(pos.X)<size.X/2 and math.abs(pos.Z)<size.Z/2 and pos.Y>0 and pos.Y<size.Y
end
local decorLabel=label(decorHud,'Caption','Decor',UDim2.fromScale(0,.70),UDim2.fromScale(1,.28),18)
decorLabel.TextXAlignment=Enum.TextXAlignment.Center
decorLabel.TextColor3=C.white
decorLabel.Font=Enum.Font.BuilderSansExtraBold
local inventory=false
local notebook=player.PlayerGui:WaitForChild('SATNotebook')
local bag=notebook:WaitForChild('Backpack')
local balance=label(gui,'Balance','',UDim2.new(1,-230,1,-97),UDim2.fromOffset(214,26),17);balance.TextXAlignment=Enum.TextXAlignment.Right;balance.Visible=false
local shade=make('Frame',gui,{Name='Shade',Visible=false,Size=UDim2.fromScale(1,1),BackgroundColor3=C.ink,BackgroundTransparency=.3,Active=true})
local panel=make('Frame',shade,{Name='ShopPanel',Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromScale(.94,.88),BackgroundColor3=C.paper,BorderSizePixel=0})
panel.Size=UDim2.fromOffset(1260,780)
local panelScale=make('UIScale',panel,{Scale=1})
local function fitPanel() local size=gui.AbsoluteSize;panelScale.Scale=math.min(1,size.X*.94/1260,size.Y*.90/780) end
gui:GetPropertyChangedSignal('AbsoluteSize'):Connect(fitPanel);fitPanel()
make('UICorner',panel,{CornerRadius=UDim.new(0,26)})
make('UIStroke',panel,{Color=C.white,Thickness=2})
make('UIGradient',panel,{Color=ColorSequence.new(Color3.fromRGB(255,252,240),Color3.fromRGB(239,220,183)),Rotation=90})
local emblem=make('Frame',panel,{Name='ShopEmblem',Position=UDim2.fromOffset(24,14),Size=UDim2.fromOffset(88,84),BackgroundTransparency=1,ClipsDescendants=true})
make('ImageLabel',emblem,{Image='rbxassetid://134604631088339',BackgroundTransparency=1,Position=UDim2.fromScale(-1,0),Size=UDim2.fromScale(2,1)})
local title=label(panel,'Title',"The Scholar's Bookshop",UDim2.fromOffset(128,20),UDim2.new(1,-288,0,38),30);title.Font=Enum.Font.BuilderSansBold
local subtitle=label(panel,'Subtitle','Supplies for a focused and cozy study journey.',UDim2.fromOffset(128,62),UDim2.new(1,-288,0,28),17)
local close=button(panel,'Close','×  Close',UDim2.new(1,-134,0,24),UDim2.fromOffset(110,48));close.BackgroundColor3=C.green;close.TextColor3=C.white;close.Activated:Connect(function() shade.Visible=false end)
local surface=make('Frame',panel,{Name='CatalogSurface',Position=UDim2.fromOffset(16,110),Size=UDim2.new(1,-32,1,-126),BackgroundColor3=C.white,BackgroundTransparency=.25,BorderSizePixel=0})
make('UICorner',surface,{CornerRadius=UDim.new(0,22)});make('UIStroke',surface,{Color=C.white,Thickness=2})
local banner=make('Frame',surface,{Name='RestockBanner',Position=UDim2.fromOffset(14,13),Size=UDim2.new(1,-28,0,39),BackgroundColor3=Color3.fromRGB(49,80,65),BorderSizePixel=0,ClipsDescendants=true})
make('UICorner',banner,{CornerRadius=UDim.new(0,12)})
local bannerTitle=label(banner,'RestockLabel','New stock in',UDim2.fromOffset(17,0),UDim2.new(1,-162,1,-3),17)
bannerTitle.Font=Enum.Font.BuilderSansBold
bannerTitle.TextColor3=C.white
local clock=label(banner,'Countdown','—:—',UDim2.new(1,-128,0,2),UDim2.fromOffset(110,33),24)
clock.Font=Enum.Font.BuilderSansExtraBold
clock.TextColor3=Color3.fromRGB(255,223,145)
clock.TextXAlignment=Enum.TextXAlignment.Right
local progress=make('Frame',banner,{Name='TimeRemaining',Position=UDim2.new(0,0,1,-3),Size=UDim2.new(0,0,0,3),BackgroundColor3=C.gold,BorderSizePixel=0})
local credit=button(surface,'Credits','— LC',UDim2.new(1,-154,0,14),UDim2.fromOffset(138,44));credit.BackgroundColor3=C.green;credit.TextColor3=C.white;credit.Font=Enum.Font.BuilderSansBold;credit.AutoButtonColor=false
local tabs={}
for i,name in ipairs({'All Items','Room Decor','Study Supplies','Plants'}) do
 local t=button(surface,'Category'..i,name,UDim2.new((i-1)*.19,14,0,14),UDim2.new(.19,-10,0,44));tabs[name]=t
end
local go=button(surface,'GoToRoom','My study room →',UDim2.new(1,-206,1,-154),UDim2.fromOffset(190,40));go.TextSize=14
local owned=button(surface,'OwnedFilter','Owned only: Off',UDim2.new(1,-410,1,-154),UDim2.fromOffset(190,40));owned.TextSize=14
local status=label(surface,'Status','',UDim2.new(0,18,1,-104),UDim2.new(1,-36,0,30),13)
local rewardText=label(surface,'RewardGuide','',UDim2.new(0,18,1,-66),UDim2.new(1,-36,0,50),12)
local list=make('ScrollingFrame',surface,{Name='Catalog',Position=UDim2.fromOffset(16,76),Size=UDim2.new(.60,-26,1,-240),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,ScrollBarImageColor3=C.edge,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
make('UIListLayout',list,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})
local details=make('ScrollingFrame',surface,{Name='ItemDetails',Position=UDim2.new(.60,2,0,76),Size=UDim2.new(.40,-18,1,-240),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,ScrollBarImageColor3=C.edge,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
make('UIListLayout',details,{Padding=UDim.new(0,12),SortOrder=Enum.SortOrder.LayoutOrder})
status.TextYAlignment=Enum.TextYAlignment.Top
rewardText.TextYAlignment=Enum.TextYAlignment.Top
local state,selected,onlyOwned,busy=nil,nil,false,false
local category='All Items'
local render,selectItem
local function layoutCatalog()
 local tabsY=inventory and 14 or 64
 local contentY=inventory and 76 or 122
 local contentInset=inventory and 240 or 264
 banner.Visible=not inventory
 for name,tab in pairs(tabs) do
  tab.Position=UDim2.new(tab.Position.X.Scale,tab.Position.X.Offset,0,tabsY)
 end
 credit.Position=UDim2.new(1,-154,0,tabsY)
 list.Position=UDim2.fromOffset(16,contentY)
 list.Size=UDim2.new(.60,-26,1,-contentInset)
 details.Position=UDim2.new(.60,2,0,contentY)
 details.Size=UDim2.new(.40,-18,1,-contentInset)
 local controlsY=inventory and -154 or -132
 go.Position=UDim2.new(1,-206,1,controlsY)
 owned.Position=UDim2.new(1,-410,1,controlsY)
end
local function preview(parent,item,size,order)
 local v=make('ViewportFrame',parent,{Name='Preview',LayoutOrder=order or 0,Size=size,BackgroundColor3=C.cream,BorderSizePixel=0,Ambient=Color3.new(.8,.8,.8),LightColor=Color3.new(1,.95,.85),LightDirection=Vector3.new(-1,-2,-1)})
 make('UICorner',v,{CornerRadius=UDim.new(0,16)})
 local templates=RS:FindFirstChild('ShopPreviews');local template=templates and templates:FindFirstChild(item.id)
 if template then
  local world=Instance.new('WorldModel');world.Parent=v;local model=template:Clone();model.Parent=world
  local cf,bounds=model:GetBoundingBox();local camera=Instance.new('Camera')
  local flat=item.id:sub(1,2)=='GW' or item.id=='AR07' or item.id=='AR09'
  -- A gentler angle preserves the legibility of framed reliefs; objects use an isometric view.
  local direction=(flat and Vector3.new(.18,.12,-1) or Vector3.new(1,.8,-1.25)).Unit
  camera.FieldOfView=flat and 30 or 35;camera.Parent=v;v.CurrentCamera=camera
  local function fitPreview()
   local pixels=v.AbsoluteSize;if pixels.X<=0 or pixels.Y<=0 then return end
   local aspect=pixels.X/pixels.Y;local fov=math.rad(camera.FieldOfView)
   local look=CFrame.lookAt(cf.Position+direction,cf.Position);local halfX,halfY,halfZ=0,0,0
   for _,x in ipairs({-.5,.5}) do for _,y in ipairs({-.5,.5}) do for _,z in ipairs({-.5,.5}) do
    local localPoint=look:VectorToObjectSpace(cf:VectorToWorldSpace(Vector3.new(bounds.X*x,bounds.Y*y,bounds.Z*z)))
    halfX=math.max(halfX,math.abs(localPoint.X));halfY=math.max(halfY,math.abs(localPoint.Y));halfZ=math.max(halfZ,math.abs(localPoint.Z))
   end end end
   local distance=math.max(halfY/math.tan(fov/2),halfX/(math.tan(fov/2)*aspect))*1.1+halfZ
   camera.CFrame=CFrame.lookAt(cf.Position+direction*distance,cf.Position)
  end
  v:GetPropertyChangedSignal('AbsoluteSize'):Connect(fitPreview);task.defer(fitPreview)
 end
 return v
end
local function invoke(payload)
 if busy then return end;busy=true
 local ok,result=pcall(function() return remote:InvokeServer(payload) end);busy=false
 if not ok or type(result)~='table' then status.Text='Connection problem. Please retry.';return end
 if result.status~='ok' then status.Text=result.message or 'Please retry.';return end
 local rotated=state and state.restockAt~=result.restockAt
 state=result
 if rotated and not inventory and not onlyOwned then
  list.CanvasPosition=Vector2.zero
  details.CanvasPosition=Vector2.zero
 end
 render()
 return result
end
local function detailText(name,text,order)
 local t=label(details,name,text,UDim2.new(),UDim2.new(1,-8,0,0),17);t.AutomaticSize=Enum.AutomaticSize.Y;t.LayoutOrder=order;return t
end
local function detailButton(name,text,order,callback)
 local b=button(details,name,text,UDim2.new(),UDim2.new(1,-8,0,44));b.BackgroundColor3=C.green;b.TextColor3=C.white;b.Font=Enum.Font.BuilderSansBold;b.LayoutOrder=order;b.Activated:Connect(function() if not busy then callback() end end);return b
end
selectItem=function(item)
 selected=item.id
 for _,v in ipairs(details:GetChildren()) do if v:IsA('GuiObject') then v:Destroy() end end
 for _,row in ipairs(list:GetChildren()) do if row:IsA('TextButton') then row.BackgroundColor3=row.Name==selected and Color3.fromRGB(215,229,202) or C.paper end end
 preview(details,item,UDim2.new(1,-8,0,220),1)
 local heading=detailText('ItemName',item.name,2);heading.Font=Enum.Font.BuilderSansBold;heading.TextSize=25
 detailText('Category',item.group..' · '..item.category,3)
 local where={};for _,slot in ipairs(item.slots) do table.insert(where,slot.name) end
 detailText('Fits','Fits: '..table.concat(where,', '),4)
 if not item.owned then
  if item.acquisition=='Buy' and item.inStock then
   detailButton('Buy',item.price..' LC  ·  Purchase',5,function() invoke({action='buy',itemId=item.id}) end)
  else detailText('Requirement',item.requirement,5) end
 elseif inventory then
  for i,slot in ipairs(item.slots) do
   local shown=state.equipped[slot.id]==item.id
   if shown and (slot.id=='S06' or slot.id=='S15') then
    detailText('Required'..slot.id,'In use · '..slot.name,5+i)
   elseif shown then
    detailButton('Hide'..slot.id,'Put away · '..slot.name,5+i,function()
     invoke({action='unequip',slotId=slot.id})
    end)
   else
    detailButton('Show'..slot.id,'Use · '..slot.name,5+i,function()
     invoke({action='equip',itemId=item.id,slotId=slot.id})
    end)
   end
  end
 else
  detailText('Ownership','Owned · Manage in Decor',5)
 end
end
render=function()
 if not state then return end
 credit.Text=state.quills..(state.developerTools and ' LC  +' or ' LC')
 credit.AutoButtonColor=state.developerTools==true
 status.Text=(state.roomId and 'Study '..state.roomId or 'Assigning your room…')..' · '..(state.message or state.notice)
 rewardText.Text=state.rewards
 for name,t in pairs(tabs) do t.BackgroundColor3=name==category and C.green or C.paper;t.TextColor3=name==category and C.white or C.ink end
 for _,v in ipairs(list:GetChildren()) do if v:IsA('GuiObject') then v:Destroy() end end
 local choice,first
 for i,item in ipairs(state.items) do
  local visible=(inventory or onlyOwned) and item.owned
  if not inventory and not onlyOwned then visible=item.inStock or item.acquisition=='Earn' end
  if visible and (category=='All Items' or item.group==category) then
   local b=button(list,item.id,'',UDim2.new(),UDim2.new(1,-10,0,88));b.LayoutOrder=i;b.BackgroundColor3=C.paper
   local thumb=preview(b,item,UDim2.fromOffset(70,70));thumb.Position=UDim2.fromOffset(8,9);thumb.BackgroundTransparency=1
   local name=label(b,'ItemName',item.name,UDim2.fromOffset(90,13),UDim2.new(1,-215,0,32),18);name.Font=Enum.Font.BuilderSansBold
   label(b,'Category',item.group,UDim2.fromOffset(90,47),UDim2.new(1,-215,0,26),14)
   local displayed=false
   for _,slot in ipairs(item.slots) do if state.equipped[slot.id]==item.id then displayed=true break end end
   local price=label(b,'Price',inventory and (displayed and 'In use  ›' or 'Stored  ›') or item.owned and 'Owned  ›' or item.acquisition=='Buy' and item.price..' LC  ›' or 'Earned  ›',UDim2.new(1,-120,0,20),UDim2.fromOffset(110,48),17);price.Font=Enum.Font.BuilderSansBold;price.TextXAlignment=Enum.TextXAlignment.Right
   b.Activated:Connect(function() details.CanvasPosition=Vector2.zero;selectItem(item) end)
   first=first or item;if item.id==selected then choice=item end
  end
 end
 choice=choice or first
 if choice then selectItem(choice) else
  selected=nil
  for _,v in ipairs(details:GetChildren()) do if v:IsA('GuiObject') then v:Destroy() end end
  detailText('Empty',inventory and 'No owned items in this category yet.' or 'No items in this filter yet. Try All Items or turn off Owned only.',1)
 end

end
local function open(asInventory)
 inventory=asInventory==true
 category='All Items'
 selected=nil
 list.CanvasPosition=Vector2.zero
 details.CanvasPosition=Vector2.zero
 title.Text=inventory and 'My decor inventory' or "The Scholar's Bookshop"
 subtitle.Text=inventory and 'Choose an owned item to place it or put it away.' or 'Supplies for a focused and cozy study journey.'
 emblem.Visible=not inventory
 title.Position=UDim2.fromOffset(inventory and 28 or 128,20)
 subtitle.Position=UDim2.fromOffset(inventory and 28 or 128,62)
 credit.Visible=not inventory
 owned.Visible=not inventory
 rewardText.Visible=not inventory
 layoutCatalog()
 shade.Visible=true
 render()
 invoke({action='snapshot'})
end
task.spawn(function()
 local retryAt=0
 while gui.Parent do
  if shade.Visible and not inventory then
   local remaining=state and state.restockAt and state.restockAt-workspace:GetServerTimeNow()
   if remaining and remaining>0 then
    local seconds=math.ceil(remaining)
    local timeText=string.format('%d:%02d',math.floor(seconds/60),seconds%60)
    if clock.Text~=timeText then clock.Text=timeText end
    progress.Size=UDim2.new(math.clamp(remaining/state.restockInterval,0,1),0,0,3)
    bannerTitle.Text='New stock in'
   else
    clock.Text='—:—'
    progress.Size=UDim2.new(0,0,0,3)
    bannerTitle.Text=remaining and 'Restocking…' or 'Checking stock…'
    if not busy and os.clock()>=retryAt then
     retryAt=os.clock()+1.5
     invoke({action='snapshot'})
    end
   end
  end
  task.wait(.25)
 end
end)
hud.Activated:Connect(function() open(false) end)
decorHud.Activated:Connect(function() if insideOwnRoom() then open(true) end end)
remotes:WaitForChild('OpenBookshop').OnClientEvent:Connect(function() open(false) end)
go.Activated:Connect(function() local r=invoke({action='go'});if r and r.actionSucceeded then shade.Visible=false end end)
owned.Activated:Connect(function() onlyOwned=not onlyOwned;owned.Text=onlyOwned and 'Owned only: On' or 'Owned only: Off';render() end)
for name,t in pairs(tabs) do t.Activated:Connect(function() category=name;list.CanvasPosition=Vector2.zero;details.CanvasPosition=Vector2.zero;render() end) end
local function balanceChanged()
 local q=player:GetAttribute('Quills');balance.Text=q and tostring(q)..' LC' or 'Study profile loading…'
 if q and state then state.quills=q;credit.Text=q..(state.developerTools and ' LC  +' or ' LC') end
end
player:GetAttributeChangedSignal('Quills'):Connect(balanceChanged);balanceChanged()
-- Respect the assessment interface. Closing its setup screen restores the shop HUD.
local function assessmentChanged()
 local assessment=player.PlayerGui:FindFirstChild('AssessmentUI')
 local visible=not assessment or not assessment.Enabled;hud.Visible=visible and bag.Visible;balance.Visible=false
 if not visible then shade.Visible=false end
end
local function bindAssessment(o) if o.Name=='AssessmentUI' and o:IsA('ScreenGui') then o:GetPropertyChangedSignal('Enabled'):Connect(assessmentChanged);assessmentChanged() end end
player.PlayerGui.ChildAdded:Connect(bindAssessment)
for _,o in ipairs(player.PlayerGui:GetChildren()) do bindAssessment(o) end


-- Keep all launchers aligned
-- the original shop callback above remains unchanged
local hudConnection=game:GetService('RunService').Heartbeat:Connect(function()
 local assessment=player.PlayerGui:FindFirstChild('AssessmentUI')
 local map=player.PlayerGui:FindFirstChild('CampusMap')
 local mapOpen=map and map:FindFirstChild('Backdrop') and map.Backdrop.Visible
 hud.Size=bag.Size hud.Position=bag.Position+UDim2.fromOffset(0,2*(bag.Size.Y.Offset+10))
 hud.Visible=bag.Visible and not shade.Visible and not mapOpen and (not assessment or not assessment.Enabled)
 decorHud.Size=bag.Size
 local step=bag.Size.Y.Offset+10
 if hud.AbsolutePosition.Y+step+hud.AbsoluteSize.Y<gui.AbsoluteSize.Y then
  decorHud.Position=hud.Position+UDim2.fromOffset(0,step)
 else
  decorHud.Position=hud.Position+UDim2.fromOffset(bag.Size.X.Offset+10,0)
 end
 local inside=insideOwnRoom()
 decorHud.Visible=hud.Visible and inside
 if inventory and shade.Visible and not inside then shade.Visible=false end
 balance.Visible=false
end)
gui.Destroying:Connect(function() hudConnection:Disconnect() end)


-- Both entry points are checked again on the server. No client can grant itself currency.
credit.Activated:Connect(function()
 if state and state.developerTools then invoke({action='devCredits',amount=5000}) end
end)
player:GetAttributeChangedSignal('DeveloperCreditNotice'):Connect(function()
 local message=player:GetAttribute('DeveloperCreditNotice');if not message or message=='' then return end
 status.Text=message
 local channels=game:GetService('TextChatService'):FindFirstChild('TextChannels')
 local general=channels and channels:FindFirstChild('RBXGeneral')
 if general then general:DisplaySystemMessage(message) end
end)
