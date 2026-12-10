local Theme=require(script.Parent.JournalTheme)
local HudStyle=require(script.Parent.HudButtonStyle)
local View={}
local C={
 ink=Color3.fromHex('19372B'),muted=Color3.fromHex('496456'),forest=Color3.fromHex('42644F'),
 paper=Color3.fromHex('FFF5DF'),sage=Color3.fromHex('DDE9CF'),cream=Color3.fromHex('F5E7CC'),
 gold=Color3.fromHex('FFC277')
}
local stops={
 {title='Find your study tools',subtitle='Use the buttons on your screen to get around and pick what to study.',rows={
  {'Bag','Open your notebooks','Choose Reading & Writing or Math. Practice by subject, domain, or skill, and revisit saved questions in Review.'},
  {'Map','Find your way around','Open the campus map to locate the study halls, Exam Room, bookshop, and your study room.'},
  {'Atlas','See what you’ve practiced','Open Progress map from your backpack. The Learning Atlas shows your practice by subject and skill.'},
 }},
 {title='Explore the campus',subtitle='Choose a space that matches what you want to do next.',rows={
  {nil,'Central Archive','Start in the main hall. The globe opens the Learning Atlas.'},
  {nil,'Reading & Writing and Math halls','Find desks and study spaces for each subject. Your notebooks are also available from the Bag anywhere on campus.'},
  {nil,'Exam Room','Use the exam interface for timed practice, standalone modules, or a short placement check.'},
 }},
 {title='Make it your study space',subtitle='Build a study routine and personalize your room as you go.',rows={
  {'Shop','Scholar’s Bookshop','Earn Learner Credits by practicing. Use them for study supplies, plants, and room decor.'},
  {nil,'Your study room','Find your room upstairs or use the shortcut in the shop. The Decor button appears in your room so you can place owned items.'},
  {nil,'Study offline','Choose Bag → Export → Printable practice test to build an offline worksheet.'},
 }},
}
local function make(kind,parent,props)
 local o=Instance.new(kind)
 for k,v in pairs(props) do o[k]=v end
 o.Parent=parent
 return o
end
local function rect(parent,name,x,y,w,h,color)
 return make('Frame',parent,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
  BackgroundColor3=color or C.paper,BackgroundTransparency=color and 0 or 1,BorderSizePixel=0})
end
local function corner(parent,r)
 make('UICorner',parent,{CornerRadius=UDim.new(0,r)})
end
local function label(parent,name,value,x,y,w,h,size,bold,tint)
 return make('TextLabel',parent,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Text=value,
  TextSize=size,Font=bold and Enum.Font.BuilderSansBold or Enum.Font.BuilderSans,TextColor3=tint or C.ink,
  TextWrapped=true,BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center})
