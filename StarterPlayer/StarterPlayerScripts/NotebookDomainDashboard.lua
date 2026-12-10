local Theme=require(script.Parent.JournalTheme)
local Mastery=require(script.Parent.MasteryDisplay)
local Dashboard={}
local ink=Color3.fromHex('19372B')
local muted=Color3.fromHex('4C6356')
local forest=Color3.fromHex('487058')
local sage=Color3.fromHex('DDE9D0')
local cream=Color3.fromHex('FFF4DE')
local track=Color3.fromHex('E1D5BB')
local edge=Color3.fromHex('C5B08A')
local descriptions={
 II='Find main ideas, draw inferences, and use evidence.',
 EOI='Revise writing for a goal and choose effective transitions.',
 CS='Analyze words in context, text structure, and paired passages.',
 SEC='Edit grammar, punctuation, and sentence structure.',
 ALG='Work with linear equations, functions, and inequalities.',
 ADV='Work with equivalent expressions and nonlinear equations.',
 PSDA='Use ratios, statistics, probability, and data.',
 GEO='Solve problems about shapes, angles, and trigonometry.',
}
local weights={II=26,EOI=20,CS=28,SEC=26,ALG=35,ADV=35,PSDA=15,GEO=15}
local rwOrder={II=1,EOI=2,CS=3,SEC=4}
local function make(kind,parent,props)
 local o=Instance.new(kind)
 for key,value in pairs(props) do o[key]=value end
 o.Parent=parent
 return o
end
local function round(o,radius) make('UICorner',o,{CornerRadius=UDim.new(0,radius or 10)}) end
local function rect(parent,name,color)
 return make('Frame',parent,{Name=name,BorderSizePixel=0,BackgroundColor3=color or cream,BackgroundTransparency=color and 0 or 1})
end
local function put(o,x,y,w,h)
 o.Position=UDim2.fromOffset(x,y)
 o.Size=UDim2.fromOffset(w,h)
