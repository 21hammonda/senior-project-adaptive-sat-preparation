-- Original low-poly study collection and each asset uses a floor/surface origin
local F={VERSION=3}
local C={wood=Color3.fromRGB(104,72,51),edge=Color3.fromRGB(65,49,40),paper=Color3.fromRGB(248,236,206),sage=Color3.fromRGB(119,153,128),brass=Color3.fromRGB(194,155,79),green=Color3.fromRGB(63,112,79),clay=Color3.fromRGB(176,110,83),ink=Color3.fromRGB(32,55,48)}
local function piece(m,n,size,pos,color,shape,rotation,material)
 local p=Instance.new('Part');p.Name=n;p.Size=size;p.CFrame=CFrame.new(pos)*(rotation or CFrame.identity);p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 if shape then p.Shape=shape end
 p.Parent=m;return p
end
local function box(m,n,x,y,z,sx,sy,sz,c) return piece(m,n,Vector3.new(sx,sy,sz),Vector3.new(x,y,z),c) end
local function cylinder(m,n,x,y,z,r,h,c)
 return piece(m,n,Vector3.new(h,r*2,r*2),Vector3.new(x,y,z),c,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.pi/2))
end
local function sphere(m,n,x,y,z,sx,sy,sz,c) return piece(m,n,Vector3.new(sx,sy,sz),Vector3.new(x,y,z),c,Enum.PartType.Ball) end
local function words(p,value,size,color)
 local gui=Instance.new('SurfaceGui');gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(700,700);gui.LightInfluence=.5;gui.Parent=p
 local t=Instance.new('TextLabel');t.Size=UDim2.fromScale(.88,.8);t.Position=UDim2.fromScale(.06,.1);t.BackgroundTransparency=1;t.Text=value;t.TextColor3=color or C.ink;t.Font=Enum.Font.Garamond;t.TextSize=size or 90;t.TextWrapped=true;t.Parent=gui
 local reverse=gui:Clone();reverse.Name='OriginalPrintReverse';reverse.Face=Enum.NormalId.Back;reverse.Parent=p
end
local function landscapeSurface(p,city)
 local gui=Instance.new('SurfaceGui');gui.Name='OriginalLandscape';gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(700,650);gui.LightInfluence=.2;gui.Parent=p
 local canvas=Instance.new('Frame');canvas.Size=UDim2.fromScale(1,1);canvas.ClipsDescendants=true;canvas.BackgroundColor3=city and Color3.fromRGB(87,99,141) or Color3.fromRGB(165,201,205);canvas.BorderSizePixel=0;canvas.Parent=gui
 local function shape(x,y,w,h,c,round)
  local f=Instance.new('Frame');f.Position=UDim2.fromScale(x,y);f.Size=UDim2.fromScale(w,h);f.BackgroundColor3=c;f.BorderSizePixel=0;f.Parent=canvas
  if round then local corner=Instance.new('UICorner');corner.CornerRadius=UDim.new(1,0);corner.Parent=f end
  return f
 end
 shape(.7,.12,.16,.16,city and Color3.fromRGB(245,190,137) or C.paper,true)
 if city then
  for i=0,6 do local h=.3+(i%3)*.12;shape(i*.15,.95-h,.13,h,i%2==0 and C.ink or Color3.fromRGB(66,80,110))
   for k=1,3 do shape(i*.15+.035,.95-h+k*.07,.025,.025,C.brass) end
  end
 else
  for i=0,3 do local f=shape(-.15+i*.32,.48,.5,.5,i%2==0 and Color3.fromRGB(95,132,136) or Color3.fromRGB(127,156,144));f.Rotation=45 end
  shape(-.15,.72,.8,.5,C.sage,true);shape(.45,.8,.75,.4,C.green,true)
 end
 local reverse=gui:Clone();reverse.Name='OriginalLandscapeReverse';reverse.Face=Enum.NormalId.Back;reverse.Parent=p
end
-- All ornament is real geometry
-- visible in ViewportFrames and in furnished rooms
local function stroke(m,n,a,b,width,color)
 local delta=b-a;if delta.Magnitude<.0001 then return end
 return piece(m,n,Vector3.new(width,width,delta.Magnitude),(a+b)/2,color,nil,CFrame.lookAt(Vector3.zero,delta))
end
local function triangle(m,n,a,b,c,color,depth)
 local ab,ac,bc=b-a,c-a,c-b
 if ab:Cross(ac).Magnitude<.00001 then return end
 if ab:Dot(ab)>ac:Dot(ac) and ab:Dot(ab)>bc:Dot(bc) then c,a=a,c
 elseif ac:Dot(ac)>bc:Dot(bc) then a,b=b,a end
 ab,ac,bc=b-a,c-a,c-b
 local right=ac:Cross(ab).Unit;local back=bc.Unit;local up=back:Cross(right).Unit
 local height=math.abs(ab:Dot(up))
 for _,v in ipairs({{(a+b)/2,right,up,back,math.abs(ab:Dot(back))},{(a+c)/2,-right,up,-back,math.abs(ac:Dot(back))}}) do
  if v[5]>.0001 then
   local p=Instance.new('WedgePart');p.Name=n;p.Size=Vector3.new(depth or .04,height,v[5]);p.CFrame=CFrame.fromMatrix(v[1],v[2],v[3],v[4]);p.Color=color;p.Material=Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false;p.Parent=m
  end
 end
