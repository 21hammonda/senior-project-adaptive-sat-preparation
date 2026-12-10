-- The notebook is the single client for the 605-item server-backed practice session
local Theme=require(script.Parent.JournalTheme)
local DomainDashboard=require(script.Parent.NotebookDomainDashboard)
local Players = game:GetService('Players')
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local UIS = game:GetService('UserInputService')
local Lighting = game:GetService('Lighting')
local FigureRenderer = require(script.Parent.FigureRenderer)
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild('Remotes')
local function logUI(event,value) local remote=remotes:FindFirstChild('StudyInteraction');if remote then remote:FireServer(event,value or '') end end
local C = {ink=Color3.fromRGB(22,47,35),teal=Color3.fromRGB(93,133,139),cream=Color3.fromRGB(243,232,203),paper=Color3.fromRGB(255,248,227),sage=Color3.fromRGB(133,174,163),gold=Color3.fromRGB(255,193,109),pink=Color3.fromRGB(255,167,192),purple=Color3.fromRGB(160,123,180),line=Color3.fromRGB(212,204,179)}
local function make(class,parent,props)
 local o=Instance.new(class) for k,v in pairs(props or {}) do o[k]=v end o.Parent=parent return o
end
local function round(o,r) make('UICorner',o,{CornerRadius=UDim.new(0,r or 8)}) end
local function frame(parent,name,x,y,w,h,color)
 return make('Frame',parent,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color,BorderSizePixel=0})
end
local function label(parent,name,value,x,y,w,h,size)
 return make('TextLabel',parent,{Name=name,Text=value,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,TextColor3=C.ink,TextSize=size or 18,Font=Enum.Font.BuilderSans,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center})
end
local function button(parent,name,value,x,y,w,h,color)
 local b=make('TextButton',parent,{Name=name,Text=value,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color or C.cream,BorderSizePixel=0,TextColor3=C.ink,TextSize=17,Font=Enum.Font.BuilderSansMedium,TextWrapped=true,AutoButtonColor=true}) round(b,7) Theme.button(b) return b
