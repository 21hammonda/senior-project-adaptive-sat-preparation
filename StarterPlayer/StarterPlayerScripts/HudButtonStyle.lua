local Style={}
local Theme=require(script.Parent.JournalTheme)
local function make(c,p,t) local o=Instance.new(c) for k,v in pairs(t) do o[k]=v end o.Parent=p return o end
function Style.apply(button,kind)
 for _,v in ipairs(button:GetChildren()) do
  if v:IsA('GuiObject') or v:IsA('UIStroke') or v:IsA('UIGradient') or v:IsA('UICorner') then v:Destroy() end
 end
 if button:IsA('TextButton') then button.Text='' end
 if button:IsA('ImageButton') then button.Image='' end
 button.BackgroundTransparency=0 button.BackgroundColor3=Theme.Walnut button.BorderSizePixel=0
 make('UICorner',button,{CornerRadius=UDim.new(0,10)})
 local clip=make('Frame',button,{Name='Artwork',Position=UDim2.new(.08,0,.03,0),Size=UDim2.fromScale(.84,.72),BackgroundTransparency=1,ClipsDescendants=true})
 if kind=='Bag' then
  Theme.icon(clip,'Backpack','BackpackArtwork',UDim2.new(),UDim2.fromScale(1,1))
 else
  make('ImageLabel',clip,{Name='Icon',Image='rbxassetid://134604631088339',BackgroundTransparency=1,Position=UDim2.fromScale(kind=='Shop' and -1 or 0,0),Size=UDim2.fromScale(2,1),ScaleType=Enum.ScaleType.Stretch})
 end
 make('TextLabel',button,{Name='Label',Text=kind,Position=UDim2.fromScale(0,.74),Size=UDim2.fromScale(1,.23),BackgroundTransparency=1,TextColor3=Color3.fromRGB(255,248,227),Font=Enum.Font.BuilderSansExtraBold,TextSize=18,TextXAlignment=Enum.TextXAlignment.Center})
end
return Style