end
local function facet(m,n,center,radii,color,sides,bands)
 sides=sides or 8;bands=bands or 4
 local function v(i,j)
  local lat=-math.pi/2+math.pi*j/bands;local lon=2*math.pi*i/sides
  return center+Vector3.new(math.cos(lat)*math.cos(lon)*radii.X,math.sin(lat)*radii.Y,math.cos(lat)*math.sin(lon)*radii.Z)
 end
 for j=0,bands-1 do for i=0,sides-1 do
  local shade=color:Lerp(Color3.fromRGB(36,70,68),((i+j)%3)*.075)
  triangle(m,n,v(i,j),v(i+1,j),v(i+1,j+1),shade,.025)
  triangle(m,n,v(i,j),v(i+1,j+1),v(i,j+1),shade,.025)
 end end
end
local function star(m,x,y,z,r,color)
 for i=0,3 do
  local a=i*math.pi/2;local b=a+math.pi/4;local c=a+math.pi/2
  triangle(m,'CompassStar',Vector3.new(x,y,z),Vector3.new(x+math.cos(a)*r,y+math.sin(a)*r,z),Vector3.new(x+math.cos(b)*r*.28,y+math.sin(b)*r*.28,z),color,.035)
  triangle(m,'CompassStar',Vector3.new(x,y,z),Vector3.new(x+math.cos(b)*r*.28,y+math.sin(b)*r*.28,z),Vector3.new(x+math.cos(c)*r,y+math.sin(c)*r,z),color,.035)
 end
end
local function ring(m,n,center,r,color,orientation,segments)
 local cf=CFrame.new(center)*(orientation or CFrame.identity);segments=segments or 16
 for i=0,segments-1 do local a=i*2*math.pi/segments;local b=(i+1)*2*math.pi/segments
  stroke(m,n,cf:PointToWorldSpace(Vector3.new(math.cos(a)*r,math.sin(a)*r,0)),cf:PointToWorldSpace(Vector3.new(math.cos(b)*r,math.sin(b)*r,0)),r*.045,color)
 end
end
local glyph={
 A={{{0,0},{.5,1},{1,0}},{{.23,.45},{.77,.45}}},
 C={{{1,.9},{.75,1},{.2,1},{0,.8},{0,.2},{.2,0},{.75,0},{1,.1}}},
 I={{{0,1},{1,1}},{{.5,1},{.5,0}},{{0,0},{1,0}}},
 O={{{.2,0},{.8,0},{1,.2},{1,.8},{.8,1},{.2,1},{0,.8},{0,.2},{.2,0}}},
 R={{{0,0},{0,1},{.7,1},{1,.8},{1,.6},{.7,.5},{0,.5}},{{.55,.5},{1,0}}},
 S={{{1,.9},{.8,1},{.2,1},{0,.8},{0,.65},{.2,.5},{.8,.5},{1,.35},{1,.2},{.8,0},{.2,0},{0,.1}}},
 T={{{0,1},{1,1}},{{.5,1},{.5,0}}},
 U={{{0,1},{0,.2},{.2,0},{.8,0},{1,.2},{1,1}}},
 Y={{{0,1},{.5,.5},{1,1}},{{.5,.5},{.5,0}}},
}
local function lettering(m,text,y,height,width,z,color)
 local cw=width/#text;local letterWidth=cw*.68
 for i=1,#text do local g=glyph[text:sub(i,i)];if g then
  local x=-width/2+(i-1)*cw+(cw-letterWidth)/2
  for _,line in ipairs(g) do for j=1,#line-1 do
   local a,b=line[j],line[j+1]
   stroke(m,'RaisedLetter_'..text:sub(i,i),Vector3.new(-x-a[1]*letterWidth,y+a[2]*height,z),Vector3.new(-x-b[1]*letterWidth,y+b[2]*height,z),height*.12,color)
  end end
 end end
end
local function frame(m,w,h,y,window)
 local depth=window and .55 or .3
 for _,x in ipairs({-w/2-.1,w/2+.1}) do
  box(m,'WalnutFrame',x,y,0,.2,h+.4,depth,C.wood)
  box(m,'BrassInset',x*.96,y,-depth/2-.025,.035,h+.1,.035,C.brass)
 end
 for _,yy in ipairs({y-h/2-.1,y+h/2+.1}) do
  box(m,'WalnutRail',0,yy,0,w+.4,.2,depth,C.wood)
  box(m,'BrassRail',0,yy+(yy<y and .09 or -.09),-depth/2-.025,w+.1,.035,.035,C.brass)
 end
 for _,x in ipairs({-w/2,w/2}) do for _,yy in ipairs({y-h/2,y+h/2}) do
  piece(m,'CornerInlay',Vector3.new(.12,.12,.05),Vector3.new(x,yy,-depth/2-.045),C.brass,nil,CFrame.Angles(0,0,math.pi/4))
 end end
