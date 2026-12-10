-- Original miniature props rendered directly in the worksheet wizard
local Art = {}
local function color(hex) return Color3.fromHex(hex) end
local walnut=color('604331')
local brass=color('D7A654')
local paper=color('FFF1CF')
local sage=color('7EA477')
local forest=color('355E52')
local clay=color('C87757')
local blue=color('438EBD')
local shadow=color('31424A')

local function piece(parent,name,size,cf,tint,shape)
 local part=Instance.new('Part')
 part.Name=name
 part.Size=size
 part.CFrame=cf
 part.Color=tint
 part.Material=Enum.Material.SmoothPlastic
 part.Anchored=true
 part.CanCollide=false
 part.CastShadow=false
 if shape then part.Shape=shape end
 part.Parent=parent
 return part
end
local function block(parent,name,cf,x,y,z,tint)
 return piece(parent,name,Vector3.new(x,y,z),cf,tint)
end
local function ball(parent,name,cf,x,y,z,tint)
 return piece(parent,name,Vector3.new(x,y,z),cf,tint,Enum.PartType.Ball)
end
local function disc(parent,name,cf,r,h,tint)
 return piece(parent,name,Vector3.new(h,r*2,r*2),cf*CFrame.Angles(0,0,math.pi/2),tint,Enum.PartType.Cylinder)
end
local function plate(parent,name,cf,w,h,d,r,tint)
 block(parent,name,cf,w-2*r,h,d,tint)
 block(parent,name,cf,w,h,d-2*r,tint)
 for _,x in {-1,1} do
  for _,z in {-1,1} do disc(parent,name,cf*CFrame.new(x*(w/2-r),0,z*(d/2-r)),r,h,tint) end
 end
end
local function line(parent,name,a,b,width,tint)
 block(parent,name,CFrame.lookAt((a+b)/2,b),width,width,(b-a).Magnitude+.014,tint)
end
local function book(parent,cf,w,d,cover)
 plate(parent,'Page block',cf*CFrame.new(.045,.16,0),w-.09,.22,d-.10,.08,paper)
 for _,y in {.04,.29} do plate(parent,'Book cover',cf*CFrame.new(0,y,0),w,.08,d,.11,cover) end
 block(parent,'Book spine',cf*CFrame.new(-w/2+.09,.16,0),.14,.25,d-.12,cover:Lerp(walnut,.22))
 for _,z in {-d*.34,d*.34} do block(parent,'Gilt spine band',cf*CFrame.new(-w/2+.008,.16,z),.018,.21,.036,brass) end
end
local function stand(parent)
 plate(parent,'Display plinth',CFrame.new(0,.08,.20),4.9,.15,3.78,.30,walnut)
 plate(parent,'Plinth inlay',CFrame.new(0,.162,.20),4.7,.034,3.58,.26,color('BA956D'))
