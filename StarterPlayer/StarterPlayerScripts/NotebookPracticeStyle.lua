-- Keep the notebook palette and learning tools while separating reading and answering
local Style={}
local Tool=require(script.Parent.ToolWindow)
local Theme=require(script.Parent.JournalTheme)
local function make(kind,parent,p) local o=Instance.new(kind);for k,v in pairs(p) do o[k]=v end;o.Parent=parent;return o end
function Style.new(ref,C)
 local left,right,scroll=ref.left,ref.right,ref.scroll
 for _,page in ipairs({left,right}) do for _,c in ipairs(page:GetChildren()) do if c:IsA('UIGradient') then c:Destroy() end end;page.BackgroundColor3=C.paper end
 local old=right:GetChildren()
 local scratch=make('Frame',right,{Name='ScratchLayer',Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false})
 for _,c in ipairs(old) do if c:IsA('GuiObject') then c.Parent=scratch end end
 local answers=make('Frame',right,{Name='PracticeAnswers',Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
 scroll.Parent=answers;scroll.Position=UDim2.fromOffset(22,62);scroll.Size=UDim2.fromOffset(422,392)
 local reading=make('ScrollingFrame',left,{Name='PassageScroll',Position=UDim2.fromOffset(22,58),Size=UDim2.fromOffset(422,440),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
 make('UIListLayout',reading,{Padding=UDim.new(0,16),SortOrder=Enum.SortOrder.LayoutOrder})
 ref.stimulus.Parent=reading;ref.stimulus.Font=Enum.Font.BuilderSans;ref.stimulus.TextSize=20
 ref.figure.Parent=reading
 local guide=make('TextLabel',reading,{Name='ReadingGuide',LayoutOrder=1,Size=UDim2.new(1,-10,0,0),AutomaticSize=Enum.AutomaticSize.Y,Text='Solve the question on the other page. Use the toolbar to open tools without leaving your question.',Font=Enum.Font.BuilderSans,TextSize=20,TextColor3=C.ink,BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left})
 local note=make('TextLabel',left,{Name='PracticeReminder',Position=UDim2.fromOffset(22,518),Size=UDim2.fromOffset(422,40),Text='Supported practice · hints and worked examples are available.',Font=Enum.Font.BuilderSans,TextSize=14,TextColor3=C.teal,BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left})
 local bar=make('Frame',answers,{Name='ReviewBar',Position=UDim2.fromOffset(22,12),Size=UDim2.fromOffset(422,36),BackgroundColor3=C.cream,BorderSizePixel=0})
 local number=make('TextLabel',bar,{Name='QuestionNumber',Size=UDim2.fromOffset(40,36),Text='1',Font=Enum.Font.BuilderSansBold,TextSize=20,TextColor3=C.ink,BackgroundColor3=C.gold,BorderSizePixel=0})
 ref.marked.Parent=bar;ref.marked.Position=UDim2.fromOffset(52,0);ref.marked.Size=UDim2.fromOffset(358,36);ref.marked.TextXAlignment=Enum.TextXAlignment.Left
 ref.action.Parent=answers;ref.action.Position=UDim2.fromOffset(237,470);ref.action.BackgroundColor3=C.teal
 ref.back.Parent=answers;ref.back.Position=UDim2.fromOffset(22,470);ref.back.Size=UDim2.fromOffset(204,44)
 ref.prompt.Font=Enum.Font.BuilderSans;ref.prompt.TextSize=20;ref.prompt.Size=UDim2.new(1,-10,0,0)
 local rows={}
 for i,b in ipairs(ref.choices) do
  b.Text='';b.Size=UDim2.new(1,-10,0,0);b.AutomaticSize=Enum.AutomaticSize.Y
  for _,v in ipairs(b:GetChildren()) do if v:IsA('UIPadding') then v:Destroy() end end
  make('UISizeConstraint',b,{MinSize=Vector2.new(0,62)})
  make('UIPadding',b,{PaddingBottom=UDim.new(0,13)})
  local stroke=make('UIStroke',b,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C.line,Thickness=1})
  local letter=make('TextLabel',b,{Name='ChoiceLetter',Position=UDim2.fromOffset(12,16),Size=UDim2.fromOffset(27,27),Text=string.char(64+i),Font=Enum.Font.BuilderSans,TextSize=18,TextColor3=C.ink,BackgroundTransparency=1})
  make('UICorner',letter,{CornerRadius=UDim.new(1,0)});make('UIStroke',letter,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C.teal,Thickness=1})
  local text=make('TextLabel',b,{Name='ChoiceText',Position=UDim2.fromOffset(51,13),Size=UDim2.new(1,-64,0,0),AutomaticSize=Enum.AutomaticSize.Y,Text='',Font=Enum.Font.BuilderSans,TextSize=20,TextColor3=C.ink,BackgroundTransparency=1,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
  rows[i]={button=b,stroke=stroke,text=text}
 end
 local working=false;local narrow=false;local other=false;local practice=false;local math=false;local previous
 local stacked=false
 local hasReading=false
 local book=left.Parent
 local toolbar=make('Frame',book,{Name='PracticeToolbar',Position=UDim2.fromOffset(22,8),Size=UDim2.fromOffset(850,40),BackgroundTransparency=1})
 local function button(parent,name,text,x,y,w,h,fn)
  local b=make('TextButton',parent,{Name=name,Text=text,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Font=Enum.Font.BuilderSansMedium,TextSize=15,TextColor3=C.ink,BackgroundColor3=C.cream,BorderSizePixel=0});make('UICorner',b,{CornerRadius=UDim.new(0,7)});Theme.button(b);b.Activated:Connect(fn);return b
 end
 local windows={}
 local function open(window) for _,w in ipairs(windows) do if w~=window then w.close() end end window.open() end
 local scratchWindow=Tool.new(ref.gui,'ScratchpadWindow','Scratchpad · temporary work',469,610,C)
 scratch.Parent=scratchWindow.Body scratch.Size=UDim2.fromScale(1,1) scratch.Visible=true
 local drawingCanvas=scratch:FindFirstChild('DrawingCanvas')
 if drawingCanvas then drawingCanvas.Size=UDim2.new(1,-44,1,-202) drawingCanvas.Ink.Size=UDim2.fromScale(1,1) for _,line in ipairs(drawingCanvas:GetChildren()) do local n=tonumber(line.Name:match('GridV(%d+)')) local m=tonumber(line.Name:match('GridH(%d+)')) if n then line.Position=UDim2.fromScale(n/16,0) line.Size=UDim2.new(0,1,1,0) elseif m then line.Position=UDim2.fromScale(0,m/14) line.Size=UDim2.new(1,0,0,1) end end end
 local notice=scratch:FindFirstChild('ScratchNotice') if notice then notice.Position=UDim2.new(0,22,1,-44) notice.Size=UDim2.new(1,-44,0,34) end
 local graphWindow=Tool.new(ref.gui,'GraphWindow','Graphing calculator',720,650,C)
 local graph=require(script.Parent.GraphingCalculator).new(graphWindow.Body,C)
 local graphShade=graphWindow.Body:FindFirstChild('GraphingCalculator')
 graphShade.BackgroundTransparency=1 graphShade.Active=false
 local graphPanel=graphShade.CalculatorPanel graphPanel.AnchorPoint=Vector2.zero graphPanel.Position=UDim2.new() graphPanel.Size=UDim2.fromScale(1,1)
 for _,c in ipairs(graphPanel:GetChildren()) do if c:IsA('TextButton') and c.Name=='Graph' then c.Name='PlotExpressions' end end
 graphPanel.Title.Visible=false graphPanel.Close.Visible=false
 local graphClose=graphWindow.close
 graphWindow.close=function() graphClose() graph.close() end
 local graphOpen=graphWindow.open
 graphWindow.open=function() graphOpen() graph.open() end
 local notesWindow=Tool.new(ref.gui,'QuestionNotes','Question notes · temporary',430,350,C)
 local notes=make('TextBox',notesWindow.Body,{Name='Notes',Position=UDim2.fromOffset(16,10),Size=UDim2.new(1,-32,1,-58),Text='',PlaceholderText='Notes for this question only. Your study notebook stays separate.',MultiLine=true,ClearTextOnFocus=false,TextWrapped=true,TextSize=18,Font=Enum.Font.BuilderSans,TextColor3=C.ink,BackgroundColor3=C.cream,BorderSizePixel=0,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
 local clearNotes=button(notesWindow.Body,'Clear','Clear notes',16,258,130,30,function() notes.Text='' end) clearNotes.Position=UDim2.new(0,16,1,-42)
 local noteRecords={} local itemId
 notes:GetPropertyChangedSignal('Text'):Connect(function() if itemId then noteRecords[itemId]=notes.Text end end)
 local reference=Tool.new(ref.gui,'MathReference','Math reference',440,450,C)
 local referenceScroll=make('ScrollingFrame',reference.Body,{Position=UDim2.fromOffset(16,8),Size=UDim2.new(1,-32,1,-22),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
 make('TextLabel',referenceScroll,{Size=UDim2.new(1,-12,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text='GEOMETRY REFERENCE\n\nCircle: A = πr²; C = 2πr\nRectangle: A = lw\nTriangle: A = ½bh\nRight triangle: a² + b² = c²\n\nSpecial right triangles\n45°–45°–90°: x, x, x√2\n30°–60°–90°: x, x√3, 2x\n\nVolumes\nRectangular prism: V = lwh\nCylinder: V = πr²h\nSphere: V = ⁴⁄₃πr³\nCone: V = ⅓πr²h\nPyramid: V = ⅓Bh\n\nA full circle has 360° or 2π radians.\nTriangle angles sum to 180°.\n\nr = radius; h = height; B = base area.',Font=Enum.Font.BuilderSans,TextSize=19,TextWrapped=true,TextColor3=C.ink,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
 local navigator=Tool.new(ref.gui,'QuestionNavigator','Session questions',450,440,C)
 local navList=make('ScrollingFrame',navigator.Body,{Position=UDim2.fromOffset(14,8),Size=UDim2.new(1,-28,1,-20),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
 local sessionRows={} local sessionScope local currentPosition=0
 local function bookmark(parent)
  local flag=make('Frame',parent,{Name='Bookmark',Position=UDim2.new(1,-18,0,4),Size=UDim2.fromOffset(11,17),BackgroundColor3=Color3.fromRGB(163,100,67),BorderSizePixel=0})
  make('Frame',flag,{Position=UDim2.fromOffset(2,13),Size=UDim2.fromOffset(7,7),Rotation=45,BackgroundColor3=parent.BackgroundColor3,BorderSizePixel=0})
 end
 local function navRender(current,state)
  navList:ClearAllChildren()
  local grid=make('Frame',navList,{Name='Grid',Size=UDim2.new(1,-8,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1})
  make('UIGridLayout',grid,{CellSize=UDim2.fromOffset(64,70),CellPadding=UDim2.fromOffset(10,10),SortOrder=Enum.SortOrder.LayoutOrder})
  local total=current and current.total or currentPosition
  for i=1,total do
   local row=sessionRows[i]
   local b=button(grid,'Question'..i,tostring(i),0,0,64,70,function() if i==currentPosition then navigator.close() end end)
   b.LayoutOrder=i b.TextSize=22 b.AutoButtonColor=i==currentPosition
   b.BackgroundColor3=i==currentPosition and C.sage or row and row.answered and C.teal or C.cream
   b:SetAttribute('Answered',row and row.answered or false) b:SetAttribute('SavedForReview',row and row.marked or false)
   if row and row.marked then bookmark(b) end
   if i==currentPosition then make('UIStroke',b,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=C.ink,Thickness=2}) end
  end
 end
 local legend=make('TextLabel',navigator.Body,{Position=UDim2.fromOffset(14,4),Size=UDim2.new(1,-28,0,58),BackgroundTransparency=1,Text='Sage: current · Teal: answered · Ribbon: saved\nQuestions advance in order; future questions stay locked.',TextWrapped=true,TextColor3=C.ink,Font=Enum.Font.BuilderSans,TextSize=14})
 navList.Position=UDim2.fromOffset(14,68) navList.Size=UDim2.new(1,-28,1,-88)
 windows={scratchWindow,graphWindow,notesWindow,reference,navigator}
 local scratchButton=button(toolbar,'Scratchpad','Scratchpad',0,0,118,38,function() open(scratchWindow) end)
 local notesButton=button(toolbar,'Notes','Notes',126,0,90,38,function() open(notesWindow) end)
 local graphButton=button(toolbar,'Graph','Graph',224,0,90,38,function() open(graphWindow) end)
 local referenceButton=button(toolbar,'Reference','Reference',322,0,110,38,function() open(reference) end)
 local navButton=button(toolbar,'Questions','Questions',440,0,120,38,function() open(navigator) end)
 ref.marked.Parent=toolbar ref.marked.Position=UDim2.fromOffset(568,0) ref.marked.Size=UDim2.fromOffset(170,38) ref.marked.TextSize=14
 local subjectLabel=make('TextLabel',toolbar,{Name='Subject',Position=UDim2.fromOffset(746,0),Size=UDim2.fromOffset(100,38),BackgroundTransparency=1,Text='',Font=Enum.Font.BuilderSans,TextSize=13,TextColor3=C.ink,TextWrapped=true})
 ref.action.Position=UDim2.fromOffset(22,510) ref.action.Size=UDim2.fromOffset(422,44)
 ref.back.Visible=false
 scroll.Size=UDim2.fromOffset(422,432)
 local clearText=button(scratch,'ClearText','Clear text',270,17,174,32,function() local t=scratch:FindFirstChild('TypedWorking') if t then t.Text='' end end)
 ref.hintButton.Parent=answers
 local apply
 apply=function()
  answers.Visible=practice;scratch.Visible=true;toolbar.Visible=practice
  for _,n in ipairs({'ModulesTab','PracticeTab','ReviewTab','ProgressTab','BankLabel'}) do if book:FindFirstChild(n) then book[n].Visible=not practice end end
  graphButton.Visible=math;referenceButton.Visible=math;notesButton.Visible=not math
  if not practice then left.Visible=false;right.Visible=false end
  if practice then
   if narrow then left.Visible=other;right.Visible=not other else left.Visible=true;right.Visible=true end
   ref.pageSwitch.Text=other and 'Show question' or 'Show passage'
  end
  toolbar.Position=UDim2.fromOffset(22,8) toolbar.Size=UDim2.fromOffset(850,40)
  scratchButton.Position=UDim2.fromOffset(0,0)
  if narrow then
   toolbar.Size=UDim2.fromOffset(360,40)
   scratchButton.Size=UDim2.fromOffset(83,38) notesButton.Position=UDim2.fromOffset(88,0) notesButton.Size=UDim2.fromOffset(67,38)
   graphButton.Position=UDim2.fromOffset(88,0) graphButton.Size=UDim2.fromOffset(67,38)
   referenceButton.Position=UDim2.fromOffset(160,0) referenceButton.Size=UDim2.fromOffset(84,38)
   navButton.Position=UDim2.fromOffset(math and 249 or 160,0) navButton.Size=UDim2.fromOffset(100,38)
   ref.marked.Parent=bar ref.marked.Position=UDim2.fromOffset(52,0) ref.marked.Size=UDim2.fromOffset(358,36)
   subjectLabel.Visible=false number.Size=UDim2.fromOffset(40,36)
  else
   scratchButton.Size=UDim2.fromOffset(118,38) notesButton.Position=UDim2.fromOffset(126,0) notesButton.Size=UDim2.fromOffset(90,38)
   graphButton.Position=UDim2.fromOffset(224,0) graphButton.Size=UDim2.fromOffset(90,38)
   referenceButton.Position=UDim2.fromOffset(322,0) referenceButton.Size=UDim2.fromOffset(110,38)
   navButton.Position=UDim2.fromOffset(440,0) navButton.Size=UDim2.fromOffset(120,38)
   ref.marked.Parent=toolbar ref.marked.Position=UDim2.fromOffset(568,0) ref.marked.Size=UDim2.fromOffset(170,38) subjectLabel.Visible=true number.Size=UDim2.fromOffset(422,36) number.BackgroundTransparency=1
  end
  -- Keep help and submission reachable while question content scrolls independently.
  local pageWidth=stacked and book.Size.X.Offset-46 or 469
  if stacked and practice then
   local readingHeight=hasReading and 290 or 118
   left.Visible=true right.Visible=true
   left.Position=UDim2.fromOffset(23,108) left.Size=UDim2.fromOffset(pageWidth,readingHeight)
   right.Position=UDim2.fromOffset(23,120+readingHeight)
   right.Size=UDim2.fromOffset(pageWidth,book.Size.Y.Offset-144-readingHeight)
   toolbar.Size=UDim2.fromOffset(book.Size.X.Offset-150,90)
   local controls={scratchButton,math and graphButton or notesButton}
   if math then table.insert(controls,referenceButton) end
   table.insert(controls,navButton) table.insert(controls,ref.marked)
   ref.marked.Parent=toolbar
   for i,b in ipairs(controls) do b.Position=UDim2.fromOffset(((i-1)%4)*145,((i-1)-((i-1)%4))/4*46);b.Size=UDim2.fromOffset(137,42) end
   subjectLabel.Visible=false
   guide.Text='Use the question below. Your tools stay at the top of the notebook.'
  else
   guide.Text='Solve the question on the other page. Use the toolbar to open tools without leaving your question.'
  end
  local contentWidth=pageWidth-44
  reading.Position=UDim2.fromOffset(22,48)
  reading.Size=UDim2.new(1,-44,1,stacked and -96 or -124)
  local progress=left:FindFirstChild('Progress');if progress then progress.Size=UDim2.new(1,-44,0,27) end
  note.Position=UDim2.new(0,22,1,-42) note.Size=UDim2.new(1,-44,0,34)
  note.Text=stacked and 'Supported practice · use Help below the question.' or 'Supported practice · hints and worked examples are available.'
  bar.Size=UDim2.new(1,-44,0,36)
  if stacked then number.Size=UDim2.new(1,0,0,36) end
  scroll.Position=UDim2.fromOffset(22,62) scroll.Size=UDim2.new(1,-44,1,-190)
  ref.hintButton.Position=UDim2.new(0,22,1,-112) ref.hintButton.Size=UDim2.new(1,-44,0,44)
  ref.action.Position=UDim2.new(0,22,1,-56) ref.action.Size=UDim2.new(1,-44,0,44)
 end
 local api={}
 function api.layout(isNarrow,showOther,isPractice,isStacked)
  narrow,other,practice,stacked=isNarrow,showOther,isPractice,isStacked==true
  if not practice then for _,w in ipairs(windows) do w.close() end end
  apply()
 end
 function api.refresh(current,selected,state,subject)
  hasReading=current and ((current.stimulusText or '')~='' or current.figureId~=nil) or false
  math=subject=='M';number.Text=current and (narrow and tostring(current.position) or 'Question '..current.position..' of '..current.total) or '–'
  subjectLabel.Text=(math and 'Math' or 'Reading & Writing')..' · Practice'
  if current then
   if sessionScope~=current.scopeId or current.position==1 and current.itemId~=previous then sessionRows={} sessionScope=current.scopeId end
   currentPosition=current.position
   sessionRows[currentPosition]={answered=state=='feedback',marked=ref.marked:GetAttribute('SavedForReview')==true}
  end
  if current then ref.marked.Text=ref.marked:GetAttribute('SavedForReview') and 'Saved for review ✓' or 'Save for review' end
  navRender(current,state)
  if itemId~=(current and current.itemId) then itemId=current and current.itemId notes.Text=itemId and noteRecords[itemId] or '' end
  if state=='feedback' then ref.action.Text='Next question →' end
  guide.Visible=not current or (current.stimulusText or '')==''
  if current and current.itemId~=previous then reading.CanvasPosition=Vector2.zero;working=false;previous=current.itemId end
  for i,row in ipairs(rows) do
   local c=current and current.choices and current.choices[i]
   row.button.Text='';row.text.Text=c and c.text or ''
   local chosen=c and c.id==selected
   row.button.BackgroundColor3=chosen and C.sage or C.paper;row.stroke.Color=chosen and C.teal or C.line;row.stroke.Thickness=chosen and 2 or 1
  end
  apply()
  local typed=scratch:FindFirstChild('TypedWorking') if typed then typed.Size=UDim2.new(1,-44,1,-typed.Position.Y.Offset-50) end
 end
 function api.closeTools() for _,w in ipairs(windows) do w.close() end end
 return api
end
return Style