end
local function pine(m,x,y,z,s)
 box(m,'TreeTrunk',x,y+s*.35,z,s*.1,s*.7,s*.1,C.wood)
 for i=0,2 do
  local yy=y+s*(.35+i*.23);local ww=s*(.58-i*.12)
  triangle(m,'PineFacet',Vector3.new(x-ww,yy,z),Vector3.new(x+ww,yy,z),Vector3.new(x,yy+s*.65,z),i%2==0 and C.green or C.sage,s*.26)
 end
end
local function house(m,x,y,z,s,wall,roof)
 box(m,'StorybookHouse',x,y+s*.5,z,s*.85,s,s*.6,wall)
 local a=Vector3.new(x-s*.55,y+s,z-s*.35);local b=Vector3.new(x+s*.55,y+s,z-s*.35);local c=Vector3.new(x,y+s*1.5,z-s*.35)
 triangle(m,'GabledRoof',a,b,c,roof,s*.8)
 box(m,'LitDoor',x,y+s*.24,z-s*.315,s*.18,s*.48,.045,C.brass)
 for _,dx in ipairs({-.22,.22}) do box(m,'LitWindow',x+dx*s,y+s*.73,z-s*.32,s*.16,s*.2,.05,C.paper) end
 box(m,'Chimney',x+s*.22,y+s*1.4,z+s*.04,s*.12,s*.45,s*.14,C.wood)
end
local function reliefLandscape(m,w,h,y,city)
 local z=-.16
 box(m,'PaintedSky',0,y,z+.1,w,h,.12,city and Color3.fromRGB(56,70,109) or Color3.fromRGB(163,203,203))
 local moon=piece(m,city and 'HoneyMoon' or 'PaperSun',Vector3.new(.07,h*.17,h*.17),Vector3.new(w*.3,y+h*.29,z-.04),city and Color3.fromRGB(246,207,137) or C.paper,Enum.PartType.Cylinder,CFrame.Angles(0,math.pi/2,0))
 for i=1,5 do star(m,-w*.38+(i%3)*w*.18,y+h*(.16+(i%2)*.23),z-.08,h*.023,C.paper) end
 if city then
  -- Silhouetted hills, then little houses at staggered depths: a miniature Atlas town.
  triangle(m,'DuskHill',Vector3.new(-w/2,y-h/2,z-.12),Vector3.new(w/2,y-h/2,z-.12),Vector3.new(-w*.15,y+h*.12,z-.12),Color3.fromRGB(86,115,119),.07)
  for i=1,7 do
   local s=h*(.14+(i%3)*.035);local x=-w*.41+(i-1)*w*.135;local yy=y-h*.43+(i%2)*h*.07
   house(m,x,yy,z-.24-(i%2)*.12,s,i%3==0 and C.sage or (i%3==1 and Color3.fromRGB(213,167,119) or Color3.fromRGB(190,125,103)),i%2==0 and C.green or C.clay)
  end
  box(m,'VillagePath',0,y-h*.46,z-.65,w,.1,.3,C.paper)
 else
  local colors={Color3.fromRGB(109,146,157),Color3.fromRGB(78,126,134),Color3.fromRGB(65,112,115)}
  for i=1,3 do
   local x=-w*.46+(i-1)*w*.38;local peak=y+h*(i==2 and .32 or .12);local zz=z-i*.12
   triangle(m,'MountainFacet',Vector3.new(math.max(-w/2,x-w*.35),y-h*.4,zz),Vector3.new(math.min(w/2,x+w*.36),y-h*.4,zz),Vector3.new(x,peak,zz),colors[i],.06)
   triangle(m,'SnowCap',Vector3.new(x-w*.07,peak-h*.14,zz-.05),Vector3.new(x+w*.07,peak-h*.14,zz-.05),Vector3.new(x,peak,zz-.05),C.paper,.04)
  end
  triangle(m,'SageMeadow',Vector3.new(-w/2,y-h/2,z-.52),Vector3.new(w/2,y-h/2,z-.52),Vector3.new(-w*.1,y-h*.14,z-.52),C.sage,.08)
  triangle(m,'TealRiver',Vector3.new(-w*.12,y-h/2,z-.59),Vector3.new(w*.2,y-h/2,z-.59),Vector3.new(w*.08,y-h*.19,z-.59),Color3.fromRGB(95,169,174),.04)
  for i=1,4 do pine(m,-w*.4+(i-1)*w*.24,y-h*.46,z-.75,h*.17) end
  house(m,w*.29,y-h*.46,z-.8,h*.16,C.paper,C.clay)
 end
end
local function fernLeaf(m,c,color)
 local a=c+Vector3.new(-.18,0,0);local b=c+Vector3.new(.18,0,0)
 triangle(m,'FernLeafFacet',a,b,c+Vector3.new(.04,.075,0),color,.06)
 triangle(m,'FernLeafFacet',b,a,c+Vector3.new(-.04,-.075,0),color:Lerp(C.green,.22),.06)