end
function View.new(parent,request,navigate,startPlacement)
 local root=make('TextButton',parent,{Name='WelcomeBackdrop',Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromHex('15271D'),
  BackgroundTransparency=.27,BorderSizePixel=0,Text='',AutoButtonColor=false,Active=true,Modal=true,Visible=false})
 local page=rect(root,'ScholarsStartPage',0,0,760,535)
 page.AnchorPoint=Vector2.new(.5,.5)
 page.Position=UDim2.fromScale(.5,.5)
 local scale=make('UIScale',page,{Scale=1})
 Theme.walnutPanel(page)
 local body=rect(page,'GuideContent',0,0,760,535)
 body.ZIndex=2
 local screen,stop,manual,busy,message='home',1,false,false,nil
 local serial=0
 local draw
 local function change(nextScreen)
  if busy then return end
  screen=nextScreen
  message=nil
  draw()
 end
 local function close()
  serial+=1
  busy=false
  root.Visible=false
 end
 local function finish(action,destination)
  if busy then return end
  busy=true;message='One moment…';draw()
  local ticket=serial
  task.spawn(function()
   local ok,result=pcall(request,{action=action})
   if ticket~=serial then return end
   if not ok or type(result)~='table' or result.status~='ok' then
    busy=false
    message=(type(result)=='table' and result.message) or 'Could not save your choice. Try again.'
    draw()
    return
   end
   if destination=='placement' then
    local succeeded,started,why=pcall(startPlacement)
    if ticket~=serial then return end
    if not succeeded or not started then
     busy=false
     message=why or 'Could not open the placement check. Try again.'
     draw()
     return
    end
    close()
   else
    close()
    if destination then navigate(destination) end
   end
  end)
 end
 local function button(name,copy,x,y,w,h,color,callback,container)
  local b=make('TextButton',container or body,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
   Text=copy,TextSize=17,Font=Enum.Font.BuilderSansBold,TextColor3=C.ink,TextWrapped=true,
   BackgroundColor3=color,BorderSizePixel=0,Active=not busy,Selectable=not busy,AutoButtonColor=not busy})
  corner(b,10)
  Theme.button(b)
  if not busy then b.Activated:Connect(callback) end
  return b
 end
 local function card(name,title,detail,x,y,w,highlight,callback)
  local b=button(name,'',x,y,w,78,highlight and C.sage or C.paper,callback)
  label(b,'Title',title,16,7,w-55,24,19,true)
  label(b,'Description',detail,16,31,w-58,39,15,false,C.muted)
  label(b,'Chevron','›',w-29,0,21,78,24,true,C.forest)
 end
 local function guideRow(w,y,icon,title,detail)
  local r=rect(body,'GuideRow',26,y,w,86,C.cream)
  corner(r,10)
  local x=15
  if icon=='Atlas' then
   Theme.icon(r,'Globe','AtlasPreview',UDim2.fromOffset(9,7),UDim2.fromOffset(65,65))
   x=83
  elseif icon then
   local sample=make('TextButton',r,{Name='HUDPreview',Position=UDim2.fromOffset(11,8),
    Size=UDim2.fromOffset(61,66),Active=false,Selectable=false,Interactable=false})
   HudStyle.apply(sample,icon)
   sample.Label.TextSize=13
   x=83
  end
  label(r,'Title',title,x,8,w-x-13,22,18,true)
  label(r,'Description',detail,x,30,w-x-15,47,15,false,C.muted)
 end
 draw=function()
  body:ClearAllChildren()
  local viewport=root.AbsoluteSize
  local narrow=viewport.X<660
  local width=narrow and 510 or 760
  local inner=width-52
  page.Size=UDim2.fromOffset(width,535)
  body.Size=page.Size
  scale.Scale=math.clamp(math.min((viewport.X-26)/(width+28),(viewport.Y-30)/563),.1,1)
  local title,subtitle
  if screen=='home' then
   title=manual and 'Getting started' or 'First time here?'
   subtitle='Welcome to the Learning District. Choose where you’d like to begin.'
  elseif screen=='sat' then
   title='What is the SAT?'
   subtitle='The SAT is a standardized test that some colleges consider in admissions.'
  elseif screen=='placement' then
   title='Find a starting point'
   subtitle='Try a short, untimed placement check in the Exam Room interface.'
  elseif screen=='tour' then
   title=stops[stop].title
   subtitle=stops[stop].subtitle
  else
   title='Start with one short practice set'
   subtitle='Pick a subject, then choose Recommended practice in its notebook. The Learning Atlas will show which skills you’ve practiced.'
  end
  if screen=='tour' then label(body,'TourProgress','QUICK TOUR  ·  '..stop..' OF '..#stops,26,15,inner,23,13,true,C.forest) end
  label(body,'Title',title,26,screen=='tour' and 42 or 24,inner,50,narrow and 28 or 34,true)
  label(body,'Description',subtitle,26,screen=='tour' and 93 or 77,inner,48,17,false,C.muted)
  if screen=='home' then
   card('Tour','Take the quick tour','See what the buttons do, where to go, and what to try first.',26,137,inner,true,function() stop=1;change('tour') end)
   card('AboutSAT','What is the SAT?','Get a short overview of what the test covers.',26,225,inner,false,function() change('sat') end)
   card('Placement','Take a short placement check','Try 8 questions across both subjects and get a suggested starting point.',26,313,inner,false,function() change('placement') end)
   button('Dismiss','Skip for now',26,469,145,42,C.cream,function() finish('dismissGuide') end)
  elseif screen=='sat' then
   guideRow(inner,139,nil,'Reading & Writing','Work with short texts and questions about evidence, word choice, and how sentences fit together.')
   guideRow(inner,234,nil,'Math','Solve questions in algebra, advanced math, data analysis, geometry, and trigonometry.')
   label(body,'IndependentPractice','This campus offers independent practice with its own question bank.',26,340,inner,51,16,false,C.muted)
   button('Back','Back',26,469,100,42,C.cream,function() change('home') end)
   button('GoToTour','Take the quick tour',width-216,469,190,42,C.gold,function() stop=1;change('tour') end)
  elseif screen=='placement' then
   guideRow(inner,146,nil,'8 questions · Untimed','Answer 4 Reading & Writing and 4 Math questions. Use Next, Back, and the question menu to move through the check.')
   guideRow(inner,241,nil,'A suggestion for what to practice','You’ll get a breakdown by subject and a next step when your answers show a clear starting point. The check does not predict an SAT score.')
   label(body,'PlacementHelp','The question menu lets you exit the check and return here.',26,341,inner,45,16,false,C.muted)
   button('Back','Back',26,469,100,42,C.cream,function() change('home') end)
   button('StartPlacement','Start placement check',width-241,469,215,42,C.gold,function() finish('finishGuide','placement') end)
  elseif screen=='tour' then
   for i,row in ipairs(stops[stop].rows) do guideRow(inner,148+(i-1)*94,row[1],row[2],row[3]) end
   button('Back','Back',26,469,100,42,C.cream,function()
    if stop==1 then change('home') else stop-=1;draw() end
   end)
   button('Next',stop==#stops and 'What should I do first?' or 'Next',width-241,469,215,42,C.gold,function()
    if stop==#stops then change('first') else stop+=1;draw() end
   end)
  else
   card('OpenReading','Open Reading & Writing','Start with a short recommended set across Reading & Writing skills.',26,146,inner,true,function() finish('finishGuide',{kind='notebook',subject='RW'}) end)
   card('OpenMath','Open Math','Start with a short recommended set across Math skills.',26,234,inner,false,function() finish('finishGuide',{kind='notebook',subject='M'}) end)
   button('OpenMap','Open campus map',26,331,inner,44,C.paper,function() finish('finishGuide',{kind='map'}) end)
   button('Back','Back',26,469,100,42,C.cream,function() change('tour') end)
   button('Finish','Done',width-148,469,122,42,C.gold,function() finish('finishGuide') end)
  end
  if message then label(body,'Status',message,26,419,inner,40,15,true,C.muted) end
 end
 root:GetPropertyChangedSignal('AbsoluteSize'):Connect(function() if root.Visible then draw() end end)
 return {
  open=function(_,isManual)
   serial+=1
   manual=isManual
   screen='home'
   stop=1
   busy=false
   message=nil
   root.Visible=true
   draw()
  end,
  close=close,
 }
end
return View
