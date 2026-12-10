local Theme=require(script.Parent.JournalTheme)
local Art=require(script.Parent.WorksheetArt)
local Wizard={}
local Palette={
 ink=Color3.fromHex('18382C'), muted=Color3.fromHex('4D6657'), cream=Color3.fromHex('FAEBCF'),
 paper=Color3.fromHex('FFF6E1'), edge=Color3.fromHex('B79A74'), sage=Color3.fromHex('DFE9CF'),
 green=Color3.fromHex('47624A'), gold=Color3.fromHex('FFC16B'), light=Color3.fromHex('FFF8E9'),
}
local goals={
 {id='recommended',title='Recommended for Me',detail='Practice the skills that need the most attention, based on your recent performance.'},
 {id='custom',title='Choose My Subjects',detail='Select Reading & Writing, Math, or individual skills to build a custom test.'},
 {id='section',title='Practice a Full Section',detail='Create a section-length practice set for Reading & Writing, Math, or both.'},
}
local keyChoices={{'Explained','With explanations'},{'Answers','Answers only'},{'Omit','No answer key'}}
local keyNames={Explained='With explanations',Answers='Answers only',Omit='No answer key'}

local function make(kind,parent,props)
 local ui=Instance.new(kind)
 for name,value in pairs(props) do ui[name]=value end
 ui.Parent=parent
 return ui
end
local function corner(parent,radius)
 make('UICorner',parent,{CornerRadius=UDim.new(0,radius)})
end
local function line(parent,x,y,width)
 return make('Frame',parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(width,1),
  BackgroundColor3=Palette.edge,BackgroundTransparency=.55,BorderSizePixel=0})
end
local function frame(parent,name,x,y,w,h,tint)
 return make('Frame',parent,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
  BackgroundColor3=tint or Palette.paper,BackgroundTransparency=tint and 0 or 1,BorderSizePixel=0})
end
local function text(parent,name,copy,x,y,w,h,size,bold)
 return make('TextLabel',parent,{Name=name,Text=copy,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
  BackgroundTransparency=1,TextColor3=Palette.ink,TextSize=size,
  Font=bold and Enum.Font.BuilderSansBold or Enum.Font.BuilderSans,TextWrapped=true,
  TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center})
end
local function button(parent,name,copy,x,y,w,h,style,activate)
 local tint=style=='primary' and Palette.gold or style=='selected' and Palette.sage
  or style=='disabled' and Palette.cream or Palette.paper
 local b=make('TextButton',parent,{Name=name,Text=copy,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),
  BackgroundColor3=tint,BorderSizePixel=0,TextColor3=style=='disabled' and Palette.muted or Palette.ink,
  Font=Enum.Font.BuilderSansBold,TextSize=16,TextWrapped=true,AutoButtonColor=style~='disabled',Active=style~='disabled',
  Selectable=style~='disabled'})
 corner(b,9)
 make('UIStroke',b,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Thickness=1,Color=Palette.edge,Transparency=.18})
 if style~='disabled' then
  make('UIGradient',b,{Rotation=90,Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHex('EAE1CF'))})
  b.Activated:Connect(activate)
 end
 return b
end
local function heading(parent,copy,x,y,w)
 return text(parent,'Heading',copy,x,y,w,45,30,true)
end

local function goalIcon(parent,id)
 local canvas=frame(parent,'Icon',17,26,42,45)
 local brass=Color3.fromHex('AD7839')
 local function shape(x,y,w,h,tint,radius)
  local part=frame(canvas,'Detail',x,y,w,h,tint)
  corner(part,radius or 2)
  return part
 end
 if id=='recommended' then
  shape(13,3,11,34,brass,5)
  shape(2,15,33,10,brass,5)
  shape(10,10,17,17,Color3.fromHex('FFD690'),3).Rotation=45
  shape(35,0,6,13,brass,3)
  shape(31,4,14,5,brass,2)
 elseif id=='custom' then
  shape(1,7,39,30,Palette.green,5)
  for _,x in {4,21} do
   shape(x,5,16,28,Palette.light,3)
   for _,y in {13,18,23} do shape(x+3,y,10,1,brass,0) end
  end
 else
  shape(6,5,30,36,brass,5)
  shape(9,9,24,28,Palette.light,3)
  shape(15,3,13,8,Palette.green,3)
  for _,y in {15,22,29} do
   shape(12,y,4,4,Palette.green,1)
   shape(19,y+1,9,2,brass,1)
  end
 end