end
local function atlasGlobe(m)
 cylinder(m,'OctagonalPlinth',0,.07,0,.44,.14,C.wood)
 cylinder(m,'BrassFoot',0,.17,0,.31,.09,C.brass)
 cylinder(m,'GlobeStem',0,.31,0,.06,.25,C.brass)
 local center=Vector3.new(0,.83,0)
 facet(m,'OceanFacet',center,Vector3.new(.48,.48,.48),Color3.fromRGB(58,145,151),10,5)
 ring(m,'TiltedMeridian',center,.57,C.brass,CFrame.Angles(0,0,math.rad(-18)),20)
 -- A miniature grassy island crown with a house, path, and pines.
 cylinder(m,'IslandTop',0,1.19,0,.3,.09,C.sage)
 house(m,.06,1.23,-.04,.19,C.paper,C.clay)
 pine(m,-.16,1.23,.03,.17);pine(m,.18,1.23,.07,.14)
 box(m,'IslandPath',.02,1.244,-.18,.08,.02,.21,C.brass)
 for i=0,3 do
  local a=i*math.pi/2+.4;local x,z=math.cos(a)*.37,math.sin(a)*.37
  facet(m,'LandFacet',center+Vector3.new(x,.02,z),Vector3.new(.13,.19,.13),i%2==0 and C.sage or C.green,5,2)
 end
end

local function plant(m,fern)
 cylinder(m,'TerracottaPot',0,.3,0,.35,.6,C.clay);cylinder(m,'PotRim',0,.59,0,.4,.12,C.brass);cylinder(m,'Soil',0,.66,0,.31,.03,C.edge)
 for i=1,(fern and 7 or 6) do
  local a=i*2*math.pi/(fern and 7 or 6);local x,z=math.cos(a)*.27,math.sin(a)*.27
  if fern then
   stroke(m,'FernStem',Vector3.new(0,.68,0),Vector3.new(x*1.9,1.45,z*1.9),.025,C.green)
   for k=1,3 do local t=k/4;local c=Vector3.new(x*1.9*t,.68+.77*t,z*1.9*t)
    fernLeaf(m,c+Vector3.new(.11,0,0),C.sage)
    fernLeaf(m,c-Vector3.new(.11,0,0),C.green)
   end
  else facet(m,'SucculentFacet',Vector3.new(x,.85,z),Vector3.new(.19,.28,.17),i%2==0 and C.sage or C.green,5,2) end
 end
 if not fern then facet(m,'CenterBud',Vector3.new(0,1,0),Vector3.new(.15,.34,.15),C.sage,5,2) end
end
local function planter(m,r,height,wall,trim)
 cylinder(m,'Foot',0,.05,0,r*.83,.10,trim)
 cylinder(m,'Ceramic planter',0,height/2+.04,0,r,height,wall)
 cylinder(m,'Glazed lip',0,height,0,r*1.08,.10,trim)
 cylinder(m,'Potting soil',0,height+.058,0,r*.89,.022,C.edge)
 return height+.067
end

local function leaf(m,name,base,tip,width,depth,tint)
 local mid=(base+tip)/2
 return piece(m,name,Vector3.new(width,depth,(tip-base).Magnitude),mid,tint,Enum.PartType.Ball,CFrame.lookAt(Vector3.zero,tip-base))
end

