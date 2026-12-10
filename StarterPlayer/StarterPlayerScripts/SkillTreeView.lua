-- Illustrated Learning Atlas and all labels and evidence remain native controls
local Tween=game:GetService('TweenService')
local RS=game:GetService('ReplicatedStorage')
local remotes=RS:WaitForChild('Remotes')
local Mastery=require(script.Parent.MasteryDisplay)
local View={}
local cream=Color3.fromRGB(246,234,208)
local ink=Color3.fromRGB(40,49,43)
local sage=Color3.fromRGB(91,132,111)
local muted=Color3.fromRGB(104,100,83)
local artwork={RW='rbxassetid://115546129504009',M='rbxassetid://113997012401014'}
-- Coordinates are in the 870 × 535 map, including its horizontal image padding
local regions={
 CS={195,180}, II={610,170}, SEC={175,396}, EOI={605,405},
 ALG={275,133}, ADV={621,155}, GEO={665,377}, PSDA={263,380},
}
local colors={Color3.fromRGB(158,193,151),Color3.fromRGB(151,197,224),Color3.fromRGB(235,186,98),Color3.fromRGB(231,163,177)}
local order={RW={'CS','II','SEC','EOI'},M={'ALG','ADV','GEO','PSDA'}}
local descriptions={CS='Explore how passages are built, how words work in context, and how texts connect.',II='Find evidence, interpret details, and draw conclusions from texts and data.',SEC='Explore sentence structure, usage, and punctuation.',EOI='Develop ideas and connect them clearly and effectively.',ALG='Explore linear equations, inequalities, and systems.',ADV='Explore nonlinear equations, expressions, and functions.',GEO='Explore shapes, measurement, angles, and trigonometry.',PSDA='Explore ratios, statistics, probability, and data.'}
local function make(c,p,t) local o=Instance.new(c) for k,v in pairs(t) do o[k]=v end o.Parent=p return o end
local function frame(p,n,x,y,w,h,c) return make('Frame',p,{Name=n,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=c or cream,BorderSizePixel=0}) end
local function rounded(o,r) make('UICorner',o,{CornerRadius=UDim.new(0,r or 18)}) return o end
local function raised(o)
 rounded(o) make('UIStroke',o,{Color=Color3.fromRGB(187,163,123),Transparency=.45,Thickness=1.5})
 make('UIGradient',o,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(233,222,198)),Rotation=90}) return o