end
local function label(parent,name,copy,size,bold)
 return make('TextLabel',parent,{Name=name,Text=copy,TextSize=size,TextColor3=ink,BackgroundTransparency=1,
  Font=bold and Enum.Font.BuilderSansBold or Enum.Font.BuilderSans,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(parent,name,copy,color,active)
 local b=make('TextButton',parent,{Name=name,Text=copy,BackgroundColor3=color,BorderSizePixel=0,TextColor3=ink,
  TextSize=15,Font=Enum.Font.BuilderSansBold,TextWrapped=true})
 round(b)
 Theme.button(b)
 b.Activated:Connect(active)
 return b
end
Dashboard.skillStatus=Mastery.skillStatus

function Dashboard.new(parent)
 local root=rect(parent,'DomainDashboard')
 root.ZIndex=3
 root.Visible=false
 local banner=rect(root,'RecommendedPractice',sage)
 round(banner,12)
 make('UIStroke',banner,{Color=Color3.fromHex('9CB397'),Thickness=1,Transparency=.25})
 local star=label(banner,'Star','★',29,true)
 star.TextColor3=Color3.fromHex('AE6C29')
 star.TextXAlignment=Enum.TextXAlignment.Center
 local headline=label(banner,'Heading','Recommended Practice',22,true)
 local note=label(banner,'Description','10 questions chosen for your practice needs.',15,false)
 note.TextColor3=muted
 local cards=rect(root,'DomainCards')
 local info=rect(root,'SectionInfo',cream)
 round(info,13)
 make('UIStroke',info,{Color=edge,Thickness=1})
 info.Visible=false
 local infoTitle=label(info,'Title','How the SAT section is structured',24,true)
 local infoIntro=label(info,'Description','',17,false)
 local source=label(info,'Source','Approximate share of scored questions · College Board digital SAT framework',14,false)
 source.TextColor3=muted
 local cardRows,infoRows={},{}
 local launch,openDomain
 local onlyBanner=false
 local infoButton=button(parent,'SATInfo','SAT info',cream,function()
  info.Visible=not info.Visible
  banner.Visible=not info.Visible
  cards.Visible=not info.Visible
 end)
 infoButton.Visible=false
 local backInfo=button(info,'CloseInfo','Done',cream,function()
  info.Visible=false
  banner.Visible=true
  cards.Visible=true
 end)
 local start=button(banner,'StartRecommended','Start practice',Color3.fromHex('47705B'),function() if launch then launch() end end)
 start.TextColor3=Color3.fromHex('FFF8E8')
 local function layout(width,compact)
  put(root,26,195,width,357)
  put(infoButton,width-82,24,108,38)
  put(banner,0,0,width,87)
  put(star,10,19,40,46)
  local startWidth=compact and 117 or 150
  put(start,width-startWidth-14,22,startWidth,43)
  put(headline,53,12,width-startWidth-81,33)
  headline.TextSize=compact and 17 or 22
  put(note,53,44,width-startWidth-82,35)
  note.TextSize=compact and 13 or 15
  put(cards,0,104,width,253)
  local cols=compact and 2 or 4
  local gap=12
  local cardWidth=math.floor((width-(cols-1)*gap)/cols)
  local cardHeight=compact and 117 or 219
  for i,row in ipairs(cardRows) do
   put(row.button,((i-1)%cols)*(cardWidth+gap),math.floor((i-1)/cols)*(cardHeight+gap),cardWidth,cardHeight)
   put(row.title,13,compact and 6 or 13,cardWidth-26,compact and 39 or 52)
   row.title.TextSize=compact and 15 or 19
   row.description.Visible=not compact
   put(row.description,13,71,cardWidth-26,51)
   put(row.status,13,compact and 48 or 135,cardWidth-26,22)
   row.status.TextSize=compact and 13 or 15
   put(row.coverage,13,compact and 84 or 180,cardWidth-26,22)
   row.coverage.TextSize=compact and 12 or 14
   local segmentWidth=(cardWidth-36)/3
   for j,bar in ipairs(row.segments) do put(bar,13+(j-1)*(segmentWidth+5),compact and 77 or 167,segmentWidth,5) end
  end
  put(info,0,0,width,340)
  put(infoTitle,18,12,width-36,37)
  infoTitle.TextSize=compact and 20 or 24
  put(infoIntro,18,52,width-36,61)
  for i,row in ipairs(infoRows) do
   put(row.name,20,117+(i-1)*35,width-112,32)
   put(row.weight,width-80,117+(i-1)*35,60,32)
  end
  put(source,18,260,width-36,33)
  put(backInfo,width-103,293,85,33)
 end
 local function clear()
  root.Visible=false
  infoButton.Visible=false
  info.Visible=false
  cards:ClearAllChildren()
  for _,row in ipairs(infoRows) do row.name:Destroy();row.weight:Destroy() end
  table.clear(infoRows)
  table.clear(cardRows)
 end
 return {
  clear=clear,
  layout=layout,
  show=function(subject,history,practice,selectDomain,domain)
   clear()
   launch=practice
   openDomain=selectDomain
   onlyBanner=domain~=nil
   root.Visible=true
   banner.Visible=true
   cards.Visible=not onlyBanner
   infoButton.Visible=not onlyBanner
   if onlyBanner then return end
   if subject.id=='RW' then
    infoIntro.Text='Reading & Writing has two modules. Both cover all four domains. Most questions pair a short text with one multiple-choice question.'
   else
    infoIntro.Text='Math has two modules. Both sample all four domains and include multiple-choice and student-produced responses.'
   end
   local domains=table.clone(subject.domains)
   if subject.id=='RW' then table.sort(domains,function(a,b) return (rwOrder[a.id] or 9)<(rwOrder[b.id] or 9) end) end
   for i,entry in ipairs(domains) do
    local d=entry
    local tile=button(cards,'Domain_'..d.id,'',cream,function() openDomain(d) end)
    local status,level,coverage=Mastery.domainStatus(d,history)
    local row={
     button=tile,title=label(tile,'Title',d.name,19,true),
     description=label(tile,'Description',descriptions[d.id] or '',15,false),
     status=label(tile,'Mastery',status,15,true),
     coverage=label(tile,'Coverage',coverage or '',14,false),
     segments={}
    }
    row.description.TextColor3=muted
    row.coverage.TextColor3=muted
    for j=1,3 do
     local bar=rect(tile,'Level'..j,j<=level and forest or track)
     round(bar,3)
     table.insert(row.segments,bar)
    end
    table.insert(cardRows,row)
    local stat=label(info,'Weight_'..d.id,weights[d.id] and ('≈'..weights[d.id]..'%') or '—',16,true)
    stat.TextXAlignment=Enum.TextXAlignment.Right
    table.insert(infoRows,{name=label(info,'Domain_'..d.id,d.name,16,true),weight=stat})
   end
  end,
 }
end
return Dashboard