local function greenhousePlant(m,id)
 if id=='GH02' then
  local soil=planter(m,.39,.48,Color3.fromRGB(198,131,101),Color3.fromRGB(242,194,142))
  local green=Color3.fromRGB(72,139,104)
  cylinder(m,'Cactus trunk',0,soil+.39,0,.16,.78,green)
  sphere(m,'Rounded crown',0,soil+.78,0,.32,.30,.32,green)
  for _,side in ipairs({-1,1}) do
   local height=side==1 and .43 or .29
   leaf(m,'Cactus arm',Vector3.new(side*.08,soil+height,0),Vector3.new(side*.32,soil+height+.12,0),.20,.20,green)
   cylinder(m,'Upright arm',side*.26,soil+height+.17,0,.10,.30,green)
   sphere(m,'Arm crown',side*.26,soil+height+.31,0,.20,.19,.20,green)
  end
  for i=0,7 do
   local a=i*math.pi/4
   for j=1,4 do sphere(m,'Tiny areole',math.cos(a)*.161,soil+.14+j*.14,math.sin(a)*.161,.024,.025,.024,C.paper) end
  end
  for i=0,4 do
   local a=i*math.pi*.4
   sphere(m,'Pink flower petal',math.cos(a)*.081,soil+.925,math.sin(a)*.081,.14,.085,.14,Color3.fromRGB(233,155,148))
  end
  sphere(m,'Flower center',0,soil+.96,0,.093,.055,.093,C.brass)
 elseif id=='GH03' then
  local soil=planter(m,.36,.48,Color3.fromRGB(101,153,145),Color3.fromRGB(197,221,193))
  for i=0,4 do
   local direction=Vector3.new(math.cos(i*math.pi*.4),0,math.sin(i*math.pi*.4))
   local across=Vector3.new(-direction.Z,0,direction.X)
   local base=Vector3.new(0,soil,0)+direction*.08
   local tip=base+direction*(.19+(i%2)*.08)+Vector3.new(0,.54+(i%3)*.12,0)
   stroke(m,'Mint stem',base,tip,.024,C.green)
   for j=1,3 do
    local node=base:Lerp(tip,j*.23)
    for _,side in ipairs({-1,1}) do
     local endPoint=node+across*side*(.32-j*.045)+direction*.08+Vector3.new(0,.09,0)
     leaf(m,'Mint leaf',node,endPoint,.15,.045,j%2==0 and C.sage or Color3.fromRGB(83,155,103))
    end
   end
  end
 elseif id=='GH05' then
  box(m,'Bonsai feet',0,.055,0,1.00,.11,.54,C.edge)
  box(m,'Oval bonsai tray',0,.15,0,1.28,.19,.74,Color3.fromRGB(95,117,141))
  box(m,'Ivory rim',0,.25,0,1.34,.075,.79,Color3.fromRGB(181,200,203))
  box(m,'Bonsai soil',0,.293,0,1.17,.055,.62,C.edge)
  local trunk={Vector3.new(.13,.31,0),Vector3.new(-.14,.66,0),Vector3.new(.05,1.02,0),Vector3.new(.33,1.19,.04)}
  for i=1,3 do stroke(m,'Twisted trunk',trunk[i],trunk[i+1],.135-i*.021,C.wood) end
  local crowns={Vector3.new(-.43,.83,-.13),Vector3.new(.43,1.28,.04),Vector3.new(-.14,1.14,.20)}
  for i,center in ipairs(crowns) do
   stroke(m,'Bonsai branch',trunk[i+1],center,.06,C.wood)
   for j=0,4 do
    local a=j*math.pi*.4
    sphere(m,'Leaf canopy',center.X+math.cos(a)*.18,center.Y+(j%2)*.07,center.Z+math.sin(a)*.11,.41,.23,.34,j%2==0 and C.green or C.sage)
   end
  end
  for i=1,4 do sphere(m,'Pebble',-.5+i*.13,.34,-.20,.11,.058,.076,C.paper) end
 elseif id=='GH06' then
  local soil=planter(m,.63,.92,Color3.fromRGB(199,189,145),Color3.fromRGB(230,214,170))
  stroke(m,'Main fig stem',Vector3.new(0,soil,0),Vector3.new(.13,3.08,0),.08,C.wood)
  for i=1,8 do
   local a=i*2.39996
   local direction=Vector3.new(math.cos(a),0,math.sin(a))
   local base=Vector3.new(.015*i,soil+.27*i,0)
   local node=base+direction*.28+Vector3.new(0,.16,0)
   local tip=node+direction*(.48+(i%3)*.075)+Vector3.new(0,.26,0)
   stroke(m,'Fig petiole',base,node,.031,C.green)
   leaf(m,'Fiddle fig leaf',node,tip,.48,.09,i%2==0 and C.green or Color3.fromRGB(71,130,86))
   stroke(m,'Leaf midrib',node+Vector3.new(0,.048,0),tip+Vector3.new(0,.048,0),.018,C.sage)
  end
 else
  cylinder(m,'Walnut plinth',0,.07,0,.50,.14,C.wood)
  cylinder(m,'Brass collar',0,.16,0,.47,.07,C.brass)
  cylinder(m,'Terrarium soil',0,.24,0,.39,.105,C.edge)
  for i=1,8 do
   local a=i*2.39996
   local radius=.12+(i%3)*.105
   sphere(m,'Moss cushion',math.cos(a)*radius,.30,math.sin(a)*radius,.23,.13,.19,i%2==0 and C.sage or C.green)
  end
  for i=0,2 do
   local x=-.18+i*.17
   local stemTop=.51+(i%2)*.12
   cylinder(m,'Mushroom stem',x,(.30+stemTop)/2,.03,.029,stemTop-.30,C.paper)
   sphere(m,'Toadstool cap',x,stemTop,.03,.17,.095,.17,Color3.fromRGB(192,109,102))
  end
  local glass=sphere(m,'Glass bell',0,.60,0,.94,.86,.94,Color3.fromRGB(182,223,210))
  glass.Material=Enum.Material.Glass;glass.Transparency=.79
  cylinder(m,'Brass handle',0,1.04,0,.076,.07,C.brass)
 end
end