end
local function globe(parent)
 stand(parent)
 book(parent,CFrame.new(-.38,.20,.15)*CFrame.Angles(0,.13,0),3.28,2.30,forest)
 book(parent,CFrame.new(-.47,.52,.12)*CFrame.Angles(0,-.12,0),2.85,2.10,sage)
 local center=Vector3.new(-.56,2.63,0)
 local radius=1.17
 disc(parent,'Globe foot',CFrame.new(-.56,.94,0),.62,.17,brass)
 disc(parent,'Globe stem',CFrame.new(-.56,1.16,0),.15,.42,walnut)
 ball(parent,'Ocean',CFrame.new(center),radius*2,radius*2,radius*2,blue)
 local green=color('91BE57')
 for _,p in ipairs({
  {-40,40,.74,.52},{-42,19,.68,.57},{-55,3,.49,.46},{-64,-22,.38,.64},
  {24,45,.72,.36},{14,26,.59,.49},{29,11,.62,.7},{44,-12,.30,.50},
  {62,33,.69,.32},{83,22,.59,.37},{83,-34,.43,.34},{-12,56,.24,.24}
 }) do
  local lon,lat=math.rad(p[1]),math.rad(p[2])
  local normal=Vector3.new(math.sin(lon)*math.cos(lat),math.sin(lat),math.cos(lon)*math.cos(lat))
  local point=center+normal*(radius-.04)
  ball(parent,'Rounded landmass',CFrame.lookAt(point,point+normal),p[3],p[4],.21,green:Lerp(sage,(p[1]%3)*.08))
 end
 local mount=CFrame.new(center)*CFrame.Angles(0,-.14,math.rad(19))
 local function meridian(a)
  return mount:PointToWorldSpace(Vector3.new(math.cos(a)*1.38,math.sin(a)*1.38,0))
 end
 for i=0,30 do
  local a=math.rad(85+i*6.3)
  line(parent,'Brass arc',meridian(a),meridian(a+math.rad(6.3)),.103,brass)
 end
 for _,angle in {math.rad(85),math.rad(280.3)} do
  local point=meridian(angle)
  line(parent,'Globe pin',point,center+(point-center).Unit*1.12,.11,brass)
 end
 local lantern=CFrame.new(1.59,.20,.68)
 plate(parent,'Lantern foot',lantern*CFrame.new(0,.09,0),.79,.18,.79,.10,walnut)
 plate(parent,'Amber glass',lantern*CFrame.new(0,.57,0),.56,.79,.56,.07,color('FFD88C'))
 for _,x in {-.32,.32} do
  for _,z in {-.32,.32} do block(parent,'Lantern mullion',lantern*CFrame.new(x,.60,z),.074,.84,.074,brass) end
 end
 plate(parent,'Lantern cap',lantern*CFrame.new(0,1.02,0),.76,.13,.76,.10,walnut)
 disc(parent,'Lantern finial',lantern*CFrame.new(0,1.15,0),.12,.15,brass)
end

local function laptop(parent)
 stand(parent)
 local hinge=CFrame.new(.07,.65,-.74)*CFrame.Angles(math.rad(-13),0,0)
 local shell=color('E4A752')
 local coral=color('CE887F')
 plate(parent,'Laptop base',CFrame.new(.07,.48,.02),3.56,.40,2.52,.22,shell)
 local screen=hinge*CFrame.new(0,1.04,0)*CFrame.Angles(math.pi/2,0,0)
 plate(parent,'Screen housing',screen,3.46,.25,2.19,.20,shell)
 plate(parent,'Display',screen*CFrame.new(0,.145,0),3.08,.046,1.84,.15,forest)
 plate(parent,'Planner header',screen*CFrame.new(0,.183,-.62),2.61,.023,.23,.08,sage)
 for i=1,3 do
  local row=-.30+(i-1)*.39
  plate(parent,'Planner entry',screen*CFrame.new(0,.183,row),2.61,.023,.28,.075,paper)
  plate(parent,'Planner check',screen*CFrame.new(-1.12,.201,row),.16,.018,.16,.035,sage)
  block(parent,'Planner line',screen*CFrame.new(.08,.202,row),1.59,.018,.052,brass)
 end
 for row=1,3 do
  for column=1,9 do
   plate(parent,'Key',CFrame.new(-1.27+(column-1)*.33,.708,-.62+(row-1)*.25),.26,.076,.174,.04,coral)
  end
 end
 plate(parent,'Trackpad',CFrame.new(.07,.694,.72),1.02,.047,.54,.11,coral)
 book(parent,CFrame.new(-1.52,.19,.92)*CFrame.Angles(0,.18,0),1.46,.98,forest)
 disc(parent,'Plant pot',CFrame.new(1.89,.44,-.76),.28,.49,clay)
 disc(parent,'Plant soil',CFrame.new(1.89,.695,-.76),.24,.05,walnut)
 for i=1,5 do
  local a=i*math.pi*.4
  local cf=CFrame.new(1.89+math.cos(a)*.18,.88+(i%2)*.11,-.76+math.sin(a)*.18)*CFrame.Angles(0,-a,.45)
  ball(parent,'Oval plant leaf',cf,.29,.59,.18,i%2==0 and sage or forest)
 end
