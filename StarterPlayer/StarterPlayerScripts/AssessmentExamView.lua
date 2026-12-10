-- Familiar digital-test presentation; our own questions and practice sessions
local View={}
local C={white=Color3.new(1,1,1),ink=Color3.fromRGB(23,23,23),gray=Color3.fromRGB(239,240,242),line=Color3.fromRGB(172,176,183),blue=Color3.fromRGB(0,117,187),selected=Color3.fromRGB(236,247,255)}
local function make(kind,parent,p) local o=Instance.new(kind);for k,v in pairs(p) do o[k]=v end;o.Parent=parent;return o end
local function label(p,n,t,pos,size,fontSize,font)
 return make('TextLabel',p,{Name=n,Text=t,Position=pos,Size=size,TextSize=fontSize or 20,Font=font or Enum.Font.BuilderSans,BackgroundTransparency=1,TextColor3=C.ink,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
end
local function button(p,n,t,pos,size,blue)
 local b=make('TextButton',p,{Name=n,Text=t,Position=pos,Size=size,TextSize=18,Font=Enum.Font.BuilderSansBold,TextColor3=blue and C.white or C.ink,BackgroundColor3=blue and C.blue or C.white,BorderSizePixel=0,TextWrapped=true})
 make('UICorner',b,{CornerRadius=UDim.new(0,18)});make('UIStroke',b,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=blue and C.blue or C.line,Thickness=1});return b
end
local function scroll(p,n,pos,size)
 local f=make('ScrollingFrame',p,{Name=n,Position=pos,Size=size,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
 make('UIListLayout',f,{Padding=UDim.new(0,16),SortOrder=Enum.SortOrder.LayoutOrder});return f
end
local function dash(p,y)
 for i=0,79 do make('Frame',p,{Position=UDim2.new(i/80,0,y,0),Size=UDim2.new(.009,0,0,2),BorderSizePixel=0,BackgroundColor3=C.ink}) end
end
function View.new(parent,callbacks,figure,parseNumber)
 local root=make('Frame',parent,{Name='ExamWorkspace',Size=UDim2.fromScale(1,1),BackgroundColor3=C.white,BorderSizePixel=0,Visible=false})
 local header=make('Frame',root,{Name='Header',Size=UDim2.new(1,0,0,106),BackgroundColor3=C.white,BorderSizePixel=0})
 local title=label(header,'SectionTitle','',UDim2.fromOffset(28,18),UDim2.new(.38,-28,0,45),22,Enum.Font.BuilderSansBold)
 local directions=button(header,'Directions','Directions ⌄',UDim2.fromOffset(28,67),UDim2.fromOffset(140,28));directions.UIStroke.Transparency=1;directions.TextSize=17
 local timer=label(header,'Timer','',UDim2.new(.5,-65,0,15),UDim2.fromOffset(130,30),24,Enum.Font.BuilderSansBold);timer.TextXAlignment=Enum.TextXAlignment.Center
 local hide=button(header,'HideTimer','Hide',UDim2.new(.5,-40,0,52),UDim2.fromOffset(80,27));hide.TextSize=16
 local annotate=button(header,'Annotate','Annotate',UDim2.new(1,-204,0,22),UDim2.fromOffset(102,44));annotate.UIStroke.Transparency=1;annotate.TextSize=16
 local more=button(header,'More','More ⋮',UDim2.new(1,-92,0,22),UDim2.fromOffset(70,44));more.UIStroke.Transparency=1;more.TextSize=16
 dash(header,1)
 local footer=make('Frame',root,{Name='Footer',Position=UDim2.new(0,0,1,-76),Size=UDim2.new(1,0,0,76),BackgroundColor3=C.white,BorderSizePixel=0});dash(footer,0)
 local name=label(footer,'LearnerName',callbacks.name or 'Learner',UDim2.fromOffset(26,17),UDim2.new(.3,-26,0,24),18,Enum.Font.BuilderSansBold)
 label(footer,'PracticeLabel','SAT-style practice',UDim2.fromOffset(26,43),UDim2.new(.3,-26,0,22),13)
 local menu=button(footer,'QuestionMenu','',UDim2.new(.5,-104,0,18),UDim2.fromOffset(208,38));menu.BackgroundColor3=C.ink;menu.TextColor3=C.white;menu.UIStroke.Color=C.ink;menu.TextSize=17
 local back=button(footer,'Back','Back',UDim2.new(1,-230,0,17),UDim2.fromOffset(100,40),true)
 local nextButton=button(footer,'Next','Next',UDim2.new(1,-118,0,17),UDim2.fromOffset(94,40),true)
 local body=make('Frame',root,{Name='QuestionBody',Position=UDim2.fromOffset(0,108),Size=UDim2.new(1,0,1,-185),BackgroundTransparency=1})
 local passage=scroll(body,'Passage',UDim2.fromOffset(36,34),UDim2.new(.5,-66,1,-58))
 local divider=make('Frame',body,{Name='Divider',Position=UDim2.fromScale(.5,.025),Size=UDim2.new(0,2,.95,0),BackgroundColor3=C.line,BorderSizePixel=0})
 local question=scroll(body,'Question',UDim2.new(.5,32,0,28),UDim2.new(.5,-68,1,-50))
 local notice=label(root,'SaveStatus','',UDim2.new(.5,-150,1,-101),UDim2.fromOffset(300,22),13);notice.TextXAlignment=Enum.TextXAlignment.Center
 local graph=require(script.Parent.GraphingCalculator).new(parent)
 local current,hidden,eliminationMode,fontSize=nil,false,false,23
 local optionButtons={};local marks={};local notes={};local modal
 local api={Root=root}
 local function closeModal() if modal then modal:Destroy();modal=nil end end
 local function popup(heading)
  closeModal()
  modal=make('Frame',root,{Name='DialogShade',Size=UDim2.fromScale(1,1),BackgroundColor3=C.ink,BackgroundTransparency=.4,Active=true,ZIndex=10})
  local box=make('Frame',modal,{Name='Dialog',Position=UDim2.fromScale(.5,.5),AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromScale(.86,.8),BackgroundColor3=C.white,BorderSizePixel=0,ZIndex=11})
  make('UISizeConstraint',box,{MaxSize=Vector2.new(720,670)});make('UICorner',box,{CornerRadius=UDim.new(0,12)})
  label(box,'DialogTitle',heading,UDim2.fromOffset(24,20),UDim2.new(1,-132,0,40),23,Enum.Font.BuilderSansBold).ZIndex=12
  local close=button(box,'CloseDialog','Close',UDim2.new(1,-100,0,16),UDim2.fromOffset(80,34));close.ZIndex=12;close.Activated:Connect(closeModal)
  local content=scroll(box,'DialogContent',UDim2.fromOffset(24,76),UDim2.new(1,-48,1,-100));content.ZIndex=12
  return content
 end
 local function popupText(content,text,order)
  local t=label(content,'Text',text,UDim2.new(),UDim2.new(1,-8,0,0),18);t.AutomaticSize=Enum.AutomaticSize.Y;t.LayoutOrder=order or 1;t.ZIndex=13;return t
 end
 local function popupButton(content,name,text,order,fn)
  local b=button(content,name,text,UDim2.new(),UDim2.new(1,-8,0,44));b.LayoutOrder=order;b.ZIndex=13;b.Activated:Connect(fn);return b
 end
 function api.message(text) notice.Text=text or '' end
 function api.show(value) root.Visible=value;if not value then closeModal();graph.close() end end
 function api.reset() current=nil;hidden=false;marks={};notes={};closeModal();graph.reset() end
 function api.tick(seconds)
  if current and (current.format=='transfer' or current.format=='placement') then timer.Text='Untimed';timer.TextColor3=C.ink;hide.Visible=false;return end
  if seconds<=300 then hidden=false end
  timer.Text=hidden and 'Time hidden' or string.format('%d:%02d',math.floor(seconds/60),seconds%60)
  timer.TextColor3=seconds<=60 and Color3.fromRGB(167,36,30) or C.ink
  hide.Text=hidden and 'Show' or 'Hide';hide.Visible=seconds>300
 end
 local function contentText(parent,text,order)
  local t=label(parent,'ContentText',text,UDim2.new(),UDim2.new(1,-8,0,0),fontSize,Enum.Font.BuilderSans);t.AutomaticSize=Enum.AutomaticSize.Y;t.LayoutOrder=order;return t
 end
 local function layout()
  local narrow=root.AbsoluteSize.X<760
  title.TextSize=narrow and 17 or 22;title.Size=UDim2.new(.38,-28,0,45)
  name.Visible=not narrow
  if narrow then
   passage.Position=UDim2.fromOffset(20,16);passage.Size=UDim2.new(1,-40,.37,-20)
   divider.Position=UDim2.fromScale(.03,.38);divider.Size=UDim2.new(.94,0,0,1)
   question.Position=UDim2.new(0,20,.4,8);question.Size=UDim2.new(1,-40,.6,-22)
   menu.Position=UDim2.fromOffset(12,18);menu.Size=UDim2.new(.48,-12,0,38)
   back.Position=UDim2.new(.5,4,0,17);back.Size=UDim2.new(.24,-8,0,40)
   nextButton.Position=UDim2.new(.75,0,0,17);nextButton.Size=UDim2.new(.25,-12,0,40)
   annotate.Position=UDim2.new(1,-136,0,20);annotate.Size=UDim2.fromOffset(72,44);annotate.TextSize=13
   more.Position=UDim2.new(1,-62,0,20);more.Size=UDim2.fromOffset(52,44);more.TextSize=13
  else
   passage.Position=UDim2.fromOffset(36,34);passage.Size=UDim2.new(.5,-66,1,-58)
   divider.Position=UDim2.fromScale(.5,.025);divider.Size=UDim2.new(0,2,.95,0)
   question.Position=UDim2.new(.5,32,0,28);question.Size=UDim2.new(.5,-68,1,-50)
   menu.Position=UDim2.new(.5,-104,0,18);menu.Size=UDim2.fromOffset(208,38)
   back.Position=UDim2.new(1,-230,0,17);back.Size=UDim2.fromOffset(100,40)
   nextButton.Position=UDim2.new(1,-118,0,17);nextButton.Size=UDim2.fromOffset(94,40)
   annotate.Position=UDim2.new(1,-204,0,22);annotate.Size=UDim2.fromOffset(102,44);annotate.TextSize=16
   more.Position=UDim2.new(1,-92,0,22);more.Size=UDim2.fromOffset(70,44);more.TextSize=16
  end
  passage.Visible=true;divider.Visible=true
  if current and current.itemSection=='M' and current.choices and not current.figureId and (current.stimulusText or '')=='' then
   passage.Visible=false;divider.Visible=false
   question.Position=UDim2.new(narrow and .04 or .16,0,0,28);question.Size=UDim2.new(narrow and .92 or .68,0,1,-50)
  end
 end
 root:GetPropertyChangedSignal('AbsoluteSize'):Connect(layout)
 local function choiceStyles(response)
  for id,row in pairs(optionButtons) do
   local selected=response==id;local crossed=current.eliminated and current.eliminated[id]
   row.button.BackgroundColor3=selected and C.selected or C.white
   row.stroke.Color=selected and C.blue or C.line;row.stroke.Thickness=selected and 2 or 1
   row.line.Visible=crossed==true;row.cross.Text=crossed and '↶' or '×';row.cross.Visible=eliminationMode or crossed==true
   row.text.TextColor3=crossed and Color3.fromRGB(127,127,127) or C.ink
  end
 end
 function api.answer(response) choiceStyles(response) end
 function api.updateStates(states) if current then current.questionStates=states end end
 function api.render(r)
  r.response=callbacks.response()
  closeModal();current=r;optionButtons={};eliminationMode=false;root.Visible=true
  for _,p in ipairs({passage,question}) do for _,o in ipairs(p:GetChildren()) do if o:IsA('GuiObject') then o:Destroy() end end;p.CanvasPosition=Vector2.zero end
  title.Text=(r.itemSection=='RW' and 'Reading and Writing' or 'Math')..(r.format=='placement' and '\nPlacement check' or r.format=='transfer' and '\nTransfer check' or r.format=='module' and '\nPractice module' or '\nShort practice set')
  menu.Text='Question '..r.number..' of '..r.total..'  ⌃';back.Visible=r.number>1;nextButton.Text=r.number==r.total and 'Review' or 'Next'
  notice.Text='';api.tick(r.remaining)
  local stimulus=r.stimulusText and r.stimulusText~='' and r.stimulusText or ''
  if r.itemSection=='M' and not r.choices then stimulus=stimulus..(stimulus~='' and '\n\n' or '')..'Student-produced response\n\nSolve the problem and enter your answer. Use a decimal or fraction rather than a mixed number.\n\nThis practice input also accepts numeric expressions. Use the calculator under More if helpful.' end
  if stimulus=='' then stimulus='Read the question and choose the best answer.' end
  contentText(passage,stimulus,1)
  if r.figureId then local fig=make('Frame',passage,{LayoutOrder=2,Size=UDim2.new(1,-8,0,280),BackgroundTransparency=1});figure.render(fig,r.figureId) end
  local bar=make('Frame',question,{Name='ReviewBar',LayoutOrder=1,Size=UDim2.new(1,-8,0,42),BackgroundColor3=C.gray,BorderSizePixel=0})
  local number=label(bar,'QuestionNumber',tostring(r.number),UDim2.new(),UDim2.fromOffset(36,42),21,Enum.Font.BuilderSansBold);number.BackgroundTransparency=0;number.BackgroundColor3=C.ink;number.TextColor3=C.white;number.TextXAlignment=Enum.TextXAlignment.Center;number.TextYAlignment=Enum.TextYAlignment.Center
  local mark=button(bar,'MarkForReview',(r.marked and '◆ ' or '◇ ')..'Mark for review',UDim2.fromOffset(42,0),UDim2.new(1,-104,1,0));mark.BackgroundColor3=C.gray;mark.UIStroke.Transparency=1;mark.TextSize=16
  mark.Activated:Connect(function() r.marked=not r.marked;mark.Text=(r.marked and '◆ ' or '◇ ')..'Mark for review';callbacks.metadata(r.marked,r.eliminated or {}) end)
  local elim=button(bar,'OptionEliminator','ABC',UDim2.new(1,-54,0,5),UDim2.fromOffset(48,32));elim.TextSize=16
  elim.Activated:Connect(function() eliminationMode=not eliminationMode;elim.BackgroundColor3=eliminationMode and C.selected or C.white;choiceStyles(callbacks.response()) end)
  contentText(question,r.stemText,2)
  if r.choices then
   for i,c in ipairs(r.choices) do
    local id=c.id
    local holder=make('Frame',question,{Name='Option'..id,LayoutOrder=10+i,Size=UDim2.new(1,-8,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1})
    local b=make('TextButton',holder,{Name='Choose',Text='',Size=UDim2.new(1,-38,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=C.white,BorderSizePixel=0})
    make('UICorner',b,{CornerRadius=UDim.new(0,9)});local stroke=make('UIStroke',b,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C.line,Thickness=1})
    make('UISizeConstraint',b,{MinSize=Vector2.new(0,62)})
    local letter=label(b,'Letter',id,UDim2.fromOffset(12,17),UDim2.fromOffset(26,26),19);letter.TextXAlignment=Enum.TextXAlignment.Center;letter.TextYAlignment=Enum.TextYAlignment.Center
    make('UICorner',letter,{CornerRadius=UDim.new(1,0)});make('UIStroke',letter,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C.line,Thickness=1})
    local t=label(b,'ChoiceText',c.text,UDim2.fromOffset(50,14),UDim2.new(1,-64,0,0),fontSize,Enum.Font.BuilderSans);t.AutomaticSize=Enum.AutomaticSize.Y
    make('UIPadding',b,{PaddingBottom=UDim.new(0,14)})
    local line=make('Frame',b,{Name='Eliminated',Position=UDim2.new(0,47,.5,0),Size=UDim2.new(1,-60,0,2),BackgroundColor3=C.ink,BorderSizePixel=0,Visible=false})
    local cross=button(holder,'Eliminate', '×',UDim2.new(1,-30,0,15),UDim2.fromOffset(26,30));cross.TextSize=24;cross.UIStroke.Transparency=1
    optionButtons[id]={button=b,text=t,stroke=stroke,line=line,cross=cross}
    b.Activated:Connect(function()
     if r.eliminated and r.eliminated[id] then api.message('Undo the elimination before choosing this answer.');return end
     local nextResponse=callbacks.response()==id and '' or id;if callbacks.choose(nextResponse)~=false then choiceStyles(nextResponse) end
    end)
    cross.Activated:Connect(function()
     if callbacks.response()==id then api.message('Clear your selected answer before crossing it out.');return end
     r.eliminated=r.eliminated or {};r.eliminated[id]=not r.eliminated[id];choiceStyles(callbacks.response());callbacks.metadata(r.marked,r.eliminated)
    end)
   end
   choiceStyles(r.response)
  else
   elim.Visible=false
   local entry=make('TextBox',question,{Name='StudentResponse',LayoutOrder=11,Size=UDim2.new(1,-16,0,52),Text=r.response or '',PlaceholderText='Enter your answer',ClearTextOnFocus=false,TextSize=24,Font=Enum.Font.BuilderSans,TextColor3=C.ink,BackgroundColor3=C.white,BorderSizePixel=0})
   make('UIStroke',entry,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C.ink,Thickness=1});entry:GetPropertyChangedSignal('Text'):Connect(function() callbacks.choose(entry.Text) end)
   contentText(question,'You may enter a number, fraction, or numeric expression. This practice input accepts expressions; official SAT entry rules differ.',12).TextSize=15
  end
  layout()
 end
 function api.review(confirm)
  if not current then return end
  local content=popup(confirm and 'Submit practice?' or 'Question menu')
  popupText(content,confirm and 'Your saved answers will be submitted. Unanswered questions remain blank.' or 'Blue = answered    ★ = marked for review    Outline = unanswered',1)
  local grid=make('Frame',content,{LayoutOrder=2,Size=UDim2.new(1,-8,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,ZIndex=13})
  make('UIGridLayout',grid,{CellSize=UDim2.fromOffset(64,48),CellPadding=UDim2.fromOffset(8,8),SortOrder=Enum.SortOrder.LayoutOrder})
  for _,state in ipairs(current.questionStates or {}) do
   local b=button(grid,'Question'..state.number,tostring(state.number)..(state.marked and ' ★' or ''),UDim2.new(),UDim2.fromOffset(64,48),state.answered);b.LayoutOrder=state.number;b.ZIndex=14;b.TextSize=17
   b.Activated:Connect(function() closeModal();callbacks.navigate(state.number) end)
  end
  popupButton(content,confirm and 'ConfirmSubmit' or 'ReviewSubmit',confirm and 'Submit and see results' or 'Submit practice…',3,function() if confirm then closeModal();callbacks.finish() else api.review(true) end end)
  if current.format=='placement' and not confirm then
   popupButton(content,'LeavePlacement','Exit placement check',4,function()
    closeModal()
    callbacks.abandonPlacement()
   end)
  end
 end
 back.Activated:Connect(function() if current then callbacks.navigate(current.number-1) end end)
 nextButton.Activated:Connect(function() if current then if current.number==current.total then callbacks.review() else callbacks.navigate(current.number+1) end end end)
 menu.Activated:Connect(function() callbacks.review() end)
 hide.Activated:Connect(function() hidden=not hidden end)
 directions.Activated:Connect(function()
  local content=popup('Directions')
  popupText(content,'Answer each question using the passage or information provided. Select one answer for multiple-choice questions. You can move between questions, mark questions for review, and cross out options.\n\nPlacement and transfer checks are untimed. In timed practice, the timer keeps running while tools and menus are open. Your saved answers are submitted when time expires. Hints and notebooks stay unavailable until completion.\n\nThis is independently created SAT-style practice, using our question bank. It is not Bluebook or an official SAT administration.',1)
 end)
 annotate.Activated:Connect(function()
  if not current then return end;local number=current.number;local content=popup('Question notes')
  popupText(content,'Private notes for this question. Notes stay available while this practice session remains open.',1)
  local box=make('TextBox',content,{Name='PrivateNotes',LayoutOrder=2,Size=UDim2.new(1,-8,0,220),Text=notes[number] or '',PlaceholderText='Write your note…',ClearTextOnFocus=false,MultiLine=true,TextWrapped=true,TextSize=20,Font=Enum.Font.BuilderSans,TextColor3=C.ink,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,BackgroundColor3=Color3.fromRGB(255,252,224),ZIndex=13})
  box:GetPropertyChangedSignal('Text'):Connect(function() if #box.Text>2000 then box.Text=box.Text:sub(1,2000) end;notes[number]=box.Text end)
 end)
 more.Activated:Connect(function()
  local content=popup('Tools')
  popupButton(content,'LargerText','Increase text size',1,function() fontSize=math.min(31,fontSize+2);api.render(current) end)
  popupButton(content,'SmallerText','Decrease text size',2,function() fontSize=math.max(19,fontSize-2);api.render(current) end)
  if current.itemSection=='M' then
   popupButton(content,'GraphingCalculator','Graphing calculator',2,function() closeModal();graph.open() end)
   popupButton(content,'Calculator','Numeric calculator',3,function()
    local c=popup('Practice calculator')
    popupText(c,'Numeric calculator: + − × ÷, powers and sqrt(). A separate graphing calculator is available under More; neither tool is Desmos.',1)
    local entry=make('TextBox',c,{Name='CalculatorExpression',LayoutOrder=2,Size=UDim2.new(1,-8,0,48),Text='',PlaceholderText='Example: sqrt(9) + 2^3',ClearTextOnFocus=false,TextSize=22,Font=Enum.Font.BuilderSans,TextColor3=C.ink,ZIndex=13})
    local result=popupText(c,'',4)
    popupButton(c,'Calculate','Calculate',3,function() local n=parseNumber(entry.Text);result.Text=n and tostring(n) or 'Check the expression.' end)
   end)
   popupButton(content,'Reference','Math reference',4,function()
    local c=popup('Math reference')
    popupText(c,'Circle: A = πr²; C = 2πr\nRectangle: A = lw\nTriangle: A = ½bh\nRight triangle: a² + b² = c²\n30°–60°–90°: x, x√3, 2x\n45°–45°–90°: x, x, x√2\nRectangular prism: V = lwh\nCylinder: V = πr²h\nSphere: V = ⁴⁄₃πr³\nCone: V = ⅓πr²h\nRectangular pyramid: V = ⅓lwh\n\nA circle has 360 degrees or 2π radians.\nTriangle angles sum to 180 degrees.',1)
   end)
  end
  popupButton(content,'ReviewQuestions','Review questions',5,function() callbacks.review() end)
 end)
 return api
end
return View