local function deskClock(m)
 box(m,'Walnut plinth',0,.075,0,1.14,.15,.53,C.wood)
 box(m,'Brass plinth inset',0,.142,-.24,1.03,.042,.04,C.brass)
 local function disc(name,x,y,z,r,d,tint)
  return piece(m,name,Vector3.new(d,r*2,r*2),Vector3.new(x,y,z),tint,Enum.PartType.Cylinder,CFrame.Angles(0,math.pi/2,0))
 end
 disc('Walnut clock case',0,.64,0,.54,.38,C.wood)
 disc('Bezel',0,.64,-.193,.49,.06,C.brass)
 disc('Ivory dial',0,.64,-.23,.43,.028,C.paper)
 for i=0,11 do
  local a=i*math.pi/6
  local d=Vector3.new(math.sin(a),math.cos(a),0)
  local center=Vector3.new(0,.64,-.249)
  stroke(m,'Hour mark',center+d*(i%3==0 and .34 or .37),center+d*.40,i%3==0 and .022 or .012,C.ink)
 end
 local center=Vector3.new(0,.64,-.27)
 stroke(m,'Hour hand',center,center+Vector3.new(-.17,.12,0),.035,C.ink)
 stroke(m,'Minute hand',center,center+Vector3.new(.19,.25,0),.024,C.ink)
 sphere(m,'Pin',0,.64,-.276,.052,.052,.038,C.brass)
end

local function picture(m,id)
 box(m,'Paper',0,2,0,4,4,.16,id=='GW01' and C.paper or C.sage);frame(m,4,4,2,false)
 if id=='GW01' then
  -- Raised lettering remains visible in the shop; no SurfaceGui dependency.
  lettering(m,'STAY',2.35,.6,2.8,-.18,C.ink)
  lettering(m,'CURIOUS',1.45,.55,3.35,-.18,C.ink)
  star(m,0,3.48,-.2,.27,C.brass)
  for _,x in ipairs({-1.25,1.25}) do star(m,x,.7,-.2,.13,C.brass) end
  box(m,'LittleBookPages',0,.67,-.15,.9,.28,.1,C.paper)
  for _,yy in ipairs({.5,.84}) do box(m,'LittleBookCover',0,yy,-.18,1.1,.06,.14,C.clay) end
  box(m,'BookSpine',-.5,.67,-.19,.1,.35,.16,C.clay)
 else
  reliefLandscape(m,3.72,3.72,2,id=='GW05')
  -- Deliberately chunky double mat makes a tiny world in a gilded frame.
  for _,x in ipairs({-1.92,1.92}) do box(m,'IvoryMat',x,2,-.22,.12,3.96,.08,C.paper) end
  for _,yy in ipairs({.08,3.92}) do box(m,'IvoryMat',0,yy,-.22,3.96,.12,.08,C.paper) end
 end
end
local function windowView(m,id)
 reliefLandscape(m,11.6,9.6,5,id=='AR07');frame(m,12,10,5,true)
 box(m,'WindowSill',0,-.23,-.36,12.7,.3,1.2,C.wood)
 box(m,'SillInlay',0,-.41,-.4,12.3,.05,1,C.brass)
 box(m,'WindowMullion',0,5,-1.35,.16,9.9,.14,C.wood)
 box(m,'WindowCrossbar',0,5.5,-1.35,12,.14,.14,C.wood)
 triangle(m,'Pediment',Vector3.new(-2.2,10.2,0),Vector3.new(2.2,10.2,0),Vector3.new(0,11.1,0),C.wood,.3)
 star(m,0,10.52,-.2,.24,C.brass)