end
local playerGui=player:WaitForChild('PlayerGui')
if playerGui:FindFirstChild('SATNotebook') then return end
local gui=make('ScreenGui',playerGui,{Name='SATNotebook',ResetOnSpawn=false,DisplayOrder=30,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local launch=button(gui,'Backpack','',18,72,78,78,C.teal) launch.TextColor3=C.paper
local handle=frame(launch,'Handle',25,9,28,15,C.cream) round(handle,8)
local pack=frame(launch,'Pack',15,21,48,42,C.gold) round(pack,9)
local pocket=frame(pack,'Pocket',9,22,30,14,C.cream) round(pocket,4)
local packLabel=label(launch,'Label','Bag',14,62,52,14,11) packLabel.TextColor3=C.paper packLabel.TextXAlignment=Enum.TextXAlignment.Center
local shade=frame(gui,'Backdrop',0,0,0,0,C.ink) shade.Size=UDim2.fromScale(1,1) shade.BackgroundTransparency=.32 shade.Visible=false shade.Active=true
local blur=Lighting:FindFirstChild('SATNotebookBackpackBlur') or Instance.new('BlurEffect')
blur.Name='SATNotebookBackpackBlur' blur.Size=0 blur.Enabled=false blur.Parent=Lighting
local menu=frame(shade,'BackpackMenu',0,0,650,562,C.paper) menu.AnchorPoint=Vector2.new(.5,.5) menu.Position=UDim2.fromScale(.5,.5) menu.Visible=false
local menuScale=make('UIScale',menu,{Scale=1})
local menuTitle=label(menu,'Title','Your backpack',32,23,470,43,29) menuTitle.Font=Enum.Font.BuilderSansExtraBold
label(menu,'Description','Open a notebook or explore your progress map.',32,69,418,28,15)
local welcomeButton=button(menu,'GettingStarted','Getting started',460,67,158,32,C.sage)
local menuClose=button(menu,'CloseBackpack','Close',538,23,80,36,C.cream)
local function notebookCard(id,title,detail,x,color,accent)
 local card=button(menu,id..'Notebook', '',x,116,280,230,C.cream)
 local cover=frame(card,'Cover',71,20,138,142,color) round(cover,10)
 frame(cover,'Spine',9,0,12,142,accent)
 local emblem=frame(cover,'Emblem',47,40,50,50,accent) round(emblem,25)
 local glyph=label(emblem,'Glyph',id=='RW' and 'A' or '∑',0,0,50,50,28) glyph.TextXAlignment=Enum.TextXAlignment.Center glyph.TextColor3=C.paper glyph.Font=Enum.Font.BuilderSansBold
 local titleLabel=label(card,'Title',title,15,166,250,30,20) titleLabel.TextXAlignment=Enum.TextXAlignment.Center titleLabel.Font=Enum.Font.BuilderSansMedium
 local detailLabel=label(card,'Detail',detail,15,196,250,25,13) detailLabel.TextXAlignment=Enum.TextXAlignment.Center
 return card
end
local readingCard=notebookCard('RW','Reading & Writing','Language, craft, and expression',25,C.purple,C.pink)
local mathCard=notebookCard('M','Math','Algebra, data, and geometry',345,C.teal,C.gold)
local mapCard=button(menu,'ProgressMap','',25,360,600,124,C.cream)
local mapIcon=frame(mapCard,'MapIcon',18,16,92,92,C.sage) round(mapIcon,12)
for i,position in ipairs({{20,42},{44,21},{64,54}}) do
 local node=frame(mapIcon,'Node'..i,position[1],position[2],17,17,i==2 and C.gold or C.purple) round(node,9)
end
local mapTitle=label(mapCard,'Title','Progress map',130,22,430,37,23) mapTitle.Font=Enum.Font.BuilderSansBold
label(mapCard,'Detail','Explore Reading & Writing and Math by domain and skill.',130,61,430,43,16)
Theme.globe(mapIcon)
Theme.walnutPanel(menu)
Theme.bag(launch)
for _,card in ipairs({readingCard,mathCard}) do Theme.cover(card.Cover) end
local treeView
local book=frame(shade,'Book',0,0,1000,670,C.teal) book.Visible=false book.AnchorPoint=Vector2.new(.5,.5) book.Position=UDim2.fromScale(.5,.5) round(book,18)
local scale=make('UIScale',book,{Scale=1})
local pages=frame(book,'PageBlock',10,46,980,610,C.cream) round(pages,12)
for i=1,3 do frame(book,'PageEdge'..i,22,646+i*3,956,1,C.line) end
local left=frame(book,'QuestionPage',23,58,469,574,C.paper) round(left,12)
local right=frame(book,'WorkingPage',508,58,469,574,C.paper) round(right,12)
make('UIGradient',left,{Color=ColorSequence.new(C.paper,C.cream),Rotation=8})
make('UIGradient',right,{Color=ColorSequence.new(C.cream,C.paper),Rotation=8})
local corners={}
for i=1,4 do
 local cap=frame(book,'CornerFitting'..i,0,0,27,27,C.gold)
 cap.Rotation=45 round(cap,3) cap.ZIndex=3 cap.Visible=false
 make('UIGradient',cap,{Color=ColorSequence.new(C.gold,Color3.fromRGB(213,157,86)),Rotation=45})
 corners[i]=cap
end
local seam=frame(book,'Binding',494,60,12,572,C.cream)
make('UIGradient',seam,{Color=ColorSequence.new(C.line,C.cream)})
for i=1,6 do local ring=frame(seam,'BinderRing'..i,-10,30+(i-1)*94,32,13,C.gold);round(ring,7);make('UIStroke',ring,{Color=Color3.fromRGB(111,73,37),Thickness=2});make('UIGradient',ring,{Color=ColorSequence.new(C.gold,C.paper),Rotation=90});ring.ZIndex=3 end
local ribbon=frame(book,'Ribbon',484,632,26,36,C.sage) Theme.paper(ribbon)
Theme.walnutPanel(book)
Theme.paper(left) Theme.paper(right)
local tabs={}
for i,spec in ipairs({{'Modules',C.sage},{'Practice',C.gold},{'Review',C.purple},{'Progress',C.teal}}) do tabs[spec[1]]=button(book,spec[1]..'Tab',spec[1],22+(i-1)*143,8,135,42,spec[2]) end
local close=button(book,'CloseNotebook','Close',882,8,94,38,C.cream)
local badge=label(book,'BankLabel','SAT pilot · 605 questions',602,12,265,32,14) badge.TextColor3=C.teal
local header=label(left,'Progress','',22,12,422,27,15)
local scroll=make('ScrollingFrame',left,{Name='QuestionScroll',Position=UDim2.fromOffset(22,48),Size=UDim2.fromOffset(422,407),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=6,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
local list=make('UIListLayout',scroll,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})
local function block(name,order,height)
 return make('TextLabel',scroll,{Name=name,LayoutOrder=order,Size=UDim2.new(1,-10,0,height),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text='',TextColor3=C.ink,TextSize=18,Font=Enum.Font.BuilderSans,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
end
local stimulus=block('Stimulus',1,0)
local figure=make('Frame',scroll,{Name='Figure',LayoutOrder=2,Size=UDim2.new(1,-10,0,260),Visible=false})
local prompt=block('Question',3,50) prompt.Font=Enum.Font.BuilderSansMedium
local choices={}
for i=1,4 do
 local b=button(scroll,'Choice'..i,'',0,0,410,46,C.cream)
 b.Size=UDim2.new(1,-10,0,46) b.LayoutOrder=3+i
 b.TextXAlignment=Enum.TextXAlignment.Left
 make('UIPadding',b,{PaddingLeft=UDim.new(0,12)})
 choices[i]=b
end
local answer=make('TextBox',scroll,{Name='NumericAnswer',LayoutOrder=8,Size=UDim2.new(1,-10,0,48),BackgroundColor3=C.cream,BorderSizePixel=0,Text='',PlaceholderText='Number or expression: 3/2, 2^3, sqrt(9)',ClearTextOnFocus=false,TextSize=19,Font=Enum.Font.BuilderSans,TextColor3=C.ink})
round(answer,7)
local answerKeys=require(script.Parent.MathKeypad).new(scroll,answer,C,false) answerKeys.LayoutOrder=80
local mathInputTip=block('MathInputTip',81,0) mathInputTip.TextSize=13 mathInputTip.Text='Use ^ for powers, / for fractions, sqrt(...) for roots. Enter a value, not an equation.'
local hintButton=button(scroll,'ShowHint','Show hint',0,0,410,42,C.gold) hintButton.Size=UDim2.new(1,-10,0,42) hintButton.LayoutOrder=90
local hintText=block('Hint',100,0)
local feedback=block('Feedback',110,0)
local practiceFeedback=require(script.Parent.PracticeFeedbackView).new(scroll,C)
local skillCaption=block('SkillAndReason',0,0) skillCaption.TextSize=15
local marked=button(left,'MarkForReview','Save for review',22,470,204,38,C.cream)
local action=button(left,'CheckAnswer','Start practice',237,470,207,44,C.teal) action.TextColor3=C.paper
local back=button(left,'Back','Modules',22,526,128,34,C.cream)
label(right,'ScratchHeading','Scratchpad',22,17,240,32,23).Font=Enum.Font.BuilderSansBold
local draw=button(right,'Draw','Draw',22,59,100,35,C.teal)
local typeButton=button(right,'Type','Type',128,59,100,35,C.cream)
local pen=button(right,'Pen','Pen',22,108,88,32,C.sage)
local eraser=button(right,'Eraser','Eraser',116,108,88,32)
local undo=button(right,'Undo','Undo',210,108,88,32)
local clear=button(right,'Clear','Clear',304,108,140,32)
local canvas=frame(right,'DrawingCanvas',22,152,422,362,C.paper) canvas.ClipsDescendants=true canvas.Active=true
for n=0,16 do local l=frame(canvas,'GridV'..n,n*26,0,1,362,C.line) l.BackgroundTransparency=.5 end
for n=0,14 do local l=frame(canvas,'GridH'..n,0,n*26,422,1,C.line) l.BackgroundTransparency=.5 end
local ink=frame(canvas,'Ink',0,0,422,362,C.paper) ink.BackgroundTransparency=1
local typed=make('TextBox',right,{Name='TypedWorking',Position=canvas.Position,Size=canvas.Size,Visible=false,BackgroundColor3=C.paper,BorderSizePixel=0,Text='',PlaceholderText='Type your work here...',ClearTextOnFocus=false,MultiLine=true,TextSize=22,Font=Enum.Font.BuilderSans,TextColor3=C.ink,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true})
local scratchKeys=require(script.Parent.MathKeypad).new(right,typed,C,true) scratchKeys.Position=UDim2.fromOffset(22,105) scratchKeys.Size=UDim2.fromOffset(422,74) scratchKeys.Visible=false
typed.Position=UDim2.fromOffset(22,190) typed.Size=UDim2.fromOffset(422,324)
typed.PlaceholderText='Write your work here. Use ^ for powers and sqrt(...) for roots.'
label(right,'ScratchNotice','Working space only · not submitted or saved',22,522,422,34,13)
local narrowSwitch=button(book,'PageSwitch','Show scratchpad',650,8,225,38,C.sage) narrowSwitch.Visible=false
local overlay=frame(book,'SectionPanel',23,58,954,574,C.paper) round(overlay,12) overlay.BackgroundTransparency=1 overlay.Visible=false
local domainDashboard=DomainDashboard.new(overlay)
local sectionTitle=label(overlay,'Title','',26,20,870,45,28) sectionTitle.Font=Enum.Font.BuilderSansBold
local sectionText=label(overlay,'Description','',26,80,870,95,19)
local moduleBack=button(overlay,'ModuleBack','←  All sections',26,182,210,42,C.cream) moduleBack.Visible=false
local modulePractice=button(overlay,'ModulePractice','Practice all',248,182,678,42,C.sage) modulePractice.Visible=false
local reviewInboxButton=button(overlay,'ReviewInbox','Saved questions',26,182,210,42,C.sage) reviewInboxButton.Visible=false
local reviewDecksButton=button(overlay,'ReviewDecks','Flashcard decks',248,182,210,42,C.cream) reviewDecksButton.Visible=false
local reviewActionButton=button(overlay,'ReviewAction','New deck',690,182,236,42,C.gold) reviewActionButton.Visible=false
local entryScroll=make('ScrollingFrame',overlay,{Name='Entries',Position=UDim2.fromOffset(26,188),Size=UDim2.fromOffset(900,350),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=6,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()})
make('UIPadding',entryScroll,{PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,12),PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4)})
local cardGrid=make('UIGridLayout',entryScroll,{CellPadding=UDim2.fromOffset(12,10),SortOrder=Enum.SortOrder.LayoutOrder})
local editor=frame(book,'ReviewEditor',0,0,510,510,C.paper) editor.AnchorPoint=Vector2.new(.5,.5) editor.Position=UDim2.fromScale(.5,.52) editor.Visible=false editor.ZIndex=20 round(editor,12)
make('UIStroke',editor,{Color=C.ink,Thickness=2})
local editorTitle=label(editor,'EditorTitle','',20,15,465,38,23) editorTitle.ZIndex=21
local editorHint=label(editor,'EditorHint','',20,58,465,48,15) editorHint.ZIndex=21
local editorBody=frame(editor,'EditorBody',20,112,470,310,C.paper) editorBody.BackgroundTransparency=1 editorBody.ZIndex=21
local editorMessage=label(editor,'EditorMessage','',20,431,470,28,14) editorMessage.ZIndex=21
local editorClose=button(editor,'EditorClose','Close',380,465,110,32,C.cream) editorClose.ZIndex=21
local practiceStyle=require(script.Parent.NotebookPracticeStyle).new({gui=gui,left=left,right=right,scroll=scroll,stimulus=stimulus,figure=figure,prompt=prompt,choices=choices,marked=marked,action=action,back=back,pageSwitch=narrowSwitch,hintButton=hintButton},C)
Theme.paper(left) Theme.paper(right)
local state,current,selected,retryPayload='idle',nil,nil,nil
local section,scratchMode,tool='Modules','Draw','Pen'
local catalog,moduleView,chosenSubject,chosenDomain=nil,'subjects',nil,nil
local notebookSubject=nil
local catalogPositions,lastPracticeScope={},nil
local profilePersistent=true
local profileKind='live'
local activeScope,activeName=nil,nil
local records={} -- Scratch work remains session-only. Review data comes from the server.
local pendingCardMode
local reviewSnapshot,reviewView,selectedDeckId,pendingItemId=nil,'inbox',nil,nil
local historySnapshot,progressView,progressSubject,progressDomain,progressSkillId=nil,'subjects',nil,nil,nil
local fromModuleSkill=false
local drawing,last,stroke,activeInput=nil,nil,nil,nil
local narrow,showScratch=false,false
local refresh,showSection,layout,loadItem,submit,openSaveEditor,openDeckName,openCardEditor
local function savedRow(itemId)
 if not reviewSnapshot then return nil end
 for _,row in ipairs(reviewSnapshot.saved) do if row.itemId==itemId then return row end end
end
local function loadReview()
 local ok,result=pcall(function() return remotes.GetReviewSnapshot:InvokeServer() end)
 if ok and type(result)=='table' and result.status=='ok' then reviewSnapshot=result return true end
 return false
end
local function loadHistory()
 local ok,result=pcall(function() return remotes.GetSkillHistorySnapshot:InvokeServer() end)
 if ok and type(result)=='table' and result.status=='ok' then historySnapshot=result return true end
 return false
end
local function mutateReview(payload)
 local ok,result=pcall(function() return remotes.MutateReview:InvokeServer(payload) end)
 if ok and type(result)=='table' and result.status=='ok' then reviewSnapshot=result refresh() return true end
 local message=ok and type(result)=='table' and result.message or 'Could not save. Please retry.'
 editorMessage.Text=message
 if not editor.Visible then
  if section=='Practice' then feedback.Text=message else sectionText.Text=message end
 end
 return false
end
local function clearEditor()
 for _,child in ipairs(editorBody:GetChildren()) do child:Destroy() end
 editorMessage.Text=''
 editor.Visible=true
end
local function editButton(name,value,x,y,w,h,color,callback)
 local b=button(editorBody,name,value,x,y,w,h,color) b.ZIndex=22
 b.Activated:Connect(callback)
 return b
end
local function editBox(name,value,placeholder,x,y,w,h,multiline)
 local box=make('TextBox',editorBody,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=C.cream,BorderSizePixel=0,Text=value or '',PlaceholderText=placeholder,ClearTextOnFocus=false,MultiLine=multiline==true,TextWrapped=true,TextSize=17,Font=Enum.Font.BuilderSans,TextColor3=C.ink,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=22})
 round(box,7)
 return box
end
local reasonNames={{'guessed','I guessed'},{'missed','I missed it'},{'tricky','It was tricky'},{'remember','Remember rule / word'},{'similar','More like this'}}
local function record()
 if not current then return nil end
 local r=records[current.itemId]
 if not r then r={strokes={},text='',marked=false} records[current.itemId]=r end
 return r
end
local function segment(a,b,parent)
 local toolScale=canvas:FindFirstAncestor('ScratchpadWindow') local factor=toolScale and toolScale:FindFirstChildWhichIsA('UIScale').Scale or 1 local size=canvas.AbsoluteSize/factor local aa=a*size local bb=b*size local d=bb-aa
 local line=frame(parent,'Stroke',(aa.X+bb.X)/2,(aa.Y+bb.Y)/2,math.max(d.Magnitude,3),3,C.ink)
 line.AnchorPoint=Vector2.new(.5,.5) line.Rotation=math.deg(math.atan2(d.Y,d.X)) round(line,2)
end
local function renderInk()
 ink:ClearAllChildren()
 local r=record()
 if r then for _,s in ipairs(r.strokes) do for k=2,#s do segment(s[k-1],s[k],ink) end end end
end
canvas:GetPropertyChangedSignal('AbsoluteSize'):Connect(renderInk)
local function finishStroke() drawing,last,stroke,activeInput=nil,nil,nil,nil end
local function setMode(mode)
 finishStroke() scratchMode=mode canvas.Visible=mode=='Draw' typed.Visible=mode=='Type' scratchKeys.Visible=mode=='Type' and notebookSubject=='M'
 draw.BackgroundColor3=mode=='Draw' and C.sage or C.cream typeButton.BackgroundColor3=mode=='Type' and C.sage or C.cream
 for _,b in ipairs({pen,eraser,undo,clear}) do b.Visible=mode=='Draw' end
end
refresh=function()
 local answering=state=='answering'
 header.Text=current and ((activeName or current.skillLabel)..' · '..current.position..' of '..current.total) or (activeName or 'SAT pilot practice')
 if current and current.scopeId=='adaptive:checkin' then header.Text='Starting-point check-in · '..(current.position<=12 and 'Math' or 'Reading & Writing')..' · '..((current.position-1)%12+1)..' of 12 · '..current.position..'/24 · Untimed' end
 skillCaption.Text=current and ('Skill: '..current.skillLabel..(current.selectionReason and ('\nWhy this question: '..current.selectionReason) or '')) or ''
 skillCaption.Visible=current~=nil
 stimulus.Text=current and (current.stimulusText or '') or ''
 stimulus.Visible=stimulus.Text~=''
 prompt.Text=current and current.stemText or (state=='complete' and 'Practice complete' or state=='loadError' and 'Could not load a question.' or 'Open a module to begin practice.')
 for i,b in ipairs(choices) do
  local c=current and current.choices and current.choices[i]
  b.Visible=c~=nil
  b.Active=answering
  b.Text=c and (c.id..'.  '..c.text) or ''
  b.BackgroundColor3=c and selected==c.id and C.sage or C.cream
 end
 answer.Visible=current~=nil and current.choices==nil
 answer.TextEditable=answering
 answerKeys.Visible=answer.Visible and answering
 mathInputTip.Visible=answerKeys.Visible
 scratchKeys.Visible=scratchMode=='Type' and notebookSubject=='M'
 typed.Position=UDim2.fromOffset(22,notebookSubject=='M' and 190 or 152)
 typed.Size=UDim2.fromOffset(422,notebookSubject=='M' and 324 or 362)
 hintButton.Visible=answering and current~=nil and current.hasHint==true
 hintButton.Text=current and (current.hintLevel or 0)>0 and ((current.hintLevel or 0)<(current.hintCount or 1) and ('Next hint · '..((current.hintLevel or 0)+1)..' of '..(current.hintCount or 1)) or 'Review final hint') or 'Need help? Start with a concept'
 local r=record()
 marked.Visible=current~=nil
 local saved=current and savedRow(current.itemId)
 marked:SetAttribute('SavedForReview',saved~=nil)
 marked.Text=saved and 'Saved for review ✓' or 'Save for review'
 marked.BackgroundColor3=saved and C.pink or C.cream
 local ready=current and (current.choices and selected~=nil or not current.choices and answer.Text:match('%S')~=nil)
 action.Active=state~='loading' and state~='submitting' and (not answering or ready==true)
 action.AutoButtonColor=action.Active
 action.Text=({idle='Start practice',loading='Loading...',submitting='Submitting...',answering='Check answer',feedback='Continue',loadError='Retry loading',submitError='Retry submission',complete='Back to modules'})[state]
 practiceStyle.refresh(current,selected,state,notebookSubject)
end
local function addEntry(textValue,order,callback)
 local b=button(entryScroll,'Entry'..order,textValue,0,0,100,100,C.cream)
 b.LayoutOrder=order b.TextSize=17 b.TextXAlignment=Enum.TextXAlignment.Left
 make('UIPadding',b,{PaddingLeft=UDim.new(0,16),PaddingRight=UDim.new(0,12)})
 make('UIStroke',b,{Color=C.line,Thickness=1})
 b.Activated:Connect(callback)
end
openSaveEditor=function(itemId)
 local row=savedRow(itemId)
 if not row then return end
 clearEditor()
 editorTitle.Text='Saved for review'
 editorHint.Text=row.skillLabel..' · Choose any reasons that fit. You can change these later.'
 local chosen={}
 for _,reason in ipairs(row.reasons or {}) do chosen[reason]=true end
 local chips={}
 for i,spec in ipairs(reasonNames) do
  local key=spec[1]
  local x=(i-1)%2*235
  local y=math.floor((i-1)/2)*48
  chips[key]=editButton('Reason'..key,spec[2],x,y,225,40,chosen[key] and C.sage or C.cream,function()
   chosen[key]=not chosen[key]
   chips[key].BackgroundColor3=chosen[key] and C.sage or C.cream
  end)
 end
 local note=editBox('ReviewNote',row.note,'Optional note: what should you revisit?',0,154,460,64,true)
 editButton('SaveReasons','Save details',0,233,145,45,C.sage,function()
  local reasons={}
  for _,spec in ipairs(reasonNames) do if chosen[spec[1]] then table.insert(reasons,spec[1]) end end
  if mutateReview({action='save',itemId=itemId,reasons=reasons,note=note.Text}) then
   editor.Visible=false if section=='Review' then showSection('Review') end
  end
 end)
 editButton('RemoveSaved','Remove',155,233,100,45,C.pink,function()
  if mutateReview({action='remove',itemId=itemId}) then editor.Visible=false if section=='Review' then showSection('Review') end end
 end)
 local add=editButton('AddToDeck','Add to deck',265,233,195,45,C.gold,function()
  pendingCardMode=nil pendingItemId=itemId reviewView='decks' editor.Visible=false showSection('Review')
 end)
 add.Visible=row.attempted==true
 if not row.attempted then editorMessage.Text='Answer this question before making a flashcard from it.' end
end
openDeckName=function(deckId)
 clearEditor()
 local deck
 if reviewSnapshot then for _,candidate in ipairs(reviewSnapshot.decks) do if candidate.id==deckId then deck=candidate break end end end
 editorTitle.Text=deck and 'Edit deck' or 'New flashcard deck'
 editorHint.Text='Give this collection a short name. Cards can be edited after you add them.'
 local name=editBox('DeckName',deck and deck.name or '','Deck name',0,10,460,48,false)
 editButton('SaveDeck',deck and 'Rename deck' or 'Create deck',0,80,220,45,C.sage,function()
  local oldIds={}
  if reviewSnapshot then for _,d in ipairs(reviewSnapshot.decks) do oldIds[d.id]=true end end
  if mutateReview({action=deck and 'renameDeck' or 'createDeck',deckId=deckId,name=name.Text}) then
   if not deck then
    for _,d in ipairs(reviewSnapshot.decks) do if not oldIds[d.id] then selectedDeckId=d.id break end end
   end
   editor.Visible=false reviewView=pendingItemId and 'decks' or selectedDeckId and 'cards' or 'decks' showSection('Review')
  end
 end)
 if deck then editButton('DeleteDeck','Delete deck',235,80,225,45,C.pink,function()
  if mutateReview({action='deleteDeck',deckId=deckId}) then selectedDeckId=nil editor.Visible=false reviewView='decks' showSection('Review') end
 end) end
end
openCardEditor=function(deckId,card)
 clearEditor()
 editorTitle.Text=card.id and 'Edit flashcard' or 'Write my own flashcard'
 editorHint.Text='Write a prompt that tests the idea, then the answer you want to recall.'
 label(editorBody,'FrontLabel','Front',0,0,460,25,17).ZIndex=22
 local front=editBox('CardFront',card.front,'Front of card',0,28,460,90,true)
 label(editorBody,'BackLabel','Back',0,128,460,25,17).ZIndex=22
 local backBox=editBox('CardBack',card.back,'Back of card',0,156,460,90,true)
 editButton('SaveCard','Save card',0,257,220,42,C.sage,function()
  if mutateReview({action=card.id and 'editCard' or 'createCard',deckId=deckId,cardId=card.id,front=front.Text,back=backBox.Text}) then editor.Visible=false showSection('Review') end
 end)
 if card.id then editButton('RemoveCard','Remove card',235,257,225,42,C.pink,function()
  if mutateReview({action='removeCard',deckId=deckId,cardId=card.id}) then editor.Visible=false showSection('Review') end
 end) end
end
local function startScope(scopeId,name)
 local ok,result=pcall(function() return remotes.SelectPracticeModule:InvokeServer(scopeId) end)
 if not ok or type(result)~='table' or result.status~='selected' then
  sectionText.Text=ok and type(result)=='table' and result.message or 'Could not open that module. Please retry.'
  return
 end
 activeScope,activeName=scopeId,name
 lastPracticeScope=scopeId
 state='idle'
 section='Practice' overlay.Visible=false showScratch=false
 loadItem() layout()
end
local function getCatalog()
 if catalog then return true end
 local ok,result=pcall(function() return remotes.GetPracticeCatalog:InvokeServer() end)
 if ok and type(result)=='table' and result.status=='catalog' then
  catalog=result.subjects catalogPositions=result.positions or {} lastPracticeScope=result.activeScope
  profilePersistent=result.persistent==true
  profileKind=result.profileKind or 'live'
  return true
 end
 sectionText.Text=ok and type(result)=='table' and result.message or 'Could not load practice modules. Please try again.'
 return false
end
local function progressText(scopeId,count)
 local completed=math.min(math.max((catalogPositions[scopeId] or 1)-1,0),count)
 if completed>0 then return completed..' of '..count..' completed' end
 return count..' questions'
end
local function scopeName(scopeId)
 if scopeId=='adaptive:checkin' then return 'Starting-point check-in',24 end
 for _,subject in ipairs(catalog or {}) do
  if scopeId=='subject:'..subject.id then return subject.name,subject.count end
  for _,domain in ipairs(subject.domains) do
   if scopeId=='domain:'..domain.id then return domain.name,domain.count end
   for _,skill in ipairs(domain.skills) do
    if scopeId=='skill:'..skill.id then return skill.name,skill.count end
   end
  end
 end
end
local function practicedSkills(skills)
 local practiced=0
 for _,skill in ipairs(skills) do
  local row=historySnapshot and historySnapshot.skills[skill.id]
  if row and row.attempts>0 then practiced=practiced+1 end
 end
 return practiced
end
showSection=function(name)
 if notebookSubject then
  if moduleView=='subjects' then moduleView='domains' end
  if progressView=='subjects' then progressView='domains' end
 end
 finishStroke() typed:ReleaseFocus() section=name overlay.Visible=name~='Practice'
 entryScroll.CanvasPosition=Vector2.zero
 entryScroll.Visible=true
 domainDashboard.clear()
 moduleBack.Visible=false modulePractice.Visible=false
 reviewInboxButton.Visible=name=='Review' reviewDecksButton.Visible=name=='Review' reviewActionButton.Visible=false
 for _,child in ipairs(entryScroll:GetChildren()) do if child:IsA('TextButton') then child:Destroy() end end
 if name=='Modules' then
  sectionTitle.Text='Practice modules'
  sectionText.Text=profilePersistent and
   ((profileKind=='studio-test' and 'Studio test profile. ' or '')..'Choose a section, content domain, or skill. Your place in each practice group is saved between sessions.') or
   'Choose a practice group. Saving is unavailable in this session; progress will reset after you leave.'
  if getCatalog() then
   if not profilePersistent then
    sectionText.Text='Choose a practice group. Saving is unavailable in this session; progress will reset after you leave.'
   end
   if lastPracticeScope=='adaptive:checkin' and (catalogPositions[lastPracticeScope] or 1)<=24 then
    sectionText.Text=sectionText.Text..'\nYour starting-point check-in is saved. Use Getting started in the backpack to resume.'
   end
   if moduleView=='subjects' then
    local resumeName,resumeCount=scopeName(lastPracticeScope)
    local offset=resumeName and 1 or 0
    if resumeName then
     addEntry('Resume '..resumeName..'\n'..progressText(lastPracticeScope,resumeCount),1,function()
      startScope(lastPracticeScope,resumeName)
     end)
    end
    for i,subject in ipairs(catalog) do
     local chosen=subject
     addEntry(chosen.name..'\n'..progressText('subject:'..chosen.id,chosen.count),i+offset,function()
      chosenSubject=chosen moduleView='domains' showSection('Modules')
     end)
    end
   elseif moduleView=='domains' and chosenSubject then
    sectionTitle.Text=chosenSubject.name
    sectionText.Text='Choose a domain to see its skills. Mastery levels use independent practice.'
    moduleBack.Visible=true moduleBack.Text='←  Back to backpack'
    modulePractice.Visible=true modulePractice.Text='Practice all '..chosenSubject.name
    if not historySnapshot then loadHistory() end
    entryScroll.Visible=false
    domainDashboard.show(chosenSubject,historySnapshot,function()
     startScope('adaptive:subject:'..chosenSubject.id,'Recommended '..chosenSubject.name)
    end,function(domain)
     chosenDomain=domain moduleView='skills' showSection('Modules')
    end)
   elseif moduleView=='skills' and chosenSubject and chosenDomain then
    sectionTitle.Text=chosenDomain.name
    sectionText.Text='Select a skill to see your progress and practice it.'
    moduleBack.Visible=true moduleBack.Text='←  '..chosenSubject.name
    modulePractice.Visible=true modulePractice.Text='Practice all '..chosenDomain.name
    if not historySnapshot then loadHistory() end
    domainDashboard.show(chosenSubject,historySnapshot,function()
     startScope('adaptive:domain:'..chosenDomain.id,'Recommended '..chosenDomain.name)
    end,nil,chosenDomain)
    for i,skill in ipairs(chosenDomain.skills) do
     local chosen=skill
     local row=historySnapshot and historySnapshot.skills[chosen.id]
     local status=DomainDashboard.skillStatus(row,historySnapshot~=nil)
     addEntry(chosen.name..'\n'..status,i,function()
      fromModuleSkill=true
      progressSubject=chosenSubject progressDomain=chosenDomain progressSkillId=chosen.id progressView='detail'
      showSection('Progress')
     end)
    end
   end
  else
   addEntry('Retry loading modules',1,function() showSection('Modules') end)
  end
 elseif name=='Review' then
  reviewInboxButton.BackgroundColor3=reviewView=='inbox' and C.sage or C.cream
  reviewDecksButton.BackgroundColor3=reviewView~='inbox' and C.sage or C.cream
  if not reviewSnapshot and not loadReview() then
   sectionTitle.Text='Review unavailable'
   sectionText.Text='Could not load your Review inbox. Please retry.'
   addEntry('Retry loading Review',1,function() showSection('Review') end)
  elseif reviewView=='inbox' then
   sectionTitle.Text='Review inbox'
   sectionText.Text=reviewSnapshot.persistent and ((reviewSnapshot.profileKind=='studio-test' and 'Studio test profile. ' or '')..'Saved questions stay here across sessions. Choose a question to edit its reasons or add it to a flashcard deck.') or
    (reviewSnapshot.persistenceMessage or 'Review saving is unavailable in this session. Rejoin and try again.')
   local visibleRows={}
   for _,row in ipairs(reviewSnapshot.saved) do
    if not notebookSubject or notebookSubject=='RW' and row.skillId:sub(1,3)=='RW-' or notebookSubject=='M' and row.skillId:sub(1,2)=='M-' then
     table.insert(visibleRows,row)
    end
   end
   if #visibleRows==0 then addEntry('No saved questions in this notebook yet. Save one while practicing.',1,function() end) end
   for i,row in ipairs(visibleRows) do
    local chosen=row
    local reasons=#chosen.reasons>0 and table.concat(chosen.reasons,', ') or 'No reason yet'
    addEntry(chosen.skillLabel..'  ·  '..reasons..'\n'..chosen.stemText:sub(1,95),i,function() openSaveEditor(chosen.itemId) end)
   end
  elseif reviewView=='decks' then
   sectionTitle.Text=pendingItemId and 'Choose a deck' or 'Flashcard decks'
   sectionText.Text=pendingItemId and 'Select a deck for your flashcard, or make a new deck.' or 'Your flashcard decks are shared between both notebooks. Open a deck to edit its cards.'
   reviewActionButton.Visible=true reviewActionButton.Text='New deck'
   if #reviewSnapshot.decks==0 then addEntry('No decks yet. Create one to organize your cards.',1,function() end) end
   for i,deck in ipairs(reviewSnapshot.decks) do
    local chosen=deck
    addEntry(chosen.name..'\n'..#chosen.cards..' cards',i,function()
     selectedDeckId=chosen.id
     if pendingItemId then
      if pendingCardMode=='own' then
       pendingItemId=nil pendingCardMode=nil reviewView='cards' showSection('Review') openCardEditor(chosen.id,{front='',back=''}) return
      end
      if not mutateReview({action=pendingCardMode=='definition' and 'addDefinition' or 'addCard',deckId=chosen.id,itemId=pendingItemId}) then return end
      pendingCardMode=nil
      pendingItemId=nil
     end
     reviewView='cards' showSection('Review')
    end)
   end
  elseif reviewView=='cards' then
   local deck
   for _,candidate in ipairs(reviewSnapshot.decks) do if candidate.id==selectedDeckId then deck=candidate break end end
   if not deck then reviewView='decks' showSection('Review') return end
   sectionTitle.Text=deck.name
   sectionText.Text='Tap a card to edit its front and back. The original SAT question remains in your Review inbox.'
   reviewActionButton.Visible=true reviewActionButton.Text='Edit deck'
   addEntry('+ Write my own flashcard',1,function() openCardEditor(deck.id,{front='',back=''}) end)
   for i,card in ipairs(deck.cards) do
    local chosen=card
    addEntry(chosen.front:sub(1,130)..'\nTap to edit',i+1,function() openCardEditor(deck.id,chosen) end)
   end
  end
 elseif name=='Progress' then
  if not getCatalog() or not historySnapshot and not loadHistory() then
   sectionTitle.Text='Skill history unavailable'
   sectionText.Text='Could not load your skill history. Please retry.'
   addEntry('Retry loading skill history',1,function() showSection('Progress') end)
  elseif progressView=='subjects' then
   sectionTitle.Text='Skill history'
   sectionText.Text='Explore practice by SAT section, content domain, and skill. Counts include all attempts; detailed history shows the latest 20 for each skill.'
   for i,subject in ipairs(catalog) do
    local chosen=subject
    local practiced,total=0,0
    for _,domain in ipairs(chosen.domains) do practiced=practiced+practicedSkills(domain.skills) total=total+#domain.skills end
    addEntry(chosen.name..'\n'..practiced..' of '..total..' skills practiced',i,function()
     progressSubject=chosen progressView='domains' showSection('Progress')
    end)
   end
  elseif progressView=='domains' and progressSubject then
   sectionTitle.Text=progressSubject.name
   sectionText.Text='Select a content domain to see its skills and practice history.'
   moduleBack.Visible=true moduleBack.Text='←  Back to backpack'
   for i,domain in ipairs(progressSubject.domains) do
    local chosen=domain
    addEntry(chosen.name..'\n'..practicedSkills(chosen.skills)..' of '..#chosen.skills..' skills practiced',i,function()
     progressDomain=chosen progressView='skills' showSection('Progress')
    end)
   end
  elseif progressView=='skills' and progressDomain then
   sectionTitle.Text=progressDomain.name
   sectionText.Text='Choose a skill to see all-time counts and its recent practice attempts.'
   moduleBack.Visible=true moduleBack.Text='←  '..progressSubject.name
   for i,skill in ipairs(progressDomain.skills) do
    local chosen=skill
    local row=historySnapshot.skills[chosen.id]
    local count=row and row.attempts or 0
    local correct=row and row.correct or 0
    addEntry(chosen.name..'\n'..(count==0 and 'Not practiced yet' or correct..' correct of '..count..' attempts'),i,function()
     progressSkillId=chosen.id progressView='detail' showSection('Progress')
    end)
   end
  elseif progressView=='detail' and progressSkillId then
   local row=historySnapshot.skills[progressSkillId]
   if not row then progressView='skills' showSection('Progress') return end
   sectionTitle.Text=row.skillLabel
   local level=DomainDashboard.skillStatus(row,true)
   sectionText.Text='Mastery: '..level..(row.masteryEstimate and '' or ' · 3 independent SAT-format attempts to rate')..
    '\nAll attempts: '..row.correct..'/'..row.attempts..' correct  ·  Independent: '..row.independentAttempts..
    '\nSAT-format evidence: '..row.satEligibleCorrect..'/'..row.satEligibleAttempts..' correct  ·  Hints: '..row.hintedAttempts..
    '\nRecent independent SAT: '..row.recentEligibleCorrect..'/'..row.recentEligible..' correct'..
    (historySnapshot.historyBackfilled and '\nEarlier details may be incomplete.' or '')
   moduleBack.Visible=true moduleBack.Text='←  Skills'
   modulePractice.Visible=true modulePractice.Text='Practice this skill'
   if #row.recent==0 then addEntry('No attempts recorded for this skill yet.',1,function() end) end
   for i,attempt in ipairs(row.recent) do
    local date=attempt.answeredAt and attempt.answeredAt>0 and os.date('%b %d',attempt.answeredAt) or 'Earlier'
    local condition=attempt.hintUsed and ('Hint level '..(attempt.hintLevel or 1)) or attempt.satEligible and 'First independent' or 'Repeat / other'
    addEntry(date..'  ·  '..(attempt.correct and 'Correct' or 'Incorrect')..'  ·  '..condition..
     '\n'..attempt.itemId..'  ·  '..(attempt.responseFormat or 'unknown'),i,function() end)
   end
  end
 end
 layout()
end
layout=function()
 local v=shade.AbsoluteSize
 local stacked=section=='Practice' and v.Y>v.X
 narrow=v.X<760 and not stacked
 menuScale.Scale=math.min(1,(v.X-24)/714,(v.Y-24)/626)
 if treeView then treeView.Layout(v) end
 local w=stacked and 760 or narrow and 510 or 1000
 local h=stacked and 1150 or 670
 scale.Scale=math.min(1,(v.X-20)/(w+64),(v.Y-72)/(h+104))
 book.Size=UDim2.fromOffset(w,h) pages.Size=UDim2.fromOffset(w-20,h-60)
 left.Size=UDim2.fromOffset(469,574) right.Size=UDim2.fromOffset(469,574)
 left.Position=UDim2.fromOffset(23,58)
 for i,cap in ipairs(corners) do cap.Position=UDim2.fromOffset((i==1 or i==3) and 5 or w-32,i<=2 and 47 or 626) end
 left.Visible=section=='Practice' and (not narrow or not showScratch) right.Visible=section=='Practice' and (not narrow or showScratch)
 right.Position=UDim2.fromOffset(narrow and 23 or 508,58)
 seam.Visible=section=='Practice' and not narrow book.Ribbon.Position=UDim2.fromOffset(narrow and 245 or 484,632)
 close.Position=UDim2.fromOffset(w-118,8) badge.Visible=not narrow
 overlay.Size=UDim2.fromOffset(w-46,574)
 local modules=section=='Modules'
 sectionTitle.Size=UDim2.fromOffset(w-100,45)
 sectionText.Position=UDim2.fromOffset(26,modules and 70 or 80)
 sectionText.Size=UDim2.fromOffset(w-100,modules and 64 or 108)
 sectionText.TextSize=section=='Progress' and progressView=='detail' and 17 or 19
 local toolbarY=modules and 140 or 182
 moduleBack.Position=UDim2.fromOffset(26,toolbarY)
 moduleBack.Size=UDim2.fromOffset(narrow and 124 or 210,42)
 modulePractice.Position=UDim2.fromOffset(narrow and 162 or 248,toolbarY)
 modulePractice.Size=UDim2.fromOffset(narrow and w-262 or w-348,42)
 if modules and moduleView=='domains' then sectionTitle.Size=UDim2.fromOffset(w-217,45) end
 domainDashboard.layout(w-100,narrow)
 reviewActionButton.Position=UDim2.fromOffset(narrow and 326 or w-264,182)
 reviewActionButton.Size=UDim2.fromOffset(narrow and 136 or 236,42)
 reviewInboxButton.Size=UDim2.fromOffset(narrow and 138 or 210,42)
 reviewDecksButton.Position=UDim2.fromOffset(narrow and 174 or 248,182)
 reviewDecksButton.Size=UDim2.fromOffset(narrow and 138 or 210,42)
 local hasToolbar=section=='Review' or section=='Modules' and moduleView~='subjects' or
  section=='Progress' and progressView~='subjects'
 local entryTop
 if modules then entryTop=moduleView=='skills' and 298 or hasToolbar and 195 or 141
 else entryTop=hasToolbar and 238 or 188 end
 local entryWidth=w-100
 entryScroll.Position=UDim2.fromOffset(26,entryTop)
 entryScroll.Size=UDim2.fromOffset(entryWidth,(modules and 552 or 538)-entryTop)
 local columns=section=='Review' and (narrow and 1 or 2) or
  section=='Progress' and progressView=='detail' and 1 or
  narrow and 1 or
  (section=='Progress' and progressView=='skills' or section=='Modules' and moduleView=='skills') and 3 or 2
 local cardHeight
 if modules then cardHeight=narrow and 58 or moduleView=='skills' and 82 or 74
 else
  cardHeight=section=='Review' and 105 or section=='Progress' and progressView=='detail' and 76 or
   narrow and 80 or section=='Progress' and progressView=='skills' and 116 or 102
 end
 cardGrid.FillDirectionMaxCells=columns
 cardGrid.CellSize=UDim2.fromOffset(math.floor((entryWidth-16-(columns-1)*12)/columns),cardHeight)
 for i,name in ipairs({'Modules','Practice','Review','Progress'}) do tabs[name].Position=UDim2.fromOffset(22+(i-1)*(narrow and 92 or 143),8) tabs[name].Size=UDim2.fromOffset(narrow and 86 or 135,38) end
 narrowSwitch.Visible=narrow and section=='Practice' narrowSwitch.Position=UDim2.fromOffset(150,680) narrowSwitch.Text=showScratch and 'Show question' or 'Show scratchpad'
 for i=1,3 do book['PageEdge'..i].Size=UDim2.fromOffset(w-44,1) end
 for i=1,3 do book['PageEdge'..i].Position=UDim2.fromOffset(22,h-24+i*3) end
 ribbon.Visible=not stacked seam.Visible=section=='Practice' and not narrow and not stacked
 practiceStyle.layout(narrow,showScratch,section=='Practice',stacked)
end
local function openBackpack()
 logUI('backpack_open')
 practiceStyle.closeTools()
 finishStroke() typed:ReleaseFocus() answer:ReleaseFocus() editor.Visible=false
 shade.Visible=true launch.Visible=false book.Visible=false menu.Visible=true
 if treeView then treeView.Close() end
 blur.Size=18 blur.Enabled=true
 layout()
end
local function closeBackpack()
 logUI('backpack_close')
 practiceStyle.closeTools()
 menu.Visible=false book.Visible=false shade.Visible=false launch.Visible=true
 if treeView then treeView.Close() end
 blur.Size=0 blur.Enabled=false
end
local function openNotebook(subjectId)
 logUI('notebook_open',subjectId)
 if not getCatalog() then
  book.Visible=true menu.Visible=false showSection('Modules') return
 end
 local subject
 for _,candidate in ipairs(catalog) do if candidate.id==subjectId then subject=candidate break end end
 if not subject then return end
 if notebookSubject~=subjectId then
  state,current,selected,retryPayload='idle',nil,nil,nil
  activeScope,activeName=nil,nil
  practiceFeedback.clear()
 answer.Text='' hintText.Text='' feedback.Text='' FigureRenderer.render(figure,nil)
 end
 notebookSubject=subjectId chosenSubject=subject chosenDomain=nil moduleView='domains'
 progressSubject=subject progressDomain=nil progressSkillId=nil progressView='domains'
 fromModuleSkill=false
 book.BackgroundColor3=subjectId=='RW' and C.purple or C.teal
 badge.Text=subject.name..(profileKind=='studio-test' and ' · Studio test' or ' notebook')
 menu.Visible=false book.Visible=true
 showSection(section=='Practice' and not activeScope and 'Modules' or section)
 refresh()
end
moduleBack.Activated:Connect(function()
 if section=='Progress' then
  if progressView=='detail' and fromModuleSkill then
   fromModuleSkill=false
   progressView='domains'
   showSection('Modules')
   return
  end
  if progressView=='detail' then progressView='skills'
  elseif progressView=='skills' then progressView='domains'
  else openBackpack() return end
  showSection('Progress')
 else
  if moduleView=='skills' then moduleView='domains' else openBackpack() return end
  showSection('Modules')
 end
end)
modulePractice.Activated:Connect(function()
 if section=='Progress' and progressView=='detail' and progressSkillId then
  startScope('skill:'..progressSkillId,historySnapshot.skills[progressSkillId].skillLabel)
 elseif moduleView=='skills' and chosenDomain then
  startScope('domain:'..chosenDomain.id,chosenDomain.name)
 elseif moduleView=='domains' and chosenSubject then
  startScope('subject:'..chosenSubject.id,chosenSubject.name)
 end
end)
reviewInboxButton.Activated:Connect(function() pendingItemId=nil pendingCardMode=nil reviewView='inbox' showSection('Review') end)
reviewDecksButton.Activated:Connect(function() pendingItemId=nil pendingCardMode=nil reviewView='decks' showSection('Review') end)
reviewActionButton.Activated:Connect(function()
 if reviewView=='cards' then openDeckName(selectedDeckId) else openDeckName(nil) end
end)
editorClose.Activated:Connect(function() editor.Visible=false end)
loadItem=function()
 if not activeScope then showSection('Modules') return end
 state,current,selected,retryPayload='loading',nil,nil,nil
 practiceFeedback.clear()
 answer.Text='' hintText.Text='' feedback.Text='' FigureRenderer.render(figure,nil) refresh()
 local ok,result=pcall(function() return remotes.RequestItem:InvokeServer() end)
 if not ok or type(result)~='table' or (result.status~='item' and result.status~='complete') then
  state='loadError' feedback.Text=ok and type(result)=='table' and result.message or 'Connection problem. Please retry.'
 elseif result.status=='complete' then
  state='complete' practiceFeedback.complete(result)
 else
  if result.scopeId=='adaptive:checkin' then
   notebookSubject=result.position<=12 and 'M' or 'RW'
   for _,candidate in ipairs(catalog or {}) do if candidate.id==notebookSubject then chosenSubject=candidate break end end
   book.BackgroundColor3=notebookSubject=='RW' and C.purple or C.teal
   badge.Text=notebookSubject=='RW' and 'Reading & Writing · Check-in' or 'Math · Check-in'
  end
  current,state=result,'answering'
  practiceFeedback.hint(result.hintContent)
  if not reviewSnapshot then loadReview() end
  local r=record() r.position=result.position r.skillLabel=result.skillLabel r.stemText=result.stemText
  typed.Text=r.text or ''
  FigureRenderer.render(figure,result.figureId)
 end
 scroll.CanvasPosition=Vector2.new(0,0) renderInk() refresh()
end
submit=function()
 if state~='answering' and state~='submitError' then return end
 if not retryPayload then
  local response=current.choices and selected or answer.Text
  if not response or not response:match('%S') then return end
  retryPayload={attemptId=current.attemptId,response=response}
 end
 state='submitting' feedback.Text='' refresh()
 local ok,result=pcall(function() return remotes.SubmitAnswer:InvokeServer(retryPayload) end)
 if not ok or type(result)~='table' then
  state='submitError' feedback.Text='Connection problem. Retry to retrieve the result for this same answer.'
 elseif result.status=='scored' then
  state='feedback' record().result=result
  historySnapshot=nil
  catalogPositions[activeScope]=current.position+1
  lastPracticeScope=activeScope
  feedback.Text='' practiceFeedback.result(result)
  retryPayload=nil
 elseif result.status=='invalid_input' then
  state='answering' retryPayload=nil feedback.Text=result.message
 elseif result.status=='stale_attempt' then
  state='loadError' feedback.Text=result.message
 else
  state='submitError' feedback.Text=result.message or 'Please retry shortly.'
 end
 refresh()
 if state=='feedback' then task.defer(function() scroll.CanvasPosition=Vector2.new(0,math.max(0,practiceFeedback.Panel.AbsolutePosition.Y-scroll.AbsolutePosition.Y+scroll.CanvasPosition.Y)) end) end
end
for i,b in ipairs(choices) do b.Activated:Connect(function() if state=='answering' then selected=current.choices[i].id refresh() end end) end
answer:GetPropertyChangedSignal('Text'):Connect(function() if state=='answering' then refresh() end end)
answer.FocusLost:Connect(function(enter) if enter and state=='answering' then submit() end end)
hintButton.Activated:Connect(function()
 if state~='answering' or not current then return end
 local pending=current
 local level=math.min((current.hintLevel or 0)+1,current.hintCount or 1)
 local ok,result=pcall(function() return remotes.RequestHint:InvokeServer(pending.attemptId,level) end)
 if current~=pending or state~='answering' then return end
 if ok and type(result)=='table' and result.status=='hint' then
  current.hintUsed=true current.hintLevel=math.max(current.hintLevel or 0,result.level or 1)
  hintText.Text='' practiceFeedback.hint(result)
 else hintText.Text='Hint unavailable. Please try again.' end
 refresh()
 task.spawn(function()
  -- Wait for automatic text sizing before revealing the start of the help panel.
  local run=game:GetService('RunService')
  run.RenderStepped:Wait();run.RenderStepped:Wait()
  if current~=pending or state~='answering' then return end
  local target=practiceFeedback.HintPanel.Visible and practiceFeedback.HintPanel or hintText
  local factor=scale.Scale
  local y=scroll.CanvasPosition.Y+(target.AbsolutePosition.Y-scroll.AbsolutePosition.Y)/factor
  scroll.CanvasPosition=Vector2.new(0,math.max(0,y))
 end)
end)
marked.Activated:Connect(function()
 if not current then return end
 if savedRow(current.itemId) then openSaveEditor(current.itemId) return end
 if mutateReview({action='save',itemId=current.itemId,reasons={},note=''}) then openSaveEditor(current.itemId) end
end)
action.Activated:Connect(function()
 if state=='answering' or state=='submitError' then submit()
 elseif state=='complete' then showSection('Modules')
 elseif state=='idle' or state=='loadError' or state=='feedback' then loadItem() end
end)
back.Activated:Connect(function() showSection('Modules') end)
for name,b in pairs(tabs) do b.Activated:Connect(function()
 logUI('tab_open',name)
 if name=='Progress' then fromModuleSkill=false end
 if name=='Practice' and not activeScope then showSection('Modules') return end
 if name=='Practice' and state=='idle' then loadItem() end
 showSection(name)
end) end
draw.Activated:Connect(function() setMode('Draw') end) typeButton.Activated:Connect(function() setMode('Type') end)
typed:GetPropertyChangedSignal('Text'):Connect(function() local r=record() if r then r.text=typed.Text end end)
pen.Activated:Connect(function() tool='Pen' pen.BackgroundColor3=C.sage eraser.BackgroundColor3=C.cream end)
eraser.Activated:Connect(function() tool='Eraser' eraser.BackgroundColor3=C.sage pen.BackgroundColor3=C.cream end)
undo.Activated:Connect(function() local r=record() if r then table.remove(r.strokes) renderInk() end end)
clear.Activated:Connect(function() local r=record() if r then r.strokes={} renderInk() end end)
local function point(input)
 local p=Vector2.new(input.Position.X,input.Position.Y)-canvas.AbsolutePosition local sz=canvas.AbsoluteSize
 return Vector2.new(math.clamp(p.X/sz.X,0,1),math.clamp(p.Y/sz.Y,0,1))
end
local function erase(p)
 local r=record() if not r then return end
 for i=#r.strokes,1,-1 do for _,q in ipairs(r.strokes[i]) do if ((p-q)*Vector2.new(422,362)).Magnitude<18 then table.remove(r.strokes,i) renderInk() return end end end
end
canvas.InputBegan:Connect(function(input)
 if not current or (input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch) then return end
 drawing=true activeInput=input last=point(input)
 if tool=='Eraser' then erase(last) else stroke={last,last} table.insert(record().strokes,stroke) segment(last,last,ink) end
end)
UIS.InputChanged:Connect(function(input)
 if not drawing then return end
 if input.UserInputType~=Enum.UserInputType.MouseMovement and input~=activeInput then return end
 local p=point(input)
 if tool=='Eraser' then erase(p) elseif stroke and #stroke<1500 and (p-last).Magnitude>.002 then table.insert(stroke,p) segment(last,p,ink) last=p end
end)
UIS.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input==activeInput then finishStroke() end end)
narrowSwitch.Activated:Connect(function() finishStroke() showScratch=not showScratch layout() end)
launch.Activated:Connect(openBackpack)
menuClose.Activated:Connect(closeBackpack)
readingCard.Activated:Connect(function() openNotebook('RW') end)
mathCard.Activated:Connect(function() openNotebook('M') end)
local returnToAtlas=false
treeView=require(script.Parent.SkillTreeView).new(shade,openBackpack,function(scopeId,name,subjectId)
 treeView.Close()
 openNotebook(subjectId)
 startScope(scopeId,name)
 returnToAtlas=true close.Text='← Island'
end)
local function openPersonalMap()
 openBackpack()
 menu.Visible=false book.Visible=false treeView.Open() layout()
end
mapCard.Activated:Connect(openPersonalMap)
game:GetService('ProximityPromptService').PromptTriggered:Connect(function(prompt,triggeringPlayer)
 if triggeringPlayer and triggeringPlayer~=player then return end
 if prompt.Name~='OpenLearningMap' or prompt:GetAttribute('OpensPersonalSkillMap')~=true then return end
 local globe=prompt:FindFirstAncestor('LearningGlobe')
 if not globe or not globe:IsDescendantOf(workspace) then return end
 openPersonalMap()
end)
close.Activated:Connect(function() if returnToAtlas then returnToAtlas=false close.Text='Close' openPersonalMap() else openBackpack() end end)
workspace.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(layout)
refresh() setMode('Draw') layout()


practiceFeedback.onCard(function(mode)
 if not current or not current.hintUsed then return end
 pendingItemId=current.itemId pendingCardMode=mode reviewView='decks'
 showSection('Review')
end)


local welcomeNavigate=make('BindableEvent',gui,{Name='WelcomeNavigate'})
welcomeNavigate.Event:Connect(function(recommendation)
 if type(recommendation)~='table' then return end
 openBackpack()
 if recommendation.subject~='RW' and recommendation.subject~='M' then return end
 if recommendation.kind=='notebook' then
  section='Modules'
  openNotebook(recommendation.subject)
 elseif recommendation.kind=='practice' then
  openNotebook(recommendation.subject)
  startScope(recommendation.scope or ('adaptive:subject:'..recommendation.subject),recommendation.label)
 end
end)
welcomeButton.Activated:Connect(function()
 local welcome=playerGui:FindFirstChild('LearnerWelcome')
 local event=welcome and welcome:FindFirstChild('OpenWelcome')
 if event then closeBackpack();event:Fire() end
end)

local exportButton=button(menu,'ExportData','Export my study data',25,500,600,38,C.sage)
local exportPane=frame(shade,'DataExport',0,0,650,500,C.paper)
exportPane.AnchorPoint=Vector2.new(.5,.5);exportPane.Position=UDim2.fromScale(.5,.5);exportPane.Visible=false;exportPane.ZIndex=30
local exportScale=make('UIScale',exportPane,{Scale=1})
Theme.walnutPanel(exportPane)
local exportTitle=label(exportPane,'Title','Study data export',20,15,500,32,24)
local exportStatus=label(exportPane,'Status','',20,57,610,66,15)
local exportBox=make('TextBox',exportPane,{Name='JSON',Position=UDim2.fromOffset(20,134),Size=UDim2.fromOffset(610,298),MultiLine=true,ClearTextOnFocus=false,TextEditable=false,TextWrapped=true,TextSize=13,Font=Enum.Font.BuilderSans,TextColor3=C.ink,BackgroundColor3=C.cream,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,Text=''})
button(exportPane,'Close','Close',510,450,120,34,C.gold).Activated:Connect(function() exportPane.Visible=false;menu.Visible=true end)
local controls={}
local revision=0
local function reset(title)
 revision+=1
 for _,o in ipairs(controls) do o:Destroy() end
 table.clear(controls)
 exportTitle.Text=title
 exportStatus.Text=''
 exportBox.Text=''
 exportBox.Visible=false
end
local function action(title,x,y,w,fn)
 local b=button(exportPane,'Option',title,x,y,w,42,C.cream)
 table.insert(controls,b)
 b.Activated:Connect(fn)
 return b
end
local function copyControl()
 action('Select for copy',20,445,170,function()
  exportBox:CaptureFocus()
  exportBox.CursorPosition=#exportBox.Text+1
  exportBox.SelectionStart=1
 end)
end
local choose
local function records()
 reset('Learning records')
 local request=revision
 action('‹ Export options',205,445,160,choose)
 exportStatus.Text='Preparing your learning records…'
 local ok,result=pcall(function() return remotes:WaitForChild('ExportStudyData'):InvokeServer() end)
 if revision~=request then return end
 if ok and result and result.status=='ok' then
  exportBox.Visible=true
  exportBox.Text=result.json
  exportStatus.Text=(result.saveConfirmed and 'Save confirmed. ' or 'Save unconfirmed. ')..'Select for copy, press Cmd/Ctrl+C, and save as a .json file.'
  copyControl()
 else exportStatus.Text='Export unavailable. Finish any active check and retry.' end
end
local paper=require(script.Parent.WorksheetWizard).new(shade,remotes:WaitForChild('ExportWorksheet'),function()
 exportPane.Visible=true
 choose()
end)
local function openWorksheet()
 exportPane.Visible=false
 paper()
end
choose=function()
 reset('Export')
 action('Printable practice test',20,145,295,openWorksheet)
 action('Learning records (.json)',335,145,295,records)
end
exportButton.Text='Export…'
exportButton.Activated:Connect(function()
 exportScale.Scale=math.min(1,(shade.AbsoluteSize.X-80)/650,(shade.AbsoluteSize.Y-80)/500)
 menu.Visible=false
 exportPane.Visible=true
 choose()
end)
