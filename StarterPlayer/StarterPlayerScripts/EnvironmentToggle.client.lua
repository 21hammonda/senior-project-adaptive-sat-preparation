-- Animated day/night switch backed by EnvironmentController
local Players = game:GetService('Players')
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local Lighting = game:GetService('Lighting')
local TweenService = game:GetService('TweenService')

local playerGui = Players.LocalPlayer:WaitForChild('PlayerGui')
if playerGui:FindFirstChild('DayNightSwitch') then return end
local modules = ReplicatedStorage:WaitForChild('EnvironmentModules', 10)
assert(modules, 'Rojo did not sync EnvironmentModules')
local controllerModule = modules:WaitForChild('EnvironmentController', 10)
assert(controllerModule, 'Rojo did not sync EnvironmentController')
local controller = require(controllerModule)
controller.Start()

local TweenService=game:GetService('TweenService')
local function make(c,p,t) local o=Instance.new(c) for k,v in pairs(t) do o[k]=v end o.Parent=p return o end
local function rounded(o,r) make('UICorner',o,{CornerRadius=UDim.new(0,r)}) end
local gui=make('ScreenGui',playerGui,{Name='DayNightSwitch',ResetOnSpawn=false,DisplayOrder=24,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local switch=make('TextButton',gui,{Name='ToggleDayNight',AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-22,0,18),Size=UDim2.fromOffset(188,68),BackgroundColor3=Color3.fromRGB(79,49,34),BorderSizePixel=0,Text='',AutoButtonColor=false})
rounded(switch,20)
local track=make('Frame',switch,{Name='SkyTrack',Position=UDim2.fromOffset(6,6),Size=UDim2.new(1,-12,1,-12),BackgroundColor3=Color3.fromRGB(76,172,204),BorderSizePixel=0,ClipsDescendants=true}) rounded(track,24)
make('UIGradient',track,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(169,191,200)),Rotation=90})
local function icon(parent,name,index,x,y,size)
 local clip=make('Frame',parent,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(size,size),BackgroundTransparency=1,ClipsDescendants=true})
 local image=make('ImageLabel',clip,{Name='Artwork',Image='rbxassetid://122818299900316',Position=UDim2.fromScale(-index,-1/6),Size=UDim2.fromScale(4,4/3),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Stretch})
 return clip,image
end
local _,cloud=icon(track,'Cloud',2,99,3,52)
local _,cloudSmall=icon(track,'SmallCloud',2,140,23,30)
local _,star1=icon(track,'Star1',3,18,10,21)
local _,star2=icon(track,'Star2',3,56,25,17)
local _,star3=icon(track,'Star3',3,82,7,12)
local orb=make('Frame',track,{Name='SunMoon',Position=UDim2.fromOffset(2,0),Size=UDim2.fromOffset(56,56),BackgroundTransparency=1,ZIndex=2})
local _,sun=icon(orb,'Sun',0,0,0,56)
local _,moon=icon(orb,'Moon',1,0,0,56)
local mode='Day' local tweens={}
local function showMode(nextMode,instant)
 if nextMode~='Day' and nextMode~='Night' then return end
 for _,t in ipairs(tweens) do t:Cancel() end tweens={}
 mode=nextMode local night=mode=='Night' switch:SetAttribute('Mode',mode)
 local function set(o,props)
  if instant then for k,v in pairs(props) do o[k]=v end else local t=TweenService:Create(o,TweenInfo.new(.34,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props) table.insert(tweens,t) t:Play() end
 end
 set(orb,{Position=UDim2.fromOffset(night and 118 or 2,0)})
 set(track,{BackgroundColor3=night and Color3.fromRGB(24,48,78) or Color3.fromRGB(76,172,204)})
 set(sun,{ImageTransparency=night and 1 or 0}) set(moon,{ImageTransparency=night and 0 or 1})
 for _,v in ipairs({cloud,cloudSmall}) do set(v,{ImageTransparency=night and 1 or 0}) end
 for _,v in ipairs({star1,star2,star3}) do set(v,{ImageTransparency=night and 0 or 1}) end
end
showMode(controller.GetMode() or 'Day',true)
local connection=Lighting:GetAttributeChangedSignal('LocalEnvironmentMode'):Connect(function() showMode(Lighting:GetAttribute('LocalEnvironmentMode')) end)
switch.Activated:Connect(function() controller.SetMode(mode=='Day' and 'Night' or 'Day') end)
gui.Destroying:Connect(function() connection:Disconnect() for _,t in ipairs(tweens) do t:Cancel() end end)

-- Personal ambient music follows the environment HUD across respawns.
local music=make('Sound',game:GetService('SoundService'),{
 Name='AlpineMist',SoundId='rbxassetid://107721449091471',Volume=.18,Looped=true
})
local toggleMusic=make('TextButton',gui,{
 Name='ToggleMusic',AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-220,0,52),
 Size=UDim2.fromOffset(46,46),BackgroundColor3=Color3.fromRGB(79,49,34),
 TextColor3=Color3.fromRGB(255,241,202),Text='♫',TextSize=26,Font=Enum.Font.BuilderSansBold,BorderSizePixel=0
})
rounded(toggleMusic,23)
local slash=make('Frame',toggleMusic,{Name='Muted',AnchorPoint=Vector2.new(.5,.5),
 Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(31,3),Rotation=-45,
 BackgroundColor3=toggleMusic.TextColor3,BorderSizePixel=0,Visible=false})
local enabled=true
toggleMusic:SetAttribute('MusicEnabled',enabled)
music:Play()
toggleMusic.Activated:Connect(function()
 enabled=not enabled
 toggleMusic:SetAttribute('MusicEnabled',enabled)
 slash.Visible=not enabled
 if enabled then music:Resume() else music:Pause() end
end)
gui.Destroying:Connect(function() music:Destroy() end)