end
function F.build(id)
 local m=Instance.new('Model');m.Name=id;m:SetAttribute('ShopAssetVersion',F.VERSION)
 if id=='PLUSH01' or id=='PLUSH02' then
  local bunny=id=='PLUSH02'
  local fur=bunny and Color3.fromRGB(207,187,222) or Color3.fromRGB(209,154,96)
  local function soft(name,x,y,z,w,h,d,color)
   local p=sphere(m,name,x,y,z,w,h,d,color);p.Material=Enum.Material.Fabric
  end
  soft('Body',0,.56,0,.95,1.04,.77,fur)
  soft('Head',0,1.20,-.04,1.03,.88,.79,fur)
  soft('Muzzle',0,1.08,-.37,.49,.31,.19,C.paper)
  soft('Nose',0,1.16,-.47,.13,.10,.09,C.edge)
  for _,sign in ipairs({-1,1}) do
   soft('Ear',sign*.32,bunny and 1.86 or 1.58,0,.31,bunny and .8 or .34,.25,fur)
   soft('Inner ear',sign*.32,bunny and 1.86 or 1.58,-.11,.16,bunny and .53 or .17,.07,C.clay)
   soft('Eye',sign*.21,1.29,-.39,.085,.10,.07,C.ink)
   soft('Paw',sign*.33,.17,-.22,.42,.32,.46,fur)
   soft('Arm',sign*.45,.67,-.06,.32,.48,.30,fur)
  end
  cylinder(m,'Scarf',0,.9,0,.42,.15,bunny and C.brass or C.sage)
 elseif id=='GLOW01' then
  local last
  for i=0,16 do
   local t=i/16
   local point=Vector3.new(-6+12*t,-1.35*math.sin(math.pi*t),-2+4*t)
   if last then stroke(m,'Braided wire',last,point,.05,C.wood) end
   if i%2==0 then
    local bulb=sphere(m,'Firefly',point.X,point.Y-.14,point.Z,.22,.32,.22,Color3.fromRGB(255,219,145))
    bulb.Material=Enum.Material.Neon
   end
   last=point
  end
 elseif id=='LEAF01' then
  for i=1,24 do
   local angle=i*math.pi/12
   local x,y=.97*math.cos(angle),.97*math.sin(angle)
   local leaf=sphere(m,'Evergreen sprig',x,y,0,.37,.59,.28,i%2==0 and C.green or C.sage)
   leaf.CFrame=leaf.CFrame*CFrame.Angles(0,0,angle+.45)
   if i%3==0 then sphere(m,'Berry',x,y,-.15,.18,.18,.17,Color3.fromRGB(165,49,56)) end
  end
  for _,sign in ipairs({-1,1}) do
   local bow=sphere(m,'Bow loop',sign*.18,.94,-.2,.44,.25,.16,C.clay)
   bow.CFrame=bow.CFrame*CFrame.Angles(0,0,sign*.35)
  end
 elseif id=='JN05' then
  local top=box(m,'Desktop',0,3.15,0,7,.3,3.5,C.wood);top.CanCollide=true
  box(m,'WritingInset',0,3.315,0,4.8,.025,2.6,C.sage)
  for _,x in ipairs({-2.9,2.9}) do for _,z in ipairs({-1.2,1.2}) do local p=box(m,'DeskLeg',x,1.5,z,.35,3,.35,C.edge);p.CanCollide=true end end
  box(m,'Drawer',0,2.6,.8,4,.65,.9,C.wood);box(m,'BrassPull',0,2.6,1.31,.65,.12,.12,C.brass)
 elseif id=='JN01' then
  cylinder(m,'Seat',0,2.25,0,1.05,.35,C.wood)
  for _,x in ipairs({-.65,.65}) do for _,z in ipairs({-.65,.65}) do local p=box(m,'StoolLeg',x,1.05,z,.2,2.1,.2,C.edge);p.CanCollide=true end end
  local seat=Instance.new('Seat');seat.Name='StudySeat';seat.Size=Vector3.new(1.7,.15,1.7);seat.CFrame=CFrame.new(0,2.5,0);seat.Anchored=true;seat.Transparency=1;seat.CanCollide=false;seat.Parent=m
  local at=Instance.new('Attachment');at.Position=Vector3.new(0,1,0);at.Parent=seat
  local prompt=Instance.new('ProximityPrompt');prompt.Name='SitPrompt';prompt.ActionText='Sit down';prompt.ObjectText='Study stool';prompt.MaxActivationDistance=7;prompt.Parent=at
  game:GetService('CollectionService'):AddTag(seat,'StudyFurnitureSeat')
 elseif id=='LL01' then
  cylinder(m,'Tray',0,.055,0,.6,.11,C.brass)
  for i=1,3 do
   local x=(i-2)*.32;local h=.45+i*.16;cylinder(m,'Candle',x,h/2+.1,0,.13,h,C.paper)
   local p=sphere(m,'Flame',x,h+.15,0,.1,.2,.1,C.brass);p.Material=Enum.Material.Neon
  end
  local light=Instance.new('PointLight');light.Color=C.brass;light.Brightness=.7;light.Range=8;light.Parent=m:FindFirstChild('Flame')
 elseif id=='LL02' then
  cylinder(m,'BrassBase',0,.075,0,.48,.15,C.brass);cylinder(m,'LampStem',0,.65,0,.055,1.1,C.brass)
  piece(m,'GreenGlassShade',Vector3.new(1.45,.55,.62),Vector3.new(0,1.3,0),C.green,Enum.PartType.Ball)
  box(m,'LightDiffuser',0,1.12,0,1.1,.04,.42,C.paper)
  local l=Instance.new('PointLight');l.Color=Color3.fromRGB(255,224,161);l.Range=11;l.Brightness=.6;l.Parent=m.LampStem
 elseif id=='UF01' or id=='UF02' then
  if id=='UF01' then cylinder(m,'WovenRoundRug',0,.04,0,3.2,.08,Color3.fromRGB(193,154,115))
  else
   box(m,'SageRug',0,.04,0,7.5,.08,9,C.sage)
   for _,x in ipairs({-3.3,3.3}) do box(m,'IvoryBorder',x,.087,0,.16,.02,8.3,C.paper) end
   for _,z in ipairs({-4.1,4.1}) do box(m,'IvoryBorder',0,.087,z,6.75,.02,.16,C.paper) end
   for i=-2,2 do piece(m,'WovenDiamond',Vector3.new(.55,.02,.55),Vector3.new(0,.1,i*1.4),C.paper,nil,CFrame.Angles(0,math.pi/4,0)) end
  end
 elseif id=='GH01' or id=='GH04' then plant(m,id=='GH04')
 elseif id=='GH02' or id=='GH03' or id=='GH05' or id=='GH06' or id=='GH08' then greenhousePlant(m,id)
 elseif id=='GW01' or id=='GW03' or id=='GW05' then picture(m,id)
 elseif id=='AR07' or id=='AR09' then windowView(m,id)
 elseif id=='DC01' then
  cylinder(m,'PencilCup',0,.35,0,.25,.7,C.clay)
  for i=1,5 do local a=i*1.256;local x,z=math.cos(a)*.14,math.sin(a)*.14;box(m,'Pencil',x,.85,z,.045,.85,.045,i%2==0 and C.brass or C.sage);sphere(m,'Graphite',x,1.29,z,.04,.1,.04,C.edge) end
 elseif id=='DC02' then
  cylinder(m,'Mug',0,.3,0,.28,.6,C.paper);cylinder(m,'Tea',0,.61,0,.23,.02,C.wood)
  for i=1,8 do local a=i*math.pi/4;sphere(m,'Handle',.3+math.cos(a)*.15,.3+math.sin(a)*.2,0,.1,.1,.1,C.paper) end
 elseif id=='DC04' then
  atlasGlobe(m)
 elseif id=='DC05' then deskClock(m)
 elseif id=='SC01' then
  box(m,'LeatherCover',0,.15,0,2.4,.3,3.3,C.wood);box(m,'Pages',0,.15,-.02,2.2,.22,3,C.paper)
  box(m,'TopCover',0,.32,0,2.4,.07,3.3,C.wood);box(m,'Spine',-1.14,.15,0,.15,.35,3.3,C.edge)
  for _,z in ipairs({-1.15,1.15}) do box(m,'GoldEmbossing',0,.365,z,1.9,.015,.045,C.brass) end
 elseif id=='SC19' then
  box(m,'KraftCard',0,.055,0,2.8,.11,1.8,Color3.fromRGB(203,174,132));box(m,'PaperInset',0,.12,0,2.5,.02,1.5,C.paper)
  for i=1,3 do box(m,'WritingLine',0,.14,-.55+i*.3,1.9,.015,.025,C.wood) end
 elseif id=='RQ01' then
  cylinder(m,'BalanceBase',0,.1,0,.7,.2,C.brass);cylinder(m,'BalanceStem',0,1.2,0,.08,2.2,C.brass);box(m,'BalanceBeam',0,2.3,0,2.5,.1,.1,C.brass)
  for _,x in ipairs({-1,1}) do cylinder(m,'HangingChain',x,1.9,0,.025,.75,C.brass);cylinder(m,'ScalePan',x,1.48,0,.42,.08,C.brass) end
 end
 -- Shared brass and paper details tie the whole collection to the Learning Atlas.
 if id=='JN05' then
  for _,x in ipairs({-3.05,3.05}) do for _,z in ipairs({-1.35,1.35}) do box(m,'BrassCorner',x,3.32,z,.32,.025,.32,C.brass) end end
  for i=1,3 do local b=box(m,'ReferenceBook',2.2,3.4+i*.12,-.6,1.05,.1,.8,i%2==0 and C.clay or C.sage);b.CFrame=b.CFrame*CFrame.Angles(0,(i-2)*.12,0) end
 elseif id=='JN01' then
  cylinder(m,'SageSeatPad',0,2.45,0,.86,.12,C.sage)
  ring(m,'BrassFootrest',Vector3.new(0,.8,0),.83,C.brass,CFrame.Angles(math.pi/2,0,0),12)
 elseif id=='LL02' then
  for _,x in ipairs({-.5,.5}) do stroke(m,'ShadeBrassRib',Vector3.new(x,1.12,-.24),Vector3.new(x,1.48,0),.035,C.brass) end
  cylinder(m,'LampFinial',0,1.62,0,.065,.12,C.brass)
 elseif id=='DC02' then
  cylinder(m,'Saucer',0,.035,0,.47,.07,C.sage)
  box(m,'TeaTagString',.22,.5,-.23,.02,.4,.02,C.brass)
  local tag=box(m,'TeaTag',.22,.29,-.28,.15,.16,.025,C.sage);star(m,.22,.29,-.31,.045,C.brass)
 elseif id=='SC01' then
  box(m,'RibbonBookmark',.65,.18,1.7,.17,.025,.55,C.clay)
  ring(m,'CoverCompass',Vector3.new(0,.375,0),.46,C.brass,CFrame.Angles(math.pi/2,0,0),12)
 elseif id=='UF01' then
  for _,r in ipairs({2.6,2.85}) do ring(m,'WovenRing',Vector3.new(0,.09,0),r,C.paper,CFrame.Angles(math.pi/2,0,0),24) end
 elseif id=='SC19' then
  box(m,'SageRibbon',-.98,.145,0,.2,.025,1.5,C.sage)
 end
 m.WorldPivot=CFrame.identity
 return m
end
function F.ensure(parent,catalog)
 local folder=parent:FindFirstChild('ShopAssets')
 if not folder then folder=Instance.new('Folder');folder.Name='ShopAssets';folder.Parent=parent end
 for id,item in pairs(catalog.items) do if item.active then
  local old=folder:FindFirstChild(id)
  if not old or old:GetAttribute('ShopAssetVersion')~=F.VERSION then
   local m=F.build(id);if old then old:Destroy() end;m.Parent=folder
  end
 end end
 return folder
end
return F