end
local function text(p,n,t,x,y,w,h,s,b)
 return make('TextLabel',p,{Name=n,Text=t,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,TextColor3=ink,TextSize=s or 17,Font=b and Enum.Font.BuilderSansBold or Enum.Font.BuilderSans,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(p,n,t,x,y,w,h,c)
 local b=raised(make('TextButton',p,{Name=n,Text=t,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=c or cream,BorderSizePixel=0,TextColor3=ink,TextSize=18,Font=Enum.Font.BuilderSansMedium,TextWrapped=true})) return b
end
local function bar(p,n,x,y,w,h) local track=rounded(frame(p,n,x,y,w,h,Color3.fromRGB(222,205,174)),h/2) local fill=rounded(frame(track,'Fill',0,0,0,h,sage),h/2) return fill end
local function masteryScale(parent,x,y,width,height,level)
 local group=frame(parent,'MasteryScale',x,y,width,height)
 group.BackgroundTransparency=1
 local w=(width-8)/3
 for i=1,3 do
  rounded(frame(group,'Stage'..i,(i-1)*(w+4),0,w,height,i<=level and sage or Color3.fromRGB(216,198,166)),height/2)
 end
 return group
end
function View.new(shade,onClose,onPractice)
 local panel=raised(frame(shade,'SkillTree',0,0,1400,830)) panel.AnchorPoint=Vector2.new(.5,.5) panel.Position=UDim2.fromScale(.5,.5) panel.Visible=false
 local scale=make('UIScale',panel,{Scale=1})
 text(panel,'Title','LEARNING ATLAS',32,20,620,40,29,true)
 local breadcrumb=text(panel,'Breadcrumb','SAT sections   ›   Content domains   ›   Individual skills',34,65,650,25,15)
 local close=button(panel,'Close','Close',1270,24,102,46,sage) close.TextColor3=Color3.fromRGB(255,249,233) close.Activated:Connect(onClose)
 local totalFill=bar(panel,'OverallProgress',955,27,285,12)
 local summary=text(panel,'Summary','Loading your evidence…',955,46,300,40,14)
 local rw=button(panel,'ReadingWriting','Reading & Writing',32,105,235,48,sage)
 local mathTab=button(panel,'Math','Math',280,105,180,48)
 local map=frame(panel,'IslandMap',20,160,870,535) map.BackgroundTransparency=1 map.ClipsDescendants=true
 local landscape=make('ImageLabel',map,{Name='Landscape',Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Image=artwork.RW,ScaleType=Enum.ScaleType.Fit})
 local nodes=frame(map,'Landmarks',0,0,870,535) nodes.BackgroundTransparency=1
 local back=button(panel,'AllIslands','← All islands',610,105,280,48) back.Visible=false
 local side=raised(frame(panel,'Details',920,108,452,592))
 local heading=text(side,'Heading','Explore your atlas',24,20,404,64,27,true)
 local subtitle=text(side,'Subtitle','',24,87,404,30,16)
 local description=text(side,'Description','Select an island to explore its skills.',24,126,404,72,17)
 local evidence=text(side,'Evidence','',24,208,404,68,16,true)
 local domainScale
 local skillsHeading=text(side,'SkillsHeading','Skills in this domain',24,313,404,27,17,true)
 local list=make('ScrollingFrame',side,{Name='SkillList',Position=UDim2.fromOffset(24,350),Size=UDim2.fromOffset(404,158),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),ScrollBarThickness=5,ScrollBarImageColor3=sage})
 local detailBack=button(side,'BackToSkills','Back to skills',282,86,146,32)
 detailBack.TextSize=14
 detailBack.Visible=false
 local analysis=make('ScrollingFrame',side,{Name='SkillAnalysis',Position=UDim2.fromOffset(24,126),Size=UDim2.fromOffset(404,383),
  BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
  ScrollBarThickness=5,ScrollBarImageColor3=sage,Visible=false})
 local practice=button(side,'PracticeSelected','Choose a domain',24,526,404,48,sage) practice.TextColor3=Color3.fromRGB(255,249,233)
 local bottom=frame(panel,'DomainNavigation',24,718,1352,88) bottom.BackgroundTransparency=1
 local status=text(panel,'Status','Select an island or a domain card to explore.',32,695,870,22,14) status.TextColor3=muted
 local history,catalog={},{}
 local historySnapshot
 local subject='RW'
 local selected,selectedSkill=nil,nil
 local generation=0
 local domainList={}
 local selectDomain,selectSkill,render,enterIsland,drawMarkers
 local focused=false
 local transition=0
 local activeTween
 local markers={}
 local resumeDomain,resumeSkill
 local function resetMap()
  transition+=1 if activeTween then activeTween:Cancel() end
  focused=false back.Visible=false markers={}
  landscape.Image=artwork[subject] landscape.ImageTransparency=0 landscape.Size=UDim2.fromScale(1,1) landscape.Position=UDim2.new()
  breadcrumb.Text="SAT sections   ›   Content domains   ›   Individual skills"
 end
 local function attempts(s) local h=history[s.id] or {} return h.attempts or 0,h end
 local function counts(d) local seen=0 for _,s in ipairs(d.skills or {}) do if attempts(s)>0 then seen+=1 end end return seen,#(d.skills or {}) end
 local function updateSkills(d)
  list:ClearAllChildren()
  for i,s in ipairs(d.skills or {}) do
   local a,h=attempts(s)
   local levelName,level=Mastery.skillStatus(h,historySnapshot~=nil)
   local b=button(list,s.id,'',0,(i-1)*68,394,62,selectedSkill==s and Color3.fromRGB(216,231,208) or cream)
   text(b,'Name',s.name,14,5,350,32,15,true)
   local note=text(b,'Evidence',levelName..(a>0 and (' · '..a..(a==1 and ' attempt' or ' attempts')) or ''),14,37,274,18,13)
   note.TextColor3=muted
   masteryScale(b,302,43,72,5,level)
   b.Activated:Connect(function() selectSkill(d,s) end)
  end
  list.CanvasSize=UDim2.fromOffset(0,#(d.skills or {})*68)
 end
 local function markerSelection()
  for id,m in pairs(markers) do
   local active=selectedSkill and id==selectedSkill.id
   m.UIStroke.Thickness=active and 5 or 2
   m.UIStroke.Color=active and Color3.fromRGB(255,249,226) or sage
  end
 end
 selectDomain=function(d)
  selected=d selectedSkill=nil
  heading.Text=d.name
  subtitle.Size=UDim2.fromOffset(404,30)
  subtitle.Text=(subject=='RW' and 'Reading & Writing' or 'Math')..'  /  '..#d.skills..' skills'
  description.Text=descriptions[d.id] or 'Explore this domain and inspect your practice evidence.'
  local seen,n=counts(d)
  local levelName,level,coverage=Mastery.domainStatus(d,historySnapshot)
  evidence.Text=levelName..(coverage and (' · '..coverage) or '')..'\n'..seen..' / '..n..' skills practiced'
  if domainScale then domainScale:Destroy() end
  domainScale=masteryScale(side,24,286,404,10,level)
  description.Visible=true evidence.Visible=true skillsHeading.Visible=true list.Visible=true
  analysis.Visible=false detailBack.Visible=false
  practice.Text=(d.count or 0)>0 and 'Practice this domain →' or 'Questions coming soon'
  practice.Active=(d.count or 0)>0
  list.CanvasPosition=Vector2.zero updateSkills(d)
  markerSelection()
  for _,b in ipairs(bottom:GetChildren()) do if b:IsA('GuiButton') then b.UIStroke.Thickness=b.Name==d.id and 3 or 1.5 b.UIStroke.Color=b.Name==d.id and sage or Color3.fromRGB(187,163,123) end end
 end
 local function showSkillAnalysis(h)
  analysis:ClearAllChildren()
  analysis.CanvasPosition=Vector2.zero
  make('UIListLayout',analysis,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,8)})
  make('UIPadding',analysis,{PaddingRight=UDim.new(0,12),PaddingBottom=UDim.new(0,6)})
  local order=0
  local function row(name,copy,size,bold,tint)
   order+=1
   local l=text(analysis,name,copy,0,0,0,0,size,bold)
   l.Size=UDim2.new(1,0,0,0) l.AutomaticSize=Enum.AutomaticSize.Y
   l.LayoutOrder=order l.TextYAlignment=Enum.TextYAlignment.Top
   l.TextColor3=tint or ink
  end
  local levelName,level=Mastery.skillStatus(h,historySnapshot~=nil)
  local badge=frame(analysis,'MasterySummary',0,0,392,42,Color3.fromRGB(237,224,196))
  rounded(badge,9) badge.LayoutOrder=0
  text(badge,'Mastery','Mastery · '..levelName,12,0,249,42,16,true)
  masteryScale(badge,271,17,105,7,level)
  local total=h.attempts or 0
  local eligible=h.satEligibleAttempts or 0
  row('AttemptHeading','Attempt summary',16,true)
  if total==0 then
   row('Attempts','No attempts yet. Practice this skill to start building evidence.',15,false,muted)
  else
   local summary=string.format('%d of %d correct across all attempts · %d used hints',h.correct or 0,total,h.hintedAttempts or 0)
   if eligible>0 then
    summary..=string.format('\nIndependent SAT-format: %d / %d correct',h.satEligibleCorrect or 0,eligible)
    if (h.recentEligible or 0)>0 then summary..=string.format('\nMost recent independent SAT-format: %d / %d correct',h.recentEligibleCorrect or 0,h.recentEligible) end
   else
    summary..='\nNo independent SAT-format attempts yet.'
   end
   row('Attempts',summary,15,false)
  end
  row('ModelHeading','How the models read your practice',16,true)
  local estimates=h.modelEstimates
  if not estimates then
   row('ModelEvidence','Mastery appears after three eligible attempts. The models use first, unassisted SAT-format answers.',15,false,muted)
  else
   local function modelLine(name,value,explanation)
    if value~=nil then row(name,name..string.format(' · %.0f%% estimate\n',100*value)..explanation,14,false) end
   end
   modelLine('Bayesian knowledge tracing',estimates.BKT,'Updates with each eligible answer in order. This estimate sets your mastery level.')
   modelLine('Beta-Bernoulli',estimates.BetaBernoulli,'Summarizes eligible answers with a starting prior, so a small sample has less influence.')
   modelLine('Recency-weighted model',estimates.Recency,'Gives newer eligible answers more weight.'..(estimates.recencyPartial and ' Earlier attempt details are incomplete.' or ''))
   row('ModelEvidence','Models use first, unassisted SAT-format answers. These estimates describe practice and do not predict an SAT score.',14,false,muted)
  end
  local recent=h.recent or {}
  if #recent>0 then
   row('HistoryHeading','Latest attempts',16,true)
   for i=1,math.min(6,#recent) do
    local record=recent[i]
    local date=record.answeredAt and record.answeredAt>0 and os.date('%b %d',record.answeredAt) or 'Earlier'
    local condition=record.hintUsed and 'Hint used' or record.satEligible and 'Counts toward mastery' or 'Other practice'
    row('Attempt'..i,date..'  ·  '..(record.correct and 'Correct' or 'Incorrect')..'  ·  '..condition,14,false)
   end
  end
 end
 selectSkill=function(d,s)
  selected=d selectedSkill=s
  heading.Text=s.name
  subtitle.Size=UDim2.fromOffset(244,30)
  subtitle.Text=d.name
  description.Visible=false evidence.Visible=false skillsHeading.Visible=false list.Visible=false
  if domainScale then domainScale.Visible=false end
  detailBack.Visible=true analysis.Visible=true
  showSkillAnalysis(history[s.id] or {})
  practice.Text=(s.count or 0)>0 and 'Practice this skill →' or 'Questions coming soon' practice.Active=(s.count or 0)>0
  markerSelection()
 end
 detailBack.Activated:Connect(function()
  if not selected then return end
  local position=list.CanvasPosition
  selectDomain(selected)
  list.CanvasPosition=position
 end)
 -- Positions refer to the close-up artwork, in the 870 × 535 map.
 local islandPlaces={
  ['RW-II-01']={name='Pine trail',x=245,y=330},
  ['RW-II-02']={name='Waterfall overlook',x=480,y=200},
  ['RW-II-03']={name='Rocky shore',x=680,y=380},
  ['RW-SEC-01']={name='Stone arch',x=255,y=330},
  ['RW-SEC-02']={name='Pillar terrace',x=575,y=215},
  ['RW-EOI-01']={name='Blossom grove',x=280,y=230},
  ['RW-EOI-02']={name='Garden pavilion',x=610,y=320},
 }
 local islandFocus={SEC={230,330},EOI={605,345}}
 -- Center balanced rows with equal horizontal and vertical card spacing.
 local function mathMarkerPositions(count)
  local columns=math.min(3,math.ceil(math.sqrt(count)))
  local rows=math.ceil(count/columns)
  local positions={}
  local base=math.floor(count/rows)
  local extra=count%rows
  local gapX=275
  local gapY=145
  for row=1,rows do
   local inRow=base+(row<=extra and 1 or 0)
   for column=1,inRow do
    table.insert(positions,{435+(column-(inRow+1)/2)*gapX,267.5+(row-(rows+1)/2)*gapY})
   end
  end
  return positions
 end
 drawMarkers=function(d)
  nodes:ClearAllChildren() markers={}
  local places={{name='Library',x=190,y=320,match='Context'},{name='Castle entrance',x=455,y=230,match='Built'},{name='Twin towers',x=710,y=340,match='Comparing'}}
  local mathPositions=subject=='M' and mathMarkerPositions(#d.skills)
  for i,s in ipairs(d.skills) do
   local column=(i-1)%3
   local row=math.floor((i-1)/3)
   local place={name='Skill '..i,x=165+column*270,y=482-(math.ceil(#d.skills/3)-1-row)*89}
   place=islandPlaces[s.id] or place
   if mathPositions then
    place.x,place.y=mathPositions[i][1],mathPositions[i][2]
   end
   if d.id=='CS' then
    place=places[i] or place
    for _,p in ipairs(places) do if string.find(s.name,p.match,1,true) then place=p break end end
   end
   local a,h=attempts(s)
   local levelName,level=Mastery.skillStatus(h,historySnapshot~=nil)
   local b=button(nodes,s.id,'',place.x,place.y,220,82,a>0 and Color3.fromRGB(207,226,197) or cream) b.AnchorPoint=Vector2.new(.5,.5)
   text(b,'Location',place.name,12,4,196,24,17,true)
   text(b,'Skill',s.name,12,28,196,34,13)
   text(b,'State',levelName,12,63,125,17,12,true)
   masteryScale(b,141,69,65,5,level)
   if selectedSkill==s then b.UIStroke.Thickness=5 b.UIStroke.Color=Color3.fromRGB(255,249,226) end
   markers[s.id]=b b.Activated:Connect(function() selectSkill(d,s) end)
  end
 end
 enterIsland=function(d,animate)
  selectDomain(d)
  resetMap() focused=true back.Visible=true nodes:ClearAllChildren()
  breadcrumb.Text=(subject=='RW' and 'Reading & Writing' or 'Math')..'   ›   '..d.name
  status.Text='Choose a skill on the map or in the list.'
  local token=transition
  local region=islandFocus[d.id] or regions[d.id]
  local zoom=2.25
  local target={
   Size=UDim2.fromScale(zoom,zoom),
   Position=UDim2.fromOffset(
    math.clamp(435-region[1]*zoom,870*(1-zoom),0),
    math.clamp(230-region[2]*zoom,535*(1-zoom),0)
   ),
  }
  local function reveal()
   if token~=transition then return end
   if d.id=='CS' then
    landscape.Image='rbxassetid://78554368953847'
    landscape.Size=UDim2.fromScale(1,1)
    landscape.Position=UDim2.new()
    landscape.ImageTransparency=1
    activeTween=Tween:Create(landscape,TweenInfo.new(.25),{ImageTransparency=0})
    activeTween:Play()
   end
   drawMarkers(d)
  end
  if animate==false then
   landscape.Size=target.Size
   landscape.Position=target.Position
   reveal()
  else
   if d.id=='CS' then target.ImageTransparency=1 end
   activeTween=Tween:Create(landscape,TweenInfo.new(.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),target)
   activeTween:Play()
   task.delay(.3,reveal)
  end
 end
 render=function()
  resetMap() nodes:ClearAllChildren() bottom:ClearAllChildren() domainList={}
  local lookup={} for _,sub in ipairs(catalog) do if sub.id==subject then for _,d in ipairs(sub.domains or {}) do d.subject=sub.id lookup[d.id]=d end end end
  for _,id in ipairs(order[subject]) do if lookup[id] then table.insert(domainList,lookup[id]) end end
  rw.BackgroundColor3=subject=='RW' and sage or cream rw.TextColor3=subject=='RW' and Color3.fromRGB(255,249,233) or ink
  mathTab.BackgroundColor3=subject=='M' and sage or cream mathTab.TextColor3=subject=='M' and Color3.fromRGB(255,249,233) or ink
  local seen,total=0,0
  for i,d in ipairs(domainList) do
   local a,n=counts(d) seen+=a total+=n
   local pos=regions[d.id] local b=button(nodes,d.id,'',pos[1],pos[2],235,70) b.AnchorPoint=Vector2.new(.5,.5)
   local dot=rounded(frame(b,'DomainColor',-13,18,32,32,colors[i]),16) make('UIStroke',dot,{Color=Color3.fromRGB(255,251,235),Thickness=5})
   local levelName,level,coverage=Mastery.domainStatus(d,historySnapshot)
   text(b,'Name',d.name,25,7,198,36,16,true)
   text(b,'Mastery',levelName,25,44,126,20,13,true)
   masteryScale(b,151,51,65,5,level)
   b.Activated:Connect(function() enterIsland(d) end)
   local card=button(bottom,d.id,'',(i-1)*340,0,330,88,colors[i])
   text(card,'Name',d.name,18,8,296,38,19,true)
   text(card,'Mastery',levelName,18,47,213,19,15,true)
   text(card,'Coverage',coverage or '',18,66,213,16,12)
   masteryScale(card,239,61,70,6,level)
   card.Activated:Connect(function() enterIsland(d) end)
  end
  summary.Text=seen..' / '..total..' skills practiced · Live evidence' totalFill.Size=UDim2.new(total>0 and seen/total or 0,0,1,0)
  status.Text='Select an island or a domain card. Scroll the skill list for more.'
  if #domainList>0 then selectDomain(domainList[1]) end
 end
 back.Activated:Connect(function() resumeDomain=nil resumeSkill=nil render() end)
 rw.Activated:Connect(function() subject='RW' resumeDomain=nil resumeSkill=nil render() end)
 mathTab.Activated:Connect(function() subject='M' resumeDomain=nil resumeSkill=nil render() end)
 practice.Activated:Connect(function()
  local s=selectedSkill local d=selected
  if d and onPractice and ((s and s.count or d.count) or 0)>0 then resumeDomain=focused and d.id or nil resumeSkill=s and s.id or nil onPractice(s and 'skill:'..s.id or 'domain:'..d.id,s and s.name or d.name,d.subject) end
 end)
 local api={Panel=panel}
 function api.Open()
  generation+=1 local request=generation panel.Visible=true summary.Text='Refreshing your evidence…'
  task.spawn(function()
   local ok,c,h=pcall(function() return remotes.GetPracticeCatalog:InvokeServer(),remotes.GetSkillHistorySnapshot:InvokeServer() end)
   if request~=generation or not panel.Visible then return end
   if not ok or type(c)~='table' or c.status~='catalog' or type(h)~='table' or h.status~='ok' then summary.Text='Unable to load. Close and reopen to retry.' return end
   catalog=c.subjects or {} historySnapshot=h history=h.skills or {} render()
   if resumeDomain then for _,d in ipairs(domainList) do if d.id==resumeDomain then enterIsland(d,false) if resumeSkill then for _,s in ipairs(d.skills) do if s.id==resumeSkill then selectSkill(d,s) end end end end end end
  end)
 end
 function api.Close() generation+=1 transition+=1 if activeTween then activeTween:Cancel() end panel.Visible=false end
 function api.Layout(v) scale.Scale=math.max(.1,math.min(1,(v.X-24)/1400,(v.Y-24)/830)) end
 return api
end
return View
