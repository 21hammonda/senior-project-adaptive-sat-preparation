-- Campus guide: authored from measured campus positions, live player/room markers
local Players=game:GetService('Players')
local Run=game:GetService('RunService')
local player=Players.LocalPlayer
local pg=player:WaitForChild('PlayerGui')
local remotes=game:GetService('ReplicatedStorage'):WaitForChild('Remotes')
local notebook=pg:WaitForChild('SATNotebook')
local bag=notebook:WaitForChild('Backpack')
local C={paper=Color3.fromRGB(246,234,208),ink=Color3.fromRGB(41,53,43),sage=Color3.fromRGB(126,164,136),teal=Color3.fromRGB(94,157,168),gold=Color3.fromRGB(226,185,112),brown=Color3.fromRGB(104,68,43),coral=Color3.fromRGB(225,122,104)}
local function make(c,p,t) local o=Instance.new(c) for k,v in pairs(t) do o[k]=v end o.Parent=p return o end
local function round(o) make('UICorner',o,{CornerRadius=UDim.new(0,16)}) make('UIStroke',o,{Color=C.brown,Thickness=1,Transparency=.55}) return o end
local function label(p,t,pos,size,font) return make('TextLabel',p,{Text=t,Position=pos,Size=size,BackgroundTransparency=1,Font=Enum.Font.BuilderSans,TextSize=font or 17,TextColor3=C.ink,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left}) end
local function button(p,n,t,x,y,w,h) local b=round(make('TextButton',p,{Name=n,Text=t,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Font=Enum.Font.BuilderSansMedium,TextSize=17,TextColor3=C.ink,BackgroundColor3=C.paper,BorderSizePixel=0})) return b end
local gui=make('ScreenGui',pg,{Name='CampusMap',ResetOnSpawn=false,DisplayOrder=50,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local launch=make('ImageButton',gui,{Name='MapButton',Image='rbxassetid://100715498891454',Size=bag.Size,Position=bag.Position+UDim2.fromOffset(0,88),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})
require(script.Parent.HudButtonStyle).apply(launch,'Map')
local shade=make('Frame',gui,{Name='Backdrop',Size=UDim2.fromScale(1,1),BackgroundColor3=C.ink,BackgroundTransparency=.35,Visible=false,Active=true})
local panel=round(make('Frame',shade,{Name='CampusMapPanel',AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(1200,760),BackgroundColor3=C.paper,BorderSizePixel=0}))
local scale=make('UIScale',panel,{Scale=1})
label(panel,'Campus Map',UDim2.fromOffset(28,18),UDim2.fromOffset(700,42),30).Font=Enum.Font.BuilderSansBold
label(panel,'Two floors · Entrance at the front · West on the left',UDim2.fromOffset(30,64),UDim2.fromOffset(800,28),16)
local close=button(panel,'Close','Close',1080,26,92,42)
local ground=button(panel,'GroundFloor','1 · Ground floor',28,108,225,44)
local upstairs=button(panel,'UpperFloor','2 · Upstairs',265,108,225,44)
local mine=button(panel,'MyStudy','Find my study',502,108,210,44)
local floorLabel=label(panel,'',UDim2.fromOffset(28,698),UDim2.fromOffset(795,42),16)
local view=round(make('ViewportFrame',panel,{Name='CampusMiniature',Position=UDim2.fromOffset(20,164),Size=UDim2.fromOffset(810,525),BackgroundColor3=Color3.fromRGB(220,226,200),BorderSizePixel=0,Ambient=Color3.fromRGB(145,150,140),LightColor=Color3.fromRGB(255,238,209),LightDirection=Vector3.new(-1,-2,-1)}))
local world=make('WorldModel',view,{})
local camera=make('Camera',view,{FieldOfView=40}) view.CurrentCamera=camera
camera.CFrame=CFrame.lookAt(Vector3.new(35,290,170),Vector3.new(0,0,-115))
local markerLayer=make('Frame',panel,{Name='MapLabels',Position=view.Position,Size=view.Size,BackgroundTransparency=1,ClipsDescendants=true})
local list=make('ScrollingFrame',panel,{Name='Locations',Position=UDim2.fromOffset(852,166),Size=UDim2.fromOffset(320,460),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
make('UIListLayout',list,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
local detail=label(panel,'Select a location to see its floor and position.',UDim2.fromOffset(852,640),UDim2.fromOffset(320,61),16)
local travel=button(panel,'TakeMeThere','Take me there',852,705,320,37)
travel.BackgroundColor3=C.sage
travel.Visible=false
local traveling=false
local level=1 local locations={} local rooms={} local selected
local function part(n,pos,size,color,shape)
 return make('Part',world,{Name=n,Position=pos,Size=size,Color=color,Material=Enum.Material.SmoothPlastic,Anchored=true,CanCollide=false,Shape=shape or Enum.PartType.Block,TopSurface=Enum.SurfaceType.Smooth,BottomSurface=Enum.SurfaceType.Smooth})
end
local function point(x,z,y) return Vector3.new(x,y or 0,z) end
local function room(n,x,z,w,d,color)
 part(n,point(x,z,0),Vector3.new(w,3,d),color)
 part(n..'Back',point(x,z-d/2,5),Vector3.new(w,10,2),C.paper)
 part(n..'Left',point(x-w/2,z,5),Vector3.new(2,10,d),C.paper)
 part(n..'Right',point(x+w/2,z,5),Vector3.new(2,10,d),C.paper)
 for _,sx in ipairs({-1,1}) do for _,sz in ipairs({-1,1}) do
  part('Pillar',point(x+sx*w/2,z+sz*d/2,9),Vector3.new(4,18,4),Color3.fromRGB(210,185,144))
  part('PillarCap',point(x+sx*w/2,z+sz*d/2,19),Vector3.new(6,3,6),C.gold)
 end end
 if w>40 then
  for tx=x-w/2+10,x+w/2-8,12 do
   part('ArchedWindow',point(tx,z-d/2-.3,10),Vector3.new(5,9,1),C.teal)
   part('WindowArch',point(tx,z-d/2-.3,14),Vector3.new(5,5,1),C.teal,Enum.PartType.Ball)
  end
 end
end
local function tree(x,z)
 part('Trunk',point(x,z,4),Vector3.new(2,8,2),C.brown)
 part('Tree',point(x,z,10),Vector3.new(10,14,10),C.sage,Enum.PartType.Ball) part('TreeCrown',point(x+2,z,15),Vector3.new(8,10,8),Color3.fromRGB(145,179,113),Enum.PartType.Ball)
end
local function project(p)
 local q=camera.CFrame:PointToObjectSpace(p) local h=math.tan(math.rad(camera.FieldOfView/2))*(-q.Z)
 return Vector2.new(.5+q.X/(2*h*(810/525)),.5-q.Y/(2*h))
end
local function pin(n,t,p,color)
 local xy=project(p) local b=button(markerLayer,n,t,xy.X*810-65,xy.Y*525-16,130,32) b.TextSize=13 b.BackgroundColor3=color or C.paper return b
end
local function add(id,name,x,z,floor,description)
 table.insert(locations,{id=id,name=name,pos=point(x,z,10),floor=floor,description=description})
end
add('RW','Reading & Writing · West',-84,-64,1,'Ground floor · West wing. From the foyer globe, turn left.')
add('M','Math · East',84,-64,1,'Ground floor · East wing. From the foyer globe, turn right.')
add('Foyer','Main foyer · Globe',0,-35,1,'Ground floor · Central Archive entrance hall. The main stairs are behind the globe.')
add('Court','Courtyard',0,-160,1,'Ground floor · Through the rear of the Central Archive. The testing center is beyond the courtyard.')
add('Test','Testing Center',0,-232,1,'Ground floor · Assessment Chamber at the far end of the courtyard.')
add('Gallery','Archive galleries · Stairs',0,-65,2,'Upstairs · The main stairs connect the foyer to these galleries and both study-room wings.')
add('Shop',"Scholar’s Bookshop",0,1,2,'Upstairs · At the front of the building, above the entrance area.')
-- Authored room snapshot avoids dependence on Workspace streaming.
local roomData=game:GetService('HttpService'):JSONDecode([=[[{"wing":"Quantitative","z":-104,"id":"Room_09","d":32,"w":18,"x":57},{"wing":"Quantitative","z":-104,"id":"Room_11","d":32,"w":18,"x":93},{"wing":"Quantitative","z":-104,"id":"Room_12","d":32,"w":18,"x":111},{"wing":"Quantitative","z":-28,"id":"Room_15","d":24,"w":18,"x":111},{"wing":"Quantitative","z":-24,"id":"Room_13","d":32,"w":18,"x":75},{"wing":"Quantitative","z":-24,"id":"Room_14","d":32,"w":18,"x":93},{"wing":"Quantitative","z":-104,"id":"Room_10","d":32,"w":18,"x":75},{"wing":"ReadingWriting","z":-24,"id":"Room_05","d":32,"w":18,"x":-57},{"wing":"ReadingWriting","z":-28,"id":"Room_08","d":24,"w":18,"x":-111},{"wing":"ReadingWriting","z":-104,"id":"Room_02","d":32,"w":18,"x":-75},{"wing":"ReadingWriting","z":-104,"id":"Room_01","d":32,"w":18,"x":-57},{"wing":"ReadingWriting","z":-100,"id":"Room_04","d":24,"w":18,"x":-111},{"wing":"ReadingWriting","z":-24,"id":"Room_06","d":32,"w":18,"x":-75},{"wing":"ReadingWriting","z":-104,"id":"Room_03","d":32,"w":18,"x":-93},{"wing":"ReadingWriting","z":-24,"id":"Room_07","d":32,"w":18,"x":-93}]]=])
for _,r in ipairs(roomData) do
 table.insert(rooms,{id=r.id,pos=Vector3.new(r.x,36.5,r.z),size=Vector3.new(r.w,1,r.d)})
 add(r.id,r.id:gsub('_',' '),r.x,r.z,2,(r.wing=='ReadingWriting' and 'West · Reading & Writing' or 'East · Math')..' study-room wing · Upstairs.')
end
table.sort(rooms,function(a,b) return a.id<b.id end)
table.sort(locations,function(a,b) if a.floor~=b.floor then return a.floor<b.floor end return a.id<b.id end)
local function isMine(id) return player:GetAttribute('PersonalRoomId')==id end
local render
local function choose(l)
 if level~=l.floor then level=l.floor render() end
 selected=l.id
 travel.Visible=not l.id:match('^Room_') or isMine(l.id)
 detail.Text=(isMine(l.id) and 'Your study · ' or '')..l.name..'\n'..l.description
 for _,b in ipairs(markerLayer:GetChildren()) do if b:IsA('GuiButton') then b.BackgroundColor3=b.Name==selected and C.gold or b:GetAttribute('Mine') and C.coral or C.paper end end
end
render=function()
 selected=nil
 travel.Visible=false
 detail.Text='Select a location to see its floor and position.'
 world:ClearAllChildren() markerLayer:ClearAllChildren() for _,c in ipairs(list:GetChildren()) do if c:IsA('GuiObject') then c:Destroy() end end
 ground.BackgroundColor3=level==1 and C.sage or C.paper upstairs.BackgroundColor3=level==2 and C.sage or C.paper
 camera.CFrame=level==1 and CFrame.lookAt(Vector3.new(35,290,170),Vector3.new(0,0,-115)) or CFrame.lookAt(Vector3.new(15,205,135),Vector3.new(0,0,-60))
 part('CampusBase',point(0,level==1 and -117 or -58,-5),Vector3.new(270,6,level==1 and 300 or 150),Color3.fromRGB(177,195,148))
 for _,x in ipairs({-128,128}) do for _,z in ipairs(level==1 and {-15,-60,-105,-150,-195,-240} or {-15,-60,-105}) do tree(x,z) end end
 if level==1 then
  room('WestWing',-84,-64,74,67,C.sage) room('EastWing',84,-64,74,67,C.gold)
  room('Foyer',0,-57,96,114,C.paper) room('TestingCenter',0,-232,66,51,C.gold)
  part('Courtyard',point(0,-160,0),Vector3.new(72,2,73),C.sage)
  for _,x in ipairs({-43,43}) do for z=-205,-115,15 do part('CloisterColumn',point(x,z,8),Vector3.new(3,16,3),C.paper) end part('CloisterTop',point(x,-160,17),Vector3.new(5,3,96),C.gold) end
  part('CourtyardWalk',point(0,-160,2),Vector3.new(10,1,100),C.paper)
  part('CrossWalk',point(0,-160,2),Vector3.new(86,1,10),C.paper)
  part('Fountain',point(0,-160,4),Vector3.new(20,4,20),C.teal,Enum.PartType.Ball)
  part('Globe',point(0,-35,13),Vector3.new(15,15,15),C.teal,Enum.PartType.Ball)
  part('GlobeStand',point(0,-35,4),Vector3.new(10,8,10),C.brown)
  for i=1,8 do part('MainStairs',point(0,-70-i*3,1+i),Vector3.new(22,2,3),C.gold) end
  for _,x in ipairs({-30,30}) do for _,z in ipairs({-135,-185}) do tree(x,z) end end
 else
  part('WestCorridor',point(-84,-64,0),Vector3.new(74,3,38),C.sage)
  part('EastCorridor',point(84,-64,0),Vector3.new(74,3,38),C.gold)
  for _,r in ipairs(rooms) do room(r.id,r.pos.X,r.pos.Z,r.size.X,r.size.Z,isMine(r.id) and C.coral or r.pos.X<0 and C.sage or C.gold) part('Desk',point(r.pos.X,r.pos.Z-5,5),Vector3.new(8,2,5),C.brown) part('DeskBook',point(r.pos.X,r.pos.Z-5,6.5),Vector3.new(3,1,3),C.paper) end
  for _,x in ipairs({-40,40}) do part('Gallery',point(x,-57,0),Vector3.new(16,3,114),C.paper) end
  for _,z in ipairs({-105,-8}) do part('GalleryBridge',point(0,z,0),Vector3.new(96,3,14),C.paper) end
  room('Shop',0,1,31,29,C.gold)
  pin('CourtyardBelow','↑ Courtyard below',point(0,-125,0),C.sage)
  pin('WestLabel','West · Study rooms',point(-84,-65,8),C.sage)
  pin('EastLabel','East · Study rooms',point(84,-65,8),C.gold)
 end
 floorLabel.Text=level==1 and 'GROUND FLOOR · Front entrance below · Courtyard and testing center behind the foyer' or 'UPSTAIRS · Roofs removed to show study rooms · Coral marks your assigned study'
 for i,l in ipairs(locations) do if l.floor==level then
  local mineRoom=isMine(l.id)
  local title=mineRoom and '★ Your study · '..l.name or l.name
  local b=button(list,l.id,title..'  ›',0,0,305,48) b.BackgroundColor3=Color3.fromRGB(235,222,191) b.Size=UDim2.new(1,-10,0,48) b.LayoutOrder=i b.Activated:Connect(function() choose(l) end)
  local short=l.id:find('Room_') and l.id:gsub('Room_','') or l.id=='RW' and 'West · R&W' or l.id=='M' and 'East · Math' or l.id=='Foyer' and 'Foyer · Globe' or l.id=='Shop' and 'Shop' or l.name
  local p=pin(l.id,mineRoom and '★ My study' or short,l.pos,mineRoom and C.coral or C.paper)
  if l.id:find('Room_') then p.Size=UDim2.fromOffset(mineRoom and 72 or 32,26) local xy=project(l.pos) p.Position=UDim2.fromOffset(xy.X*810-(mineRoom and 36 or 16),xy.Y*525-13) end
  p:SetAttribute('Mine',mineRoom) p.Activated:Connect(function() choose(l) end)
 end end
end
travel.Activated:Connect(function()
 if traveling or not selected then return end
 local destination=selected
 traveling=true
 travel.Text='Traveling…'
 local ok,result=pcall(function()
  local ownStudy=isMine(destination)
  local remote=remotes:FindFirstChild(ownStudy and 'Bookshop' or 'CampusTravel')
  if not remote then return end
  if ownStudy then return remote:InvokeServer({action='go'}) end
  return remote:InvokeServer(destination)
 end)
 traveling=false
 travel.Text='Take me there'
 if ok and result and result.status=='ok' and result.actionSucceeded~=false then
  shade.Visible=false
 elseif selected==destination then
  detail.Text=ok and result and result.message or 'Travel is unavailable. Please try again.'
 end
end)
local playerDot=make('TextLabel',markerLayer,{Name='PlayerPosition',Text='●',TextSize=24,Font=Enum.Font.BuilderSansBold,TextColor3=C.coral,BackgroundTransparency=1,Size=UDim2.fromOffset(24,24),ZIndex=5,Visible=false})
local you=label(panel,'',UDim2.fromOffset(735,110),UDim2.fromOffset(430,40),15)
local function layout() scale.Scale=math.min(1,(shade.AbsoluteSize.X-24)/1200,(shade.AbsoluteSize.Y-24)/760) end
local function openMap()
 local assessment=pg:FindFirstChild('AssessmentUI')
 if not notebook.Enabled or (assessment and assessment.Enabled) then return end
 shade.Visible=true render() layout()
end
launch.Activated:Connect(openMap)
make('BindableEvent',gui,{Name='OpenCampusMap'}).Event:Connect(openMap)
close.Activated:Connect(function() shade.Visible=false end)
ground.Activated:Connect(function() level=1 render() end)
upstairs.Activated:Connect(function() level=2 render() end)
mine.Activated:Connect(function() local id=player:GetAttribute('PersonalRoomId') for _,l in ipairs(locations) do if l.id==id then choose(l) return end end detail.Text='Your study assignment is still loading. Please try again shortly.' end)
player:GetAttributeChangedSignal('PersonalRoomId'):Connect(function() if shade.Visible then render() end end)
shade:GetPropertyChangedSignal('AbsoluteSize'):Connect(layout)
local connection=Run.Heartbeat:Connect(function()
 local assessment=pg:FindFirstChild('AssessmentUI')
 local assessmentOpen=assessment and assessment.Enabled
 gui.Enabled=not assessmentOpen
 if assessmentOpen then shade.Visible=false end
 launch.Visible=not assessmentOpen and notebook.Enabled and bag.Visible and not shade.Visible launch.Position=bag.Position+UDim2.fromOffset(0,bag.Size.Y.Offset+10) launch.Size=bag.Size
 if not shade.Visible then return end
 local char=player.Character local root=char and char:FindFirstChild('HumanoidRootPart')
 if root then local liveFloor=root.Position.Y>=24 and 2 or 1 you.Text='You are on '..(liveFloor==2 and 'floor 2 · Upstairs' or 'floor 1 · Ground floor')
 if not playerDot.Parent then playerDot=make('TextLabel',markerLayer,{Name='PlayerPosition',Text='●',TextSize=24,Font=Enum.Font.BuilderSansBold,TextColor3=C.coral,BackgroundTransparency=1,Size=UDim2.fromOffset(24,24),ZIndex=5}) end
 local xy=project(Vector3.new(root.Position.X,12,root.Position.Z)) playerDot.Position=UDim2.fromOffset(xy.X*810-12,xy.Y*525-12) playerDot.Visible=liveFloor==level and xy.X>=0 and xy.X<=1 and xy.Y>=0 and xy.Y<=1 end
end)
gui.Destroying:Connect(function() connection:Disconnect() end)
layout()

