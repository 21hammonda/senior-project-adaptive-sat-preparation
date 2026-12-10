-- Curated skill-level help so examples use different numbers, not the current answer
local Support={}
local concepts={
 ['M-ALG-01']={term='Inverse operation',definition='An operation that undoes another: addition undoes subtraction, and multiplication undoes division.',example='For example, undo +3 by subtracting 3.',math='Different example: solve 2x + 3 = 11.\n1. Subtract 3 from BOTH sides: 2x = 8.\n2. Divide BOTH sides by 2: x = 4.\n3. Check: 2(4) + 3 = 11.'},
 ['M-ALG-02']={term='Linear equation',definition='An equation whose graph is a straight line. In y = mx + b, m is the slope and b is the y-intercept.',example='For example, y = 3x + 2 increases by 3 when x increases by 1.',math='Different example: a taxi charges 4 dollars plus 2 dollars per mile.\n1. Let x be miles and y be total cost.\n2. The equation is y = 2x + 4.\n3. For 3 miles: y = 2(3) + 4 = 10 dollars.'},
 ['M-ALG-03']={term='Slope',definition='The change in output divided by the change in input. It describes the rate of change of a line.',example='For example, a rise of 6 over a run of 2 gives slope 3.',math='Different example: a line passes through (1, 5) and (3, 11).\n1. Slope = (11 - 5) / (3 - 1) = 3.\n2. Use y = 3x + b and (1, 5): 5 = 3 + b, so b = 2.\n3. The function is y = 3x + 2.'},
 ['M-ALG-04']={term='Substitution',definition='Replace a variable with an equal expression. A solution to a system must satisfy both equations.',example='For example, if y = x + 2, replace y in the other equation with (x + 2).',math='Different example: y = x + 2 and x + y = 8.\n1. Substitute: x + (x + 2) = 8.\n2. Combine and solve: 2x + 2 = 8, so x = 3.\n3. Then y = 5. Check: 3 + 5 = 8 and 5 = 3 + 2.'},
 ['M-ALG-05']={term='Inequality',definition='A comparison using <, >, ≤, or ≥. Multiplying or dividing both sides by a negative number reverses its direction.',example='For example, -x < 2 means x > -2.',math='Different example: solve -2x + 3 > 9.\n1. Subtract 3: -2x > 6.\n2. Divide by -2 and reverse the sign: x < -3.\n3. Check x = -4: 8 + 3 > 9 is true.'},
}
 concepts["RW-CS-01"]={term="Context clue",definition="Nearby words that help you infer the meaning of a word in this passage.",example="A word can have different meanings in different passages.",math="In \"Unlike her timid partner, Jo was bold,\" unlike signals a contrast. Timid helps us infer that bold means confident or willing to take risks."}
 concepts["RW-CS-02"]={term="Purpose",definition="What an author is trying to accomplish with a passage or part of it.",example="Ask what a sentence does, as well as what it says.",math="A passage states an old theory, presents conflicting measurements, and proposes a revision. The measurements challenge the old theory; they do not merely introduce a topic."}
 concepts["RW-CS-03"]={term="Cross-text connection",definition="A relationship between the claims or perspectives in two passages.",example="Summarize each position before comparing them.",math="Text 1 says city gardens help wildlife. Text 2 says gardens help only when native plants are used. Both see potential benefits; Text 2 adds a condition."}
 concepts["RW-II-01"]={term="Central idea",definition="The main point developed across a passage, supported by its details.",example="A true detail may still be too narrow to be the main idea.",math="A passage describes three ways birds adapt to city noise. The central idea is adaptation to urban sound, rather than a detail about one bird species."}
 concepts["RW-II-02"]={term="Inference",definition="A conclusion supported by the text even when it is not directly stated.",example="Avoid adding assumptions the passage does not support.",math="A museum extended its hours after repeated requests from evening workers. We can infer the earlier schedule was inconvenient for some workers; we cannot infer every visitor prefers evenings."}
 concepts["RW-II-03"]={term="Evidence",definition="A detail or observation that directly supports or weakens a claim.",example="Match the evidence to the exact claim, including its scope.",math="Claim: shaded seedlings grew taller. Mean heights were 12 cm in shade and 8 cm in sunlight. This comparison supports the height claim; leaf color alone would not."}
 concepts["RW-SEC-01"]={term="Independent clause",definition="A group of words with a subject and a verb that expresses a complete thought.",example="Two independent clauses need an appropriate boundary.",math="\"The rain stopped; we left.\" Each side can stand alone, so a semicolon works. A comma alone would create a comma splice."}
 concepts["RW-SEC-02"]={term="Subject-verb agreement",definition="A verb must agree in number with its subject.",example="Find the subject; intervening phrases can distract you.",math="\"The box of pencils is heavy.\" Box is the singular subject. Pencils is inside a modifying phrase, so it does not make the verb plural. Other questions may instead test tense, pronouns, or modifiers."}
 concepts["RW-EOI-01"]={term="Rhetorical goal",definition="The specific purpose the requested sentence needs to achieve.",example="Select relevant notes instead of trying to include every fact.",math="Notes: two artists use clay; one makes bowls and one makes tiles. To emphasize a similarity, write that both work with clay. Their different products would answer a different goal."}
 concepts["RW-EOI-02"]={term="Transition",definition="A word or phrase that signals the logical relationship between ideas.",example="Identify addition, contrast, cause, or example before choosing.",math="\"The trail was steep. Nevertheless, we reached the top.\" The second statement succeeds despite the obstacle, so a contrast transition fits."}
function Support.glossary(item) return concepts[item.primarySkillId] end
function Support.hintCount(item) return concepts[item.primarySkillId] and 3 or (item.hint and item.hint~='' and 1 or 0) end
function Support.hint(item,level)
 local c=concepts[item.primarySkillId]
 if not c then return {title='Strategy',text=item.hint} end
 if level==1 then return {title='1 · Understand the concept',text='Review this related term before choosing your approach.',glossary={term=c.term,definition=c.definition,example=c.example}} end
 if level==2 then return {title='2 · Choose an approach',text=item.hint or 'Identify what is known and what you need to find.'} end
 return {title='3 · Study a worked example',text=c.math..'\n\nNow apply the relevant idea to your question. This is a skill example, not its solution.'}
end
function Support.summary(profile,scope,answered)
 local result={skills={},recorded=0,independent=0,assisted=0,repeated=0}
 local bySkill={}
 for i=#(profile.recentAttempts or {}),1,-1 do
  local a=profile.recentAttempts[i]
  if a.scopeId==scope and result.recorded<answered then
   result.recorded=result.recorded+1
   if a.satEligible then result.independent=result.independent+1
   elseif a.hintUsed then result.assisted=result.assisted+1 else result.repeated=result.repeated+1 end
   local row=bySkill[a.skillId] or {skillId=a.skillId,attempts=0,correct=0,independent=0,assisted=0}
   row.attempts=row.attempts+1;row.correct=row.correct+(a.correct and 1 or 0)
   row.independent=row.independent+(a.satEligible and 1 or 0);row.assisted=row.assisted+(a.hintUsed and 1 or 0)
   bySkill[a.skillId]=row
  end
 end
 for _,row in pairs(bySkill) do table.insert(result.skills,row) end
 table.sort(result.skills,function(a,b) return a.skillId<b.skillId end)
 result.partial=result.recorded<answered
 return result
end
return Support