end

function Wizard.new(shade,remote,onExit)
 local root=make('Frame',shade,{Name='WorksheetWizard',Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),
  Size=UDim2.fromOffset(930,620),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=31,Visible=false,Active=true})
 local scale=make('UIScale',root,{Scale=1})
 Theme.walnutPanel(root)
 local stage=frame(root,'Stage',0,0,930,620)
 stage.ZIndex=2
 local views={}
 local width=930
 local compact=false
 local step,goal,options,byId,selected,sectionSelection,expanded,manual,amount,key,result,busy,message
 local scroll,serial
 serial=0
 local render

 local function totals()
  local ids,n={},0
  local subjects={}
  for id in pairs(selected) do
   local row=byId[id]
   table.insert(ids,id)
   n+=row.count
   subjects[row.subject]=true
  end
  table.sort(ids)
  return ids,math.min(n,options.countLimit),subjects
 end
 local function sections()
  local ids,count={},0
  for _,row in ipairs(options.catalog) do
   if sectionSelection[row.id] then table.insert(ids,row.id);count+=row.sectionCount end
  end
  return ids,count
 end
 local function styleArt()
  for index,view in pairs(views) do view.Visible=index==step end
  local view=views[step]
  if not view then
   view=make('ViewportFrame',root,{Name='StudyMiniature'..step,BackgroundTransparency=1,ImageTransparency=0,ZIndex=1,
    Ambient=Color3.fromHex('B2A9A0'),LightColor=Color3.fromHex('FFF1D4'),LightDirection=Vector3.new(-1,-2,-2)})
   views[step]=view
   Art.mount(view,step)
  end
  view.Position=compact and UDim2.fromOffset(width-124,64) or UDim2.fromOffset(18,161)
  view.Size=compact and UDim2.fromOffset(98,69) or UDim2.fromOffset(260,337)
 end
 local function buildProgress()
  for i,name in ipairs({'Choose','Customize','Export'}) do
   local x=width/2-173+(i-1)*119
   local chip=frame(stage,'Step'..i,x,25,26,26,i<=step and Palette.green or Palette.cream)
   corner(chip,13)
   local number=text(chip,'Number',i<step and '✓' or tostring(i),0,0,26,26,14,true)
   number.TextXAlignment=Enum.TextXAlignment.Center
   if i<=step then number.TextColor3=Palette.light end
   text(stage,'StepName',name,x+33,25,86,26,14,i==step)
   if i<3 then line(stage,x+(i==2 and 102 or 83),38,i==2 and 14 or 33) end
  end
 end
 local function setStep(nextStep)
  step=nextStep
  message=nil
  result=nil
  render(false)
 end
 local function leave()
  serial+=1
  root.Visible=false
  onExit()
 end
 local function fetch()
  local ticket=serial
  message='Loading printable topics…'
  render(false)
  task.spawn(function()
   local ok,response=pcall(function() return remote:InvokeServer({action='options'}) end)
   if ticket~=serial or not root.Visible then return end
   if ok and type(response)=='table' and response.status=='ok' then
    options=response
    byId={}
    for _,subject in ipairs(response.catalog) do
     for _,domain in ipairs(subject.domains) do
      for _,skill in ipairs(domain.skills) do byId[skill.id]=skill end
     end
    end
    message=nil
   else
    message=(ok and type(response)=='table' and response.message) or 'Could not load printable topics. Try again.'
   end
   render(false)
  end)
 end
 local function chooseGoal(option)
  goal=option
  selected={}
  sectionSelection={}
  expanded={}
  manual=option.id=='custom' or #options.recommendations==0
  amount=nil
  key='Explained'
  if option.id=='recommended' then
   for _,entry in ipairs(options.recommendations) do selected[entry.id]=true end
  end
  setStep(2)
 end
 local function makeList(x,w)
  scroll=make('ScrollingFrame',stage,{Name='TopicList',Position=UDim2.fromOffset(x,180),Size=UDim2.fromOffset(w,345),
   BackgroundTransparency=1,BorderSizePixel=0,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),
   ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarThickness=5,ScrollBarImageColor3=Palette.edge,
   Selectable=false})
  make('UIPadding',scroll,{PaddingLeft=UDim.new(0,2),PaddingRight=UDim.new(0,9),PaddingTop=UDim.new(0,2),PaddingBottom=UDim.new(0,4)})
  make('UIListLayout',scroll,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,7)})
  local order=0
  return function(name,height)
   order+=1
   return make('Frame',scroll,{Name=name,LayoutOrder=order,Size=UDim2.new(1,-2,0,height),BackgroundTransparency=1})
  end,w-13
 end
 local function toggle(id)
  selected[id]=not selected[id] or nil
  render(true)
 end
 local function customize(x,w)
  local recommendations=goal.id=='recommended' and options.recommendations or {}
  local subtitle='Select a whole subject or expand it to choose specific skills.'
  if goal.id=='section' then
   subtitle='Choose one or both subjects. Each uses the available printable question bank.'
  elseif goal.id=='recommended' then
   subtitle=#recommendations>0 and 'These skills are ranked from your practice history. You can edit the selection.'
    or 'Keep practicing to unlock personalized recommendations. For now, choose the skills you’d like to work on.'
  end
  heading(stage,'Customize Your Practice',x,66,compact and w-100 or w)
  text(stage,'Mode',goal.title,x,109,w,22,15,true).TextColor3=Palette.green
  text(stage,'Description',subtitle,x,133,w,40,16,false)
  local row,rowWidth=makeList(x,w)
  if goal.id=='section' then
   for _,subject in ipairs(options.catalog) do
    local holder=row('Section_'..subject.id,95)
    local available=subject.sectionCount>0
    local card=button(holder,'SelectSection','',0,0,rowWidth,94,not available and 'disabled' or sectionSelection[subject.id] and 'selected' or 'normal',function()
     sectionSelection[subject.id]=not sectionSelection[subject.id] or nil
     render(true)
    end)
    text(card,'Subject',(sectionSelection[subject.id] and '☑  ' or '□  ')..subject.name,15,6,rowWidth-30,31,20,true)
    local detail
    if subject.fullLength then detail=subject.sectionCount..' questions · Two untimed practice modules · '..subject.coveredDomains..' domains'
    elseif available then detail=subject.sectionCount..' questions · Shorter section-focused set · '..subject.coveredDomains..' of '..subject.domainCount..' domains available'
    else detail='No printable questions are available for this section.' end
    text(card,'Coverage',detail,16,39,rowWidth-32,43,15,false)
   end
   local note=row('SectionFormat',48)
   text(note,'CoverageNote','Built from the game’s question bank for offline practice.',4,0,rowWidth-8,48,15,false).TextColor3=Palette.muted
   return
  end
  for _,entry in ipairs(recommendations) do
   local skill=byId[entry.id]
   local holder=row('Recommendation_'..skill.id,75)
   local card=button(holder,'ToggleSkill','',0,0,rowWidth,74,selected[skill.id] and 'selected' or 'normal',function() toggle(skill.id) end)
   text(card,'Check',selected[skill.id] and '☑' or '□',13,8,26,25,22,true).TextColor3=Palette.green
   text(card,'SkillName',skill.name,46,5,rowWidth-178,31,compact and 14 or 16,true)
   local subject=skill.subject=='RW' and 'Reading & Writing' or 'Math'
   text(card,'Priority',entry.priority, rowWidth-125,6,113,24,13,true).TextColor3=Palette.green
   text(card,'Reason',subject..' · '..entry.reason,46,33,rowWidth-57,36,14,false)
  end
  if #recommendations>0 then
   local holder=row('EditSkills',37)
   button(holder,'ToggleSkillPicker',manual and 'Hide skill picker' or '+  Add or remove skills',0,0,rowWidth,36,'normal',function()
    manual=not manual
    render(true)
   end)
  end
  if not manual then return end
  for _,subject in ipairs(options.catalog) do
   if subject.count>0 then
    local ids={}
    local n=0
    for _,domain in ipairs(subject.domains) do
     for _,skill in ipairs(domain.skills) do
      table.insert(ids,skill.id)
      if selected[skill.id] then n+=1 end
     end
    end
    local holder=row('Subject_'..subject.id,47)
    button(holder,'ToggleSubject',(expanded[subject.id] and '-  ' or '+  ')..subject.name..'  ·  '..n..' of '..#ids,
     0,0,rowWidth-126,45,n>0 and 'selected' or 'normal',function()
      expanded[subject.id]=not expanded[subject.id]
      render(true)
     end)
    local all=n==#ids
    button(holder,'SelectSubject',all and 'Clear subject' or 'Select subject',rowWidth-119,0,119,45,all and 'selected' or 'normal',function()
     for _,id in ipairs(ids) do selected[id]=not all or nil end
     render(true)
    end)
    if expanded[subject.id] then
     for _,domain in ipairs(subject.domains) do
      local headingRow=row('Domain_'..domain.id,23)
      text(headingRow,'DomainName',domain.name,13,0,rowWidth-20,23,14,true).TextColor3=Palette.green
      for _,skill in ipairs(domain.skills) do
       local skillRow=row('Skill_'..skill.id,38)
       local copy=(selected[skill.id] and '☑  ' or '□  ')..skill.name
       local control=button(skillRow,'ToggleSkill',copy,11,0,rowWidth-12,37,selected[skill.id] and 'selected' or 'normal',function() toggle(skill.id) end)
       control.TextXAlignment=Enum.TextXAlignment.Left
       make('UIPadding',control,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,8)})
      end
     end
    end
   end
  end
 end

 local function summaryRow(parent,name,value,y,w)
  text(parent,'Label',name,15,y,98,37,15,true)
  local detail=text(parent,'Value',value,114,y,w-129,37,15,false)
  detail.TextXAlignment=Enum.TextXAlignment.Right
 end
 local function create()
  if busy then return end
  local payload={action='create',mode=goal.id,key=key}
  if goal.id=='section' then payload.sections=sections() else payload.skills=totals();payload.count=amount end
  busy=true
  message='Preparing your printable test…'
  render(false)
  local ticket=serial
  task.spawn(function()
   local ok,response=pcall(function() return remote:InvokeServer(payload) end)
   if ticket~=serial or not root.Visible then return end
   busy=false
   if ok and type(response)=='table' and response.status=='ok' and type(response.address)=='string' then
    result=response
    message=nil
   else
    message=(ok and type(response)=='table' and response.message) or 'Could not create the worksheet. Please retry.'
   end
   render(false)
  end)
 end

 local function review(x,w)
  heading(stage,result and 'Your Practice Test Is Ready' or 'Create & Print Your Test',x,66,compact and w-100 or w)
  text(stage,'Mode',goal.title,x,109,w,22,15,true).TextColor3=Palette.green
  if result then
   text(stage,'PrintGuide',result.questionCount..' questions ready. Copy the address, paste it into a browser tab, then choose Print / Save PDF.',x,143,w,54,17,false)
   local address=make('TextBox',stage,{Name='WorksheetAddress',Position=UDim2.fromOffset(x,231),Size=UDim2.fromOffset(w,49),
    BackgroundColor3=Palette.cream,BorderSizePixel=0,Text='',ClearTextOnFocus=false,TextEditable=false,MultiLine=false,
    TextWrapped=false,TextColor3=Palette.ink,Font=Enum.Font.BuilderSans,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,ClipsDescendants=true})
   corner(address,9)
   make('UIPadding',address,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
   address.Text=result.address
   if address.Text~=result.address then
    address.Text=''
    text(stage,'AddressError','This device could not display the whole address. Try a shorter test or choose Answers only.',x,454,w,69,16,true)
   else
    text(stage,'CopyGuide','Use Cmd/Ctrl+C or your device’s Copy command after selecting the address.',x,290,w,47,15,false)
    button(stage,'SelectAddress','Select address',width-206,555,180,44,'primary',function()
     address:CaptureFocus()
     address.CursorPosition=#address.Text+1
     address.SelectionStart=1
    end)
   end
   return
  end
  text(stage,'Description','Review your settings before creating the printable test.',x,134,w,36,16,false)
  local content,count
  local minimum,maximum
  if goal.id=='section' then
   local ids
   ids,count=sections()
   local parts={}
   for _,subject in ipairs(options.catalog) do
    if table.find(ids,subject.id) then
     table.insert(parts,(subject.id=='RW' and 'R&W ' or 'Math ')..subject.sectionCount)
    end
   end
   content=table.concat(parts,' + ')
  else
   local ids,subjects
   ids,maximum,subjects=totals()
   minimum=#ids
   local description=subjects.RW and subjects.M and 'R&W + Math' or subjects.RW and 'R&W' or 'Math'
   content=#ids..(#ids==1 and ' skill · ' or ' skills · ')..description
   if not amount or amount<minimum or amount>maximum then amount=math.clamp(30,minimum,maximum) end
   count=amount
  end
  local summaryWidth=compact and w or w-153
  if not compact then
   local preview=frame(stage,'PrintPreview',x+summaryWidth+12,184,141,156,Palette.cream)
   corner(preview,11)
   make('UIStroke',preview,{Color=Palette.edge,Transparency=.36,Thickness=1})
   local caption=text(preview,'Caption','Print layout',10,5,121,24,14,true)
   caption.TextXAlignment=Enum.TextXAlignment.Center
   local sheet=make('ViewportFrame',preview,{Position=UDim2.fromOffset(6,27),Size=UDim2.fromOffset(129,122),
    BackgroundTransparency=1,Ambient=Color3.fromHex('D8D2C7'),LightColor=Color3.fromHex('FFFAEB'),
    LightDirection=Vector3.new(-1,-2,-2)})
   Art.mount(sheet,4)
  end
  local summary=frame(stage,'Summary',x,184,summaryWidth,156,Palette.cream)
  corner(summary,11)
  make('UIStroke',summary,{Color=Palette.edge,Transparency=.36,Thickness=1})
  text(summary,'SummaryTitle','Test summary',15,6,summaryWidth-30,33,21,true)
  summaryRow(summary,'Content',content,43,summaryWidth)
  line(summary,15,80,summaryWidth-30)
  summaryRow(summary,'Questions',tostring(count),81,summaryWidth)
  line(summary,15,116,summaryWidth-30)
  summaryRow(summary,'Answer key',keyNames[key],117,summaryWidth)
  if goal.id~='section' then
   text(stage,'CountLabel','Number of questions',x,352,w,21,16,true)
   local counts={}
   for _,n in ipairs({5,10,20,30,40,50}) do if n>=minimum and n<=maximum then table.insert(counts,n) end end
   if not table.find(counts,amount) then table.insert(counts,amount) end
   if not table.find(counts,maximum) then table.insert(counts,maximum) end
   table.sort(counts)
   local cell=math.floor(w/#counts)
   for i,n in ipairs(counts) do
    button(stage,'Count'..n,tostring(n),x+(i-1)*cell,378,cell-6,38,n==amount and 'selected' or 'normal',function() if not busy then amount=n;render(false) end end)
   end
  else
   text(stage,'LengthNote','Question totals follow the selected section lengths.',x,355,w,38,15,false).TextColor3=Palette.muted
  end
  text(stage,'KeyLabel','Answer key',x,430,w,25,16,true)
  local cell=math.floor(w/3)
  for i,choice in ipairs(keyChoices) do
   button(stage,'Key'..choice[1],choice[2],x+(i-1)*cell,460,cell-6,40,key==choice[1] and 'selected' or 'normal',function()
    if not busy then key=choice[1];render(false) end
   end)
  end
  button(stage,'CreatePDF',busy and 'Creating…' or 'Create PDF',width-206,555,180,44,busy and 'disabled' or 'primary',create)
 end

 render=function(keepScroll)
  local position=keepScroll and scroll and scroll.CanvasPosition
  scroll=nil
  stage:ClearAllChildren()
  styleArt()
  buildProgress()
  local x=compact and 26 or 277
  local w=width-x-26
  if step==1 then
   heading(stage,'Printable Practice Test',x,66,compact and w-100 or w)
   text(stage,'Description','Create a PDF practice test to study offline.',x,112,compact and w-105 or w,31,17,false)
   for i,option in ipairs(goals) do
    local card=button(stage,'Goal_'..option.id,'',x,174+(i-1)*111,w,98,
     not options and 'disabled' or i==1 and 'selected' or 'normal',function() chooseGoal(option) end)
    goalIcon(card,option.id)
    text(card,'Title',option.title,78,10,w-121,36,21,true)
    text(card,'Description',option.detail,78,46,w-119,44,15,false)
    text(card,'Next','›',w-30,14,20,66,28,true)
   end
   button(stage,'Close','‹  Export options',26,555,157,44,'normal',leave)
   if not options and message and message~='Loading printable topics…' then
    button(stage,'Retry','Retry',width-143,555,117,44,'primary',fetch)
   end
  elseif step==2 then
   customize(x,w)
   local ids=goal.id=='section' and sections() or totals()
   local units=goal.id=='section' and (#ids==1 and ' section' or ' sections') or (#ids==1 and ' skill' or ' skills')
   text(stage,'SelectionCount',#ids..units..' selected',x,552,w-195,47,16,true)
   button(stage,'Back','‹  Back',26,555,96,44,'normal',function() setStep(1) end)
   button(stage,'Continue','Continue  ›',width-183,555,157,44,#ids>0 and 'primary' or 'disabled',function() setStep(3) end)
  else
   review(x,w)
   button(stage,'Back',result and '‹  Settings' or '‹  Back',26,555,109,44,busy and 'disabled' or 'normal',function()
    if result then setStep(3) else setStep(2) end
   end)
  end
  if message then
   text(stage,'Status',message,x,507,w,43,15,true).TextColor3=Palette.muted
  end
  if position and scroll then
   local list=scroll
   task.defer(function()
    if scroll==list and list.Parent then list.CanvasPosition=position end
   end)
  end
 end

 local function fit()
  local size=shade.AbsoluteSize
  local nextCompact=size.X<750
  local changed=compact~=nextCompact
  compact=nextCompact
  width=compact and 512 or 930
  root.Size=UDim2.fromOffset(width,620)
  stage.Size=root.Size
  scale.Scale=math.clamp(math.min((size.X-38)/(width+28),(size.Y-32)/648),.1,1)
  if changed and root.Visible then render(true) end
 end
 shade:GetPropertyChangedSignal('AbsoluteSize'):Connect(fit)
 shade:GetPropertyChangedSignal('Visible'):Connect(function()
  if not shade.Visible and root.Visible then serial+=1;root.Visible=false end
 end)
 return function()
  serial+=1
  step=1
  options=nil
  busy=false
  result=nil
  fit()
  root.Visible=true
  fetch()
 end
end

return Wizard
