local Graph=require(game:GetService('ReplicatedStorage').Modules.GraphMath)
local Calculator={}
local function unscaledSize(o)
 local factor=1 local p=o
 while p do
  for _,child in ipairs(p:GetChildren()) do if child:IsA('UIScale') then factor*=child.Scale end end
  p=p.Parent
 end
 return o.AbsoluteSize / math.max(.001,factor)
end
local colors={Color3.fromRGB(38,111,159),Color3.fromRGB(182,85,80),Color3.fromRGB(74,132,94)}
local function make(kind,parent,p)
 -- The outer shade controls stacking; descendants use their hierarchy
 if p.ZIndex and p.ZIndex>70 then p.ZIndex=1 end
 local o=Instance.new(kind);for k,v in pairs(p) do o[k]=v end;o.Parent=parent;return o
end
function Calculator.new(parent,palette)
 if parent:IsA('LayerCollector') then parent.ZIndexBehavior=Enum.ZIndexBehavior.Sibling end
 local C=palette or {paper=Color3.new(1,1,1),ink=Color3.fromRGB(24,33,40),cream=Color3.fromRGB(238,241,245),sage=Color3.fromRGB(191,218,235),teal=Color3.fromRGB(0,117,187),line=Color3.fromRGB(190,195,200)}
 local shade=make('Frame',parent,{Name='GraphingCalculator',Visible=false,Size=UDim2.fromScale(1,1),BackgroundColor3=C.ink,BackgroundTransparency=.45,Active=true,ZIndex=70})
 local panel=make('Frame',shade,{Name='CalculatorPanel',Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromScale(.94,.9),BackgroundColor3=C.paper,BorderSizePixel=0,ZIndex=71})
 make('UISizeConstraint',panel,{MaxSize=Vector2.new(1060,760)});make('UICorner',panel,{CornerRadius=UDim.new(0,12)})
 local function text(n,value,x,y,w,h,size)
  return make('TextLabel',panel,{Name=n,Text=value,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),TextSize=size or 17,Font=Enum.Font.BuilderSans,TextColor3=C.ink,BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=72})
 end
 local function button(n,value,x,y,w,h,fn)
  local b=make('TextButton',panel,{Name=n,Text=value,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),TextSize=17,Font=Enum.Font.BuilderSansMedium,TextColor3=C.ink,BackgroundColor3=C.sage,BorderSizePixel=0,ZIndex=72});make('UICorner',b,{CornerRadius=UDim.new(0,7)});b.Activated:Connect(fn);return b
 end
 text('Title','Graphing calculator',18,14,400,32,24)
 local close=button('Close','Close',0,14,78,32,function() shade.Visible=false end);close.Position=UDim2.new(1,-96,0,14)
 local help=text('Capabilities','Enter y=f(x) or x=constant. Trig uses radians. This is a native practice tool, not Desmos.',18,52,900,40,14)
 local inputs={};local compiled={};local xmin,xmax,ymin,ymax=-10,10,-10,10
 local plot,version= nil,0;local redraw
 for i=1,3 do
  local dot=text('Color'..i,'●',18,98+(i-1)*50,20,30,22);dot.TextColor3=colors[i]
  inputs[i]=make('TextBox',panel,{Name='Expression'..i,Position=UDim2.fromOffset(44,96+(i-1)*50),Size=UDim2.fromOffset(240,40),Text='',PlaceholderText=i==1 and 'y = x^2' or i==2 and 'y = 2x + 1' or 'x = 3',ClearTextOnFocus=false,TextSize=19,Font=Enum.Font.BuilderSans,TextColor3=colors[i],BackgroundColor3=C.cream,BorderSizePixel=0,ZIndex=72})
  make('UICorner',inputs[i],{CornerRadius=UDim.new(0,6)})
  inputs[i].FocusLost:Connect(function() if redraw then redraw() end end)
 end
 local status=text('Status','',18,244,266,54,14)
 plot=make('Frame',panel,{Name='Graph',Position=UDim2.fromOffset(304,96),Size=UDim2.new(1,-324,1,-148),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ClipsDescendants=true,ZIndex=72})
 make('UIStroke',plot,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C.line,Thickness=1})
 local coordinates=text('WindowBounds','',304,0,650,30,13);coordinates.Position=UDim2.new(0,304,1,-43)
 local readout=text('Readout','',18,486,266,180,15)
 local trace=make('TextBox',panel,{Name='TraceX',Position=UDim2.fromOffset(18,438),Size=UDim2.fromOffset(112,36),Text='0',PlaceholderText='x value',ClearTextOnFocus=false,TextSize=18,Font=Enum.Font.BuilderSans,TextColor3=C.ink,BackgroundColor3=C.cream,BorderSizePixel=0,ZIndex=72})
 local resultOverlay
 local function showResults(title,lines)
  if resultOverlay then resultOverlay:Destroy() end
  resultOverlay=make('Frame',panel,{Name='NumericalResults',Position=UDim2.fromScale(.05,.14),Size=UDim2.fromScale(.9,.8),BackgroundColor3=C.paper,BorderSizePixel=0,ZIndex=76})
  make('UIStroke',resultOverlay,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C.teal,Thickness=2})
  local closeResult=make('TextButton',resultOverlay,{Text='Close',Size=UDim2.fromOffset(78,32),Position=UDim2.new(1,-92,0,10),TextSize=17,Font=Enum.Font.BuilderSans,TextColor3=C.ink,BackgroundColor3=C.sage,ZIndex=77});closeResult.Activated:Connect(function() resultOverlay:Destroy();resultOverlay=nil end)
  local scroll=make('ScrollingFrame',resultOverlay,{Position=UDim2.fromOffset(16,54),Size=UDim2.new(1,-32,1,-70),AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),ScrollBarThickness=5,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=77})
  local label=make('TextLabel',scroll,{Size=UDim2.new(1,-8,0,0),AutomaticSize=Enum.AutomaticSize.Y,Text=title..'\n\n'..table.concat(lines,'\n'),TextSize=18,Font=Enum.Font.BuilderSans,TextColor3=C.ink,BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=78})
 end
 local function line(parent,x1,y1,x2,y2,color,thickness)
  local size=unscaledSize(plot);local a,b=Vector2.new(x1*size.X,y1*size.Y),Vector2.new(x2*size.X,y2*size.Y);local d=b-a
  if d.Magnitude<.3 then return end
  make('Frame',parent,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2),Size=UDim2.fromOffset(d.Magnitude,thickness or 2),Rotation=math.deg(math.atan2(d.Y,d.X)),BackgroundColor3=color,BorderSizePixel=0,ZIndex=74})
 end
 local function graphLabel(value,x,y)
  make('TextLabel',plot,{Text=value,Position=UDim2.fromScale(x,y),Size=UDim2.fromOffset(48,18),TextSize=12,Font=Enum.Font.BuilderSans,TextColor3=Color3.fromRGB(70,80,90),BackgroundTransparency=1,ZIndex=75})
 end
 local function gridStep(span)
  local raw=span/10;local base=10^math.floor(math.log(raw)/math.log(10));local ratio=raw/base
  return (ratio<=1 and 1 or ratio<=2 and 2 or ratio<=5 and 5 or 10)*base
 end
 redraw=function()
  version=version+1;local token=version;compiled={}
  for _,child in ipairs(plot:GetChildren()) do if child:IsA('GuiObject') then child:Destroy() end end
  local errors={}
  for i,input in ipairs(inputs) do if input.Text:match('%S') then local f,message=Graph.compile(input.Text);compiled[i]=f;if not f then table.insert(errors,'Line '..i..': '..message) end end end
  status.Text=#errors>0 and table.concat(errors,'\n') or 'Functions: sqrt, abs, sin, cos, tan, ln, log, exp. Use * between named terms.'
  coordinates.Text=string.format('x: %.4g to %.4g    y: %.4g to %.4g',xmin,xmax,ymin,ymax)
  local sx,sy=gridStep(xmax-xmin),gridStep(ymax-ymin)
  for x=math.ceil(xmin/sx)*sx,xmax,sx do local u=(x-xmin)/(xmax-xmin);line(plot,u,0,u,1,Color3.fromRGB(225,231,235),1);graphLabel(string.format('%.3g',x),u,math.clamp(1-(0-ymin)/(ymax-ymin),0,.95)) end
  for y=math.ceil(ymin/sy)*sy,ymax,sy do local v=1-(y-ymin)/(ymax-ymin);line(plot,0,v,1,v,Color3.fromRGB(225,231,235),1);graphLabel(string.format('%.3g',y),math.clamp((0-xmin)/(xmax-xmin),0,.88),v) end
  if xmin<=0 and xmax>=0 then local u=(0-xmin)/(xmax-xmin);line(plot,u,0,u,1,Color3.fromRGB(100,111,120),2) end
  if ymin<=0 and ymax>=0 then local v=1-(0-ymin)/(ymax-ymin);line(plot,0,v,1,v,Color3.fromRGB(100,111,120),2) end
  for i=1,3 do local f=compiled[i];if f then for _,s in ipairs(Graph.segments(f,xmin,xmax,ymin,ymax)) do if token~=version then return end;line(plot,s[1],s[2],s[3],s[4],colors[i],2) end end end
 end
 local function zoom(factor)
  local cx,cy=(xmin+xmax)/2,(ymin+ymax)/2;local hx=math.clamp((xmax-xmin)*factor/2,.005,10000);local hy=math.clamp((ymax-ymin)*factor/2,.005,10000)
  xmin,xmax,ymin,ymax=cx-hx,cx+hx,cy-hy,cy+hy;redraw()
 end
 local function pan(dx,dy) local x,y=(xmax-xmin)*dx,(ymax-ymin)*dy;xmin=xmin+x;xmax=xmax+x;ymin=ymin+y;ymax=ymax+y;redraw() end
 local graphButton=button('Graph','Graph',18,304,126,36,redraw)
 local reset=button('Reset','Reset view',154,304,130,36,function() xmin,xmax,ymin,ymax=-10,10,-10,10;redraw() end)
 local controls={
  button('ZoomIn','Zoom +',18,350,80,34,function() zoom(.6) end),button('ZoomOut','Zoom −',108,350,80,34,function() zoom(1/.6) end),
  button('PanLeft','←',198,350,38,34,function() pan(-.2,0) end),button('PanRight','→',246,350,38,34,function() pan(.2,0) end),
  button('PanUp','↑',198,392,38,34,function() pan(0,.2) end),button('PanDown','↓',246,392,38,34,function() pan(0,-.2) end),
 }
 local function evaluate()
  local value=tonumber(trace.Text);if not value or value~=value or math.abs(value)>1e6 then readout.Text='Enter a finite x value.';return end
  local rows={'At x = '..value}
  for i=1,3 do if compiled[i] then local y=compiled[i].value(value);table.insert(rows,'Line '..i..': '..(compiled[i].kind=='vertical' and 'vertical line' or y and string.format('%.7g',y) or 'undefined')) end end
  readout.Text=table.concat(rows,'\n')
 end
 local evaluateButton=button('Evaluate','Evaluate x',142,438,142,36,evaluate)
 local tableButton=button('Table','Table',18,392,80,34,function()
  redraw();local rows={}
  for x=-3,3 do local values={'x = '..x};for i=1,3 do if compiled[i] and compiled[i].kind~='vertical' then local y=compiled[i].value(x);table.insert(values,'line '..i..': '..(y and string.format('%.6g',y) or 'undefined')) end end;table.insert(rows,table.concat(values,'   ')) end
  showResults('Function values',rows)
 end)
 local crossingButton=button('Crossings','Roots / ∩',108,392,80,34,function()
  redraw();local rows={'Approximate numerical crossings in the current x window. Sampling can miss tangencies or closely spaced roots.'}
  for i=1,3 do if compiled[i] then
   for _,r in ipairs(Graph.crossings(compiled[i],nil,xmin,xmax)) do table.insert(rows,string.format('Line %d root: x ≈ %.6g',i,r.x)) end
   for j=i+1,3 do if compiled[j] then for _,r in ipairs(Graph.crossings(compiled[i],compiled[j],xmin,xmax)) do table.insert(rows,string.format('Lines %d / %d: (%.6g, %.6g)',i,j,r.x,r.y)) end end end
  end end
  if #rows==1 then table.insert(rows,'No crossings detected in this window.') end
  showResults('Roots and intersections',rows)
 end)
 local function layout()
  local size=unscaledSize(panel);local w,h=size.X,size.Y;local narrow=w<680
  help.Size=UDim2.fromOffset(math.max(200,w-36),40)
  if narrow then
   for i,input in ipairs(inputs) do input.Size=UDim2.new(1,-62,0,34);input.Position=UDim2.fromOffset(44,94+(i-1)*38);panel['Color'..i].Position=UDim2.fromOffset(18,94+(i-1)*38) end
   graphButton.Position=UDim2.fromOffset(18,212);graphButton.Size=UDim2.fromOffset(90,32)
   reset.Position=UDim2.fromOffset(116,212);reset.Size=UDim2.fromOffset(100,32)
   controls[1].Position=UDim2.fromOffset(224,212);controls[1].Size=UDim2.fromOffset(68,32)
   controls[2].Position=UDim2.fromOffset(300,212);controls[2].Size=UDim2.fromOffset(68,32)
   plot.Position=UDim2.fromOffset(18,258);plot.Size=UDim2.new(1,-36,1,-320)
   status.Visible=false;trace.Visible=false;evaluateButton.Visible=false;readout.Visible=false;tableButton.Visible=false;crossingButton.Visible=false
   for i=3,#controls do controls[i].Visible=false end
   coordinates.Position=UDim2.new(0,18,1,-52);coordinates.Size=UDim2.new(1,-36,0,40)
  else
   for i,input in ipairs(inputs) do input.Size=UDim2.fromOffset(240,40);input.Position=UDim2.fromOffset(44,96+(i-1)*50);panel['Color'..i].Position=UDim2.fromOffset(18,98+(i-1)*50) end
   graphButton.Position=UDim2.fromOffset(18,304);graphButton.Size=UDim2.fromOffset(126,36);reset.Position=UDim2.fromOffset(154,304);reset.Size=UDim2.fromOffset(130,36)
   controls[1].Position=UDim2.fromOffset(18,350);controls[1].Size=UDim2.fromOffset(80,34);controls[2].Position=UDim2.fromOffset(108,350);controls[2].Size=UDim2.fromOffset(80,34)
   plot.Position=UDim2.fromOffset(304,96);plot.Size=UDim2.new(1,-324,1,-148);coordinates.Position=UDim2.new(0,304,1,-43);coordinates.Size=UDim2.new(1,-324,0,30)
   status.Visible=true;trace.Visible=true;evaluateButton.Visible=true;readout.Visible=true;tableButton.Visible=true;crossingButton.Visible=true
   for i=3,#controls do controls[i].Visible=true end
  end
  if shade.Visible then task.defer(redraw) end
 end
 panel:GetPropertyChangedSignal('AbsoluteSize'):Connect(layout)
 local api={}
 function api.open() shade.Visible=true;layout();task.defer(redraw) end
 function api.close() shade.Visible=false end
 function api.reset() for _,box in ipairs(inputs) do box.Text='' end;compiled={};readout.Text='';if resultOverlay then resultOverlay:Destroy();resultOverlay=nil end;xmin,xmax,ymin,ymax=-10,10,-10,10;api.close() end
 function api.isOpen() return shade.Visible end
 function api.setExpressions(values)
  for i=1,3 do inputs[i].Text=type(values[i])=='string' and values[i]:sub(1,160) or '' end
  if shade.Visible then redraw() end
 end
 return api
end
return Calculator