end

local function document(parent,cf,w,d)
 plate(parent,'Paper',cf,w,.04,d,.08,paper)
 block(parent,'Title line',cf*CFrame.new(-w*.10,.029,-d*.30),w*.53,.018,.055,walnut)
 for i=1,5 do
  block(parent,'Printed line',cf*CFrame.new(-w*.07,.029,-d*.13+(i-1)*d*.12),w*(i%3==0 and .53 or .67),.017,.035,color('B29673'))
 end
end

local function printer(parent)
 stand(parent)
 plate(parent,'Printer base',CFrame.new(0,.32,.09),3.85,.27,2.69,.22,shadow)
 plate(parent,'Walnut shell',CFrame.new(0,.88,.03),3.81,1.01,2.62,.22,walnut)
 plate(parent,'Printer lid',CFrame.new(0,1.42,-.04),3.77,.27,2.50,.20,brass)
 plate(parent,'Forest lid inset',CFrame.new(0,1.575,-.11),3.26,.063,2.10,.15,forest)
 block(parent,'Front recess',CFrame.new(0,.76,1.35),2.34,.48,.06,shadow)
 plate(parent,'Output tray',CFrame.new(0,.53,1.63),2.37,.11,1.27,.13,walnut)
 document(parent,CFrame.new(-.03,.61,1.59)*CFrame.Angles(0,.06,0),1.71,1.34)
 local feed=CFrame.new(0,1.88,-.91)*CFrame.Angles(math.rad(69),0,0)
 plate(parent,'Raised paper support',feed,2.72,.12,1.79,.17,shadow)
 document(parent,feed*CFrame.new(0,.092,-.04),2.05,1.56)
 disc(parent,'Status light',CFrame.new(1.47,1.59,.73),.087,.029,sage)
 book(parent,CFrame.new(-1.38,.19,1.06)*CFrame.Angles(0,-.18,0),1.59,1.02,clay)
end

local function printPreview(parent)
 local tilt=CFrame.Angles(math.rad(38),math.rad(-8),0)
 document(parent,tilt*CFrame.new(-.16,.025,-.12)*CFrame.Angles(0,.17,0),1.91,2.58)
 document(parent,tilt*CFrame.new(.16,.08,.08)*CFrame.Angles(0,-.06,0),1.91,2.58)
end
local builders={globe,laptop,printer,printPreview}
function Art.mount(view,step)
 local scene=Instance.new('WorldModel')
 scene.Parent=view
 builders[step](scene)
 local cf,size=scene:GetBoundingBox()
 local camera=Instance.new('Camera')
 camera.FieldOfView=32
 camera.Parent=view
 view.CurrentCamera=camera
 local direction=Vector3.new(4,3.1,6.8).Unit
 -- Fronts face +Z here. The camera looks down across the front and right sides.
 local basis=CFrame.lookAt(cf.Position+direction,cf.Position)
 local halfX,halfY,halfZ=0,0,0
 for _,x in {-.5,.5} do for _,y in {-.5,.5} do for _,z in {-.5,.5} do
  local p=basis:VectorToObjectSpace(cf:VectorToWorldSpace(Vector3.new(size.X*x,size.Y*y,size.Z*z)))
  halfX,halfY,halfZ=math.max(halfX,math.abs(p.X)),math.max(halfY,math.abs(p.Y)),math.max(halfZ,math.abs(p.Z))
 end end end
 local function fit()
  local pixels=view.AbsoluteSize
  if pixels.X<1 or pixels.Y<1 then return end
  local slope=math.tan(math.rad(camera.FieldOfView)*.5)
  local dist=math.max(halfX/(slope*pixels.X/pixels.Y),halfY/slope)*.94+halfZ
  camera.CFrame=CFrame.lookAt(cf.Position+direction*dist,cf.Position)
 end
 view:GetPropertyChangedSignal('AbsoluteSize'):Connect(fit)
 task.defer(fit)
end
return Art
