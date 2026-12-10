-- Dependency injection keeps attempt lifecycle testable without a live server
local TaskSessionService = {}
function TaskSessionService.new(items, scoring, recordAttempt, newId, progress, adaptive, support)
	local sessions = {}
	local service = {}
	local function session(player)
		local root = sessions[player.UserId]
		if not root then
			local savedGroups, activeScope
			if progress and progress.read then savedGroups, activeScope = progress.read(player) end
			if type(activeScope)~='string' or not items.hasScope or not items.hasScope(activeScope) then activeScope='all' end
			root = {activeScope=activeScope, scopes={}, savedGroups=savedGroups or {}}
			sessions[player.UserId] = root
		end
		local scope = root.activeScope
		if not root.scopes[scope] then
			local saved=root.savedGroups[scope]
			local position=saved and saved.position or 1
			local total=items.count(scope)
			if type(position)~='number' or position~=math.floor(position) then position=1 end
			position=math.max(1,math.min(position,total+1))
			if saved and saved.nextItemId and items.findPosition and items.findPosition(scope,saved.nextItemId) then
				position=items.findPosition(scope,saved.nextItemId)
			end
			local correct=saved and saved.correct or 0
			if type(correct)~='number' then correct=0 end
			root.scopes[scope]={position=position,correct=math.max(0,math.min(correct,position-1)),results={}}
		end
		return root.scopes[scope], scope, root
	end
	local function currentItem(player,state,scope)
		if adaptive and items.isAdaptive(scope) then
			if state.position>items.count(scope) then return nil end
			if not state.selectedItem then
				state.selectedItem,state.selection=adaptive.choose(player,scope,state.position)
			end
			return state.selectedItem
		end
		return items.getAt(state.position,scope)
	end
	function service.select(player, scopeId)
		if type(scopeId) ~= 'string' or #scopeId > 64 or not items.hasScope or not items.hasScope(scopeId) then
			return {status='invalid_scope', message='That practice module is unavailable.'}
		end
		local _, _, root = session(player)
		if progress and progress.select then
			local ok=pcall(progress.select,player,scopeId)
			if not ok then return {status='unavailable',message='Could not select this practice group. Please retry.'} end
		end
		root.activeScope = scopeId
		local state = session(player)
		if adaptive and items.isAdaptive(scopeId) and not (items.isCheckin and items.isCheckin(scopeId)) and state.position>items.count(scopeId) then
			state.position,state.correct=1,0
		end
		return {status='selected', scopeId=scopeId, position=state.position, total=items.count(scopeId)}
	end
	function service.request(player)
		local state, scope = session(player)
		local item = currentItem(player,state,scope)
		if not item then return {status='complete', scopeId=scope, answered=state.position-1, correct=state.correct,
			summary=progress and progress.summary and progress.summary(player,scope,state.position-1)} end
		if not state.attemptId then state.attemptId = newId() end
		if state.selection and not state.selectionLogged then
			adaptive.log(player,state.selection,state.attemptId,scope)
			state.selectionLogged=true
		end
		local choices
		if item.choices then
			choices = {}
			for index, text in ipairs(item.choices) do choices[index] = {id=string.char(64+index), text=text} end
		end
		return {status='item', attemptId=state.attemptId, itemId=item.itemId, scopeId=scope,
			position=state.position, total=items.count(scope), skillLabel=item.skillLabel, skillId=item.primarySkillId,
			hintCount=support and support.hintCount(item) or 1,
			hintContent=state.hintUsed and support and support.hint(item,state.hintLevel or 1),
			selectionReason=state.selection and state.selection.reason,
			stemText=item.stemText, stimulusText=item.stimulusText,
			figureId=item.figureId, hasHint=type(item.hint) == 'string' and item.hint ~= '',
			hintUsed=state.hintUsed == true,hintLevel=state.hintLevel or 0, choices=choices}
	end
	function service.isCurrentItem(player, itemId)
		local state, scope = session(player)
		local item = currentItem(player,state,scope)
		return item ~= nil and state.attemptId ~= nil and item.itemId == itemId
	end
	function service.requestHint(player, attemptId, level)
		local state = session(player)
		if type(attemptId) ~= 'string' or attemptId ~= state.attemptId or state.processing then
			return {status='stale_attempt', message='This hint is not available.'}
		end
		local _, scope = session(player)
		local item = currentItem(player,state,scope)
		if not item or type(item.hint) ~= 'string' or item.hint == '' then
			return {status='unavailable', message='No hint is available for this question.'}
		end
		local count=support and support.hintCount(item) or 1
		level=level or 1
		if type(level)~='number' or level~=math.floor(level) or level<1 or level>count or level>(state.hintLevel or 0)+1 then
			return {status='invalid_input',message='Open each hint level in order.'}
		end
		state.hintUsed = true
		state.hintLevel=math.max(state.hintLevel or 0,level)
		local content=support and support.hint(item,level) or {title='Strategy',text=item.hint}
		return {status='hint',text=content.text,title=content.title,glossary=content.glossary,level=level,count=count}
	end
	function service.submit(player, payload)
		if type(payload) ~= 'table' or type(payload.attemptId) ~= 'string' or #payload.attemptId > 64 then
			return {status='invalid_input', message='Invalid submission.'}
		end
		local state, scope, root = session(player)
		local cached = state.results[payload.attemptId]
		if not cached then
			for _, other in pairs(root.scopes) do
				if other.results[payload.attemptId] then cached = other.results[payload.attemptId]; break end
			end
		end
		if cached then return cached end
		if payload.attemptId ~= state.attemptId then return {status='stale_attempt', message='This attempt is not active. Reload the task.'} end
		if state.processing then return {status='busy', message='Your answer is being recorded. Retry shortly.'} end
		local item = currentItem(player,state,scope)
		if not item then return {status='stale_attempt', message='This session is complete.'} end
		local correct, message = scoring.score(item, payload.response)
		if correct == nil then return {status='invalid_input', message=message} end
		-- No yielding occurs between validation and this lock.
		state.processing = true
		local stimulus = item.stimulusText or ''
		local representation = item.figureId and 'figure' or
			(stimulus:find('|', 1, true) and 'table' or (stimulus ~= '' and 'passage' or 'text'))
		local attempt = {
			attemptId = state.attemptId, itemId = item.itemId,
			skillId = item.primarySkillId, correct = correct, response = payload.response,
			answeredAt = os.time(), responseFormat = item.choices and 'multiple_choice' or 'numeric',
			representation = representation, taskMode = 'sat_format',
			hintUsed = state.hintUsed == true, hintLevel=state.hintLevel or 0,
			scopeId = scope, nextPosition = state.position + 1,
			correctInScope = state.correct + (correct and 1 or 0),
			nextItemId = (items.getAt(state.position + 1,scope) or {}).itemId,
		}
		local ok, modelSnapshot = pcall(recordAttempt, player, attempt)
		if not ok then
			state.processing = false
			warn('[TaskSession] Record failed:', modelSnapshot)
			return {status='unavailable', message='Could not record the answer. Please retry.'}
		end
		local answer = type(item.correctAnswer) == 'table' and item.correctAnswer[1] or item.correctAnswer
		local submitted = payload.response
		if item.choices then submitted = item.choices[string.byte(payload.response)-64] end
		local result = {status='scored', attemptId=state.attemptId, correct=correct,
			skillId=item.primarySkillId,skillLabel=item.skillLabel,models=modelSnapshot,
			satEligible=attempt.satEligible==true,
			evidenceReason=attempt.satEligible and 'independent' or (attempt.hintUsed and 'assisted' or 'repeat'),
			hintUsed=state.hintUsed == true,hintLevel=state.hintLevel or 0,
			submittedAnswer=submitted, correctAnswer=tostring(answer), explanation=item.explanation,
			takeaway=item.takeaway, errorExplanation=item.errorExplanation,patternFeedback=attempt.patternFeedback}
		state.results[state.attemptId] = result
		state.position = state.position + 1
		if correct then state.correct = state.correct + 1 end
		state.attemptId, state.processing, state.hintUsed = nil, false, nil
		state.selectedItem,state.selection,state.selectionLogged,state.hintLevel=nil,nil,nil,nil
		return result
	end
	function service.remove(player) sessions[player.UserId] = nil end
	return service
end
return TaskSessionService


