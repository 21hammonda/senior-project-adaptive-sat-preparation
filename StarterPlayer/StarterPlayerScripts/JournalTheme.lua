-- Shared illustrated chrome. Content, focus state, and layout remain native UI
local Theme={Walnut=Color3.fromRGB(79,49,34),Panel='rbxassetid://107223465207698',Backpack='rbxassetid://103295461628632'}
local function make(kind,parent,p)
 local o=Instance.new(kind);for k,v in pairs(p) do o[k]=v end;o.Parent=parent;return o
end
function Theme.button(b)
 if b:FindFirstChild('JournalBevel') then return b end
 make('UIGradient',b,{Name='JournalBevel',Rotation=90,Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.new(1,1,1)),ColorSequenceKeypoint.new(.45,Color3.fromRGB(248,242,222)),ColorSequenceKeypoint.new(1,Color3.fromRGB(194,177,147))})})
 make('UIStroke',b,{Name='JournalOutline',ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(110,79,48),Thickness=1.5,Transparency=.2})
 b.MouseEnter:Connect(function() local s=b:FindFirstChild('JournalOutline');if s then s.Transparency=0;s.Thickness=2 end end)
 b.MouseLeave:Connect(function() local s=b:FindFirstChild('JournalOutline');if s then s.Transparency=.2;s.Thickness=1.5 end end)
 return b
end
function Theme.panel(panel)
 if panel:FindFirstChild('JournalArtwork') then return end
 panel.BackgroundTransparency=1
 for _,v in ipairs(panel:GetChildren()) do if v:IsA('UIStroke') then v.Transparency=1 end end
 -- Border extends beyond the content bounds: text never overlaps the leather
 make('ImageLabel',panel,{Name='JournalArtwork',Image=Theme.Panel,ScaleType=Enum.ScaleType.Slice,SliceCenter=Rect.new(210,210,814,814),SliceScale=.25,Position=UDim2.fromOffset(-32,-32),Size=UDim2.new(1,64,1,64),BackgroundTransparency=1,ZIndex=0,Active=false})
end
function Theme.paper(panel)
 if panel:FindFirstChild('JournalPaper') then return end
 make('UIGradient',panel,{Name='JournalPaper',Rotation=15,Color=ColorSequence.new(Color3.fromRGB(255,253,244),Color3.fromRGB(241,222,186))})
 make('UIStroke',panel,{Name='JournalPaperEdge',ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(176,140,96),Transparency=.4,Thickness=1})
end
function Theme.walnutPanel(panel)
 panel.BackgroundTransparency=1
 local frame=make('Frame',panel,{
  Name='WalnutFrame',BackgroundColor3=Theme.Walnut,BorderSizePixel=0,ZIndex=0,
  Position=UDim2.fromOffset(-14,-14),Size=UDim2.new(1,28,1,28),
 })
 make('UICorner',frame,{CornerRadius=UDim.new(0,16)})
 make('UIGradient',frame,{
  Rotation=90,Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(210,203,197)),
 })
 make('UIStroke',frame,{Color=Color3.fromRGB(44,25,18),Thickness=2,Transparency=.15})
 local paper=make('Frame',frame,{
  Name='Parchment',BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=0,
  Position=UDim2.fromOffset(14,14),Size=UDim2.new(1,-28,1,-28),
 })
 make('UICorner',paper,{CornerRadius=UDim.new(0,10)})
 Theme.paper(paper)
end
-- Display exact regions of the original transparent artwork, without regenerating it.
local regions={Backpack={28,0,724},Notebook={752,0,724},Globe={1500,26,672}}
function Theme.icon(parent,kind,name,position,size)
 local r=regions[kind]
 local clip=make('Frame',parent,{Name=name,Position=position,Size=size,BackgroundTransparency=1,ClipsDescendants=true})
 make('ImageLabel',clip,{Name='OriginalArtwork',Image='rbxassetid://116641049816384',BackgroundTransparency=1,Position=UDim2.fromScale(-r[1]/r[3],-r[2]/r[3]),Size=UDim2.fromScale(2172/r[3],724/r[3]),ScaleType=Enum.ScaleType.Stretch})
 return clip
end
function Theme.wood(button)
 button.BackgroundTransparency=0
 button.BackgroundColor3=Theme.Walnut
 button.TextColor3=Color3.fromRGB(255,248,227)
 local gradient=button:FindFirstChild('JournalBevel')
 if gradient then gradient.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,236,207)),ColorSequenceKeypoint.new(.35,Color3.fromRGB(219,195,169)),ColorSequenceKeypoint.new(1,Color3.fromRGB(147,125,108))});gradient.Rotation=90 end
 local outline=button:FindFirstChild('JournalOutline')
 if outline then outline.Color=Color3.fromRGB(44,25,18);outline.Thickness=2;outline.Transparency=0 end
 for _,v in ipairs(button:GetDescendants()) do
  if v:IsA('TextLabel') or v:IsA('TextButton') then v.TextColor3=Color3.fromRGB(255,248,227) end
 end
 -- A fine inset edge gives the walnut plaque a raised rim.
 local inset=make('Frame',button,{Name='WalnutRim',BackgroundTransparency=1,Position=UDim2.fromOffset(4,4),Size=UDim2.new(1,-8,1,-8),ZIndex=0})
 make('UICorner',inset,{CornerRadius=UDim.new(0,7)})
 make('UIStroke',inset,{Color=Color3.fromRGB(172,125,78),Thickness=1,Transparency=.35})
end
function Theme.cover(panel)
 panel.BackgroundTransparency=1
 for _,child in ipairs(panel:GetChildren()) do if child:IsA('GuiObject') then child.Visible=false end end
 local icon=Theme.icon(panel,'Notebook','IllustratedCover',UDim2.fromOffset(-2,0),UDim2.fromOffset(142,142))
 if panel.Parent.Name=='MNotebook' then icon.OriginalArtwork.ImageColor3=Color3.fromRGB(153,211,220) end
 Theme.wood(panel.Parent)
end
function Theme.bag(button)
 require(script.Parent.HudButtonStyle).apply(button,'Bag')
end
function Theme.globe(panel)
 Theme.wood(panel.Parent)
 panel.BackgroundTransparency=1
 for _,child in ipairs(panel:GetChildren()) do if child:IsA('GuiObject') then child.Visible=false end end
 Theme.icon(panel,'Globe','IllustratedGlobe',UDim2.new(),UDim2.fromScale(1,1))
end
return Theme

