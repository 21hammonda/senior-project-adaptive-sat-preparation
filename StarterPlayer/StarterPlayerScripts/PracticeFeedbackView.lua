-- Presentation only: evidence decisions and hint content are server-authored
local View={}
function View.new(scroll,C)
 local function make(kind,parent,p)
  local o=Instance.new(kind);for k,v in pairs(p) do o[k]=v end;o.Parent=parent;return o
 end
 local function stack(name,order,color)
  local f=make('Frame',scroll,{Name=name,LayoutOrder=order,Size=UDim2.new(1,-10,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=color,BorderSizePixel=0,Visible=false})
  make('UICorner',f,{CornerRadius=UDim.new(0,8)})
  make('UIPadding',f,{PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
  make('UIListLayout',f,{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder})
  return f
 end
 local function text(parent,name,order,size,bold)
  return make('TextLabel',parent,{Name=name,LayoutOrder=order,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text='',TextSize=size,Font=bold and Enum.Font.BuilderSansBold or Enum.Font.BuilderSans,TextColor3=C.ink,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top})
 end
 local hint=stack('HintLevels',100,C.cream)
 local hintTitle=text(hint,'Heading',1,18,true)
 local hintBody=text(hint,'Guidance',2,17,false)
 local glossary=make('TextButton',hint,{Name='GlossaryTerm',LayoutOrder=3,Size=UDim2.new(1,0,0,38),BackgroundColor3=C.sage,BorderSizePixel=0,Text='',TextSize=16,TextWrapped=true,Font=Enum.Font.BuilderSansMedium,TextColor3=C.ink,Visible=false})
 local definition=text(hint,'GlossaryTooltip',4,16,false);definition.Visible=false
 local supportNote=text(hint,'SupportNotice',5,14,false)
 supportNote.Text='Help is welcome. This answer will be recorded as assisted practice.'
 local cardActions=stack('DefinitionCards',101,C.cream)
 local copyCard=make('TextButton',cardActions,{Name='CopyDefinition',LayoutOrder=1,Size=UDim2.new(1,0,0,40),Text='Add definition to my flashcards',TextSize=16,Font=Enum.Font.BuilderSansMedium,TextColor3=C.ink,BackgroundColor3=C.sage})
 local ownCard=make('TextButton',cardActions,{Name='WriteDefinition',LayoutOrder=2,Size=UDim2.new(1,0,0,40),Text='Write my own flashcard',TextSize=16,Font=Enum.Font.BuilderSansMedium,TextColor3=C.ink,BackgroundColor3=C.paper})
 local cardCallback
 copyCard.Activated:Connect(function() if cardCallback then cardCallback('definition') end end)
 ownCard.Activated:Connect(function() if cardCallback then cardCallback('own') end end)
 local pinned=false
 glossary.MouseEnter:Connect(function() definition.Visible=true end)
 glossary.MouseLeave:Connect(function() if not pinned then definition.Visible=false end end)
 glossary.SelectionGained:Connect(function() definition.Visible=true end)
 glossary.SelectionLost:Connect(function() if not pinned then definition.Visible=false end end)
 glossary.Activated:Connect(function() pinned=not pinned;definition.Visible=pinned end)
 local panel=stack('AnswerFeedback',120,C.cream)
 local title=text(panel,'Result',1,24,true)
 local skill=text(panel,'Skill',2,15,false)
 local answer=text(panel,'AnswerComparison',3,18,true)
 local explanationTitle=text(panel,'ExplanationHeading',4,17,true)
 local explanation=text(panel,'Explanation',5,17,false)
 local takeawayTitle=text(panel,'TakeawayHeading',6,17,true)
 local takeaway=text(panel,'Takeaway',7,17,false)
 local evidenceTitle=text(panel,'EvidenceHeading',8,17,true)
 local evidence=text(panel,'Evidence',9,16,false)
 local details=make('TextButton',panel,{Name='ShowModelDetails',LayoutOrder=10,Size=UDim2.new(1,0,0,38),BackgroundColor3=C.paper,BorderSizePixel=0,Text='Show learning-model details',TextSize=15,TextWrapped=true,Font=Enum.Font.BuilderSansMedium,TextColor3=C.ink})
 local models=text(panel,'ModelDetails',11,14,false);models.Visible=false
 details.Activated:Connect(function() models.Visible=not models.Visible;details.Text=models.Visible and 'Hide learning-model details' or 'Show learning-model details' end)
 local patternTitle=text(panel,'ReasoningPatternHeading',12,18,true)
 local patternBody=text(panel,'ReasoningPattern',13,17,false)
 local remediation=text(panel,'TargetedRemediation',14,17,false)
 local patternEvidence=text(panel,'PatternEvidence',15,14,false)
 local function clearPattern()
  patternTitle.Visible=false;patternBody.Visible=false;remediation.Visible=false;patternEvidence.Visible=false
 end
 clearPattern()
 local api={Panel=panel,HintPanel=hint}
 function api.onCard(callback) cardCallback=callback end
 function api.clear()
  clearPattern()
  panel.Visible=false;hint.Visible=false;cardActions.Visible=false;definition.Visible=false;models.Visible=false;pinned=false
 end
 function api.hint(content)
  hint.Visible=content~=nil
  cardActions.Visible=content~=nil and content.glossary~=nil
  if not content then return end
  hintTitle.Text=content.title or 'Hint';hintBody.Text=content.text or ''
  glossary.Visible=content.glossary~=nil;definition.Visible=content.glossary~=nil;pinned=content.glossary~=nil
  if content.glossary then
   glossary.Text=content.glossary.term..'  ·  Tap to show / hide definition'
   definition.Text=content.glossary.definition..'\n\n'..content.glossary.example
  end
 end
 local function modelText(row)
  if type(row)~='table' then return 'Model details unavailable.' end
  local lines={'Experimental estimates, not SAT scores. Based on first, unassisted SAT-format answers.'}
  for _,entry in ipairs({{'BKT','Knowledge estimate'},{'BetaBernoulli','Accumulated success'},{'Recency','Recent performance'}}) do
   local m=row[entry[1]]
   if m and type(m.estimate)=='number' then
    local noEvidence=(row.eligibleAttempts or 0)==0 or (entry[1]=='Recency' and not m.hasEvidence)
    table.insert(lines,entry[1]..' · '..entry[2]..': '..(noEvidence and 'No independent evidence' or string.format('%.0f%%',100*m.estimate)))
    if entry[1]=='Recency' and m.partialHistory then table.insert(lines,'Recent performance began from incomplete older history.') end
   end
  end
  return table.concat(lines,'\n')
 end
 function api.result(result)
  clearPattern()
  local p=result.patternFeedback
  if p then
   patternTitle.Visible=true;patternBody.Visible=true;remediation.Visible=true;patternEvidence.Visible=true
   patternTitle.Text=(p.recurring and 'A recurring pattern to review: ' or 'A reasoning step to review: ')..p.label
   patternBody.Text=p.message..'\n\n'..p.explanation
   remediation.Text='Try this strategy\n'..p.remediation..(p.workedExample and '\n\n'..p.workedExample or '')..(p.check and '\n\nQuick check\n'..p.check or '')
   patternEvidence.Text=p.evidenceNote
  end
  hint.Visible=false;cardActions.Visible=false;panel.Visible=true;panel.BackgroundColor3=result.correct and C.sage or C.cream
  title.Text=result.correct and (result.hintUsed and '✓ Correct with support' or '✓ Correct answer') or 'Let’s work through this'
  skill.Text=result.skillLabel or 'Practice feedback'
  answer.Text='Your answer: '..tostring(result.submittedAnswer)..(result.correct and '' or '\nExpected answer: '..tostring(result.correctAnswer))
  explanationTitle.Text='Why it works';explanation.Text=result.explanation or ''
  takeawayTitle.Text='Remember for next time';takeaway.Text=result.takeaway or ''
  evidenceTitle.Text='What was recorded'
  if result.evidenceReason=='independent' then evidence.Text='First unassisted attempt. Your skill estimates were updated.'
  elseif result.evidenceReason=='assisted' then evidence.Text='Assisted practice · hint level '..tostring(result.hintLevel or 1)..'. Your effort and answer were recorded; independent skill estimates stayed the same.'
  else evidence.Text='Review practice. Your answer was recorded; this repeated question did not add new independent evidence.' end
  details.Visible=type(result.models)=='table';models.Visible=false;details.Text='Show learning-model details';models.Text=modelText(result.models)
 end
 function api.complete(result)
  clearPattern()
  hint.Visible=false;cardActions.Visible=false;panel.Visible=true;panel.BackgroundColor3=C.cream
  title.Text='Round complete'
  skill.Text='A practice summary, not a mastery score'
  answer.Text=tostring(result.correct)..' / '..tostring(result.answered)..' answers correct'
  explanationTitle.Text='Skills practiced'
  local summary=result.summary
  local lines={}
  for _,row in ipairs(summary and summary.skills or {}) do
   table.insert(lines,(row.label or row.skillId)..'\n'..row.correct..' / '..row.attempts..' correct · '..row.independent..' independent · '..row.assisted..' assisted')
  end
  explanation.Text=#lines>0 and table.concat(lines,'\n\n') or 'Open Progress to view your recorded skill history.'
  takeawayTitle.Text='What counts toward skill estimates'
  takeaway.Text=summary and (summary.independent..' independent answers · '..summary.assisted..' assisted answers · '..summary.repeated..' review / other answers') or 'First unassisted attempts provide independent evidence.'
  evidenceTitle.Text='Next step'
  evidence.Text='Open Progress to inspect a skill, or return to Modules for another round.'..(summary and summary.partial and '\nSome older answers are outside the available summary history.' or '')
  details.Visible=false;models.Visible=false
 end
 return api
end
return View



