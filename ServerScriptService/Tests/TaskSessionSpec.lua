-- Run from Studio's server Command Bar after syncing:
-- require(game.ServerScriptService.Tests.TaskSessionSpec)()
-- Also executable in Lua with an injected module loader...
return function(Scoring, Session, Items)
	if not Scoring then
		local services = script.Parent.Parent.Services
		Scoring = require(services.ScoringService)
		Session = require(services.TaskSessionService)
		local pilot = require(script.Parent.Parent.Data.PilotItems)
		Items = {getAt=function(position) return pilot[position] end, count=function() return #pilot end}
	end
	for _, text in ipairs({'9', '9.0', '18/2', ' 9 ', '+9'}) do assert(Scoring.parseNumber(text) == 9, text) end
	for _, text in ipairs({'', '1/0', '0/0', 'nan', 'inf', '2+', '1//2', '1e999', string.rep('9',65)}) do assert(Scoring.parseNumber(text) == nil, text) end
	assert(Scoring.parseNumber('-3/2') == -1.5)
	assert(Scoring.parseNumber('.5') == 0.5)
	local records, serial = {}, 0
	local service = Session.new(Items, Scoring, function(player, attempt)
		table.insert(records, {player.UserId, attempt.skillId, attempt.correct, attempt.itemId, attempt.attemptId})
	end, function() serial=serial+1; return 'attempt-' .. serial end)
	local a, b = {UserId=1}, {UserId=2}
	local first = service.request(a)
	assert(first.status == 'item' and first.correctAnswer == nil and first.explanation == nil)
	assert(service.request(a).attemptId == first.attemptId)
	assert(service.request(b).attemptId ~= first.attemptId)
	assert(service.submit(b, {attemptId=first.attemptId, response='B'}).status == 'stale_attempt')
	assert(service.submit(a, nil).status == 'invalid_input')
	assert(service.submit(a, {attemptId=first.attemptId, response='not-a-choice'}).status == 'invalid_input')
	assert(#records == 0)
	local result = service.submit(a, {attemptId=first.attemptId, response='B'})
	assert(result.status == 'scored' and result.correct and #records == 1)
	assert(service.submit(a, {attemptId=first.attemptId, response='A'}) == result and #records == 1)
	local second = service.request(a)
	assert(second.position == 2)
	assert(service.submit(a, {attemptId=second.attemptId, response='1/0'}).status == 'invalid_input')
	assert(#records == 1)
	assert(service.submit(a, {attemptId=second.attemptId, response='18/2'}).correct)
	for position=3,Items.count() do
		local public = service.request(a)
		local item = Items.getAt(position)
		local response
		if item.choices then
			for i, choice in ipairs(item.choices) do if choice == item.correctAnswer then response=string.char(64+i) end end
		else response=item.correctAnswer[1] end
		assert(item.explanation and item.takeaway and response)
		assert(service.submit(a, {attemptId=public.attemptId, response=response}).correct)
	end
	local done = service.request(a)
	assert(done.status == 'complete' and done.answered == 6 and done.correct == 6 and #records == 6)
	local other = service.request(b)
	assert(other.position == 1)
	assert(service.submit(b, {attemptId=other.attemptId, response='A'}).correct == false)
	service.remove(a)
	assert(service.request(a).position == 1)
	-- A yielding recorder cannot accept a concurrent second submission
	local count=0
	local locked = Session.new(Items, Scoring, function() count=count+1; coroutine.yield() end, function() return 'locked' end)
	local pending=locked.request(a)
	local thread=coroutine.create(function() locked.submit(a, {attemptId=pending.attemptId,response='B'}) end)
	assert(coroutine.resume(thread))
	assert(locked.submit(a, {attemptId=pending.attemptId,response='B'}).status == 'busy')
	assert(coroutine.resume(thread))
	assert(locked.submit(a, {attemptId=pending.attemptId,response='B'}).status == 'scored' and count == 1)
	local hintRecords = {}
	local hintItem = {itemId='hint-item', primarySkillId='M-ALG-01',
		stemText='What is 1 + 1?', choices={'1','2','3','4'}, correctAnswer='2',
		hint='Add the two units.', explanation='1 + 1 = 2.', takeaway='Add units.', errorExplanation='Other choices do not add to 2.'}
	local hintItems = {getAt=function(position) return position == 1 and hintItem or nil end,
		count=function() return 1 end}
	local hinted = Session.new(hintItems, Scoring, function(_, attempt) table.insert(hintRecords, attempt) end,
		function() return 'hint-attempt' end)
	local hintRequest = hinted.request(a)
	assert(hintRequest.hasHint and hintRequest.hintUsed == false)
	assert(hinted.requestHint(a, hintRequest.attemptId).status == 'hint')
	assert(hinted.request(a).hintUsed == true)
	assert(hinted.submit(a, {attemptId=hintRequest.attemptId,response='B'}).status == 'scored')
	assert(#hintRecords == 1 and hintRecords[1].hintUsed == true)
	assert(hintRecords[1].responseFormat == 'multiple_choice' and hintRecords[1].taskMode == 'sat_format')
	local scopedItems = {
		hasScope=function(scope) return scope=='subject:RW' or scope=='subject:M' end,
		count=function(scope) return scope=='subject:RW' and 1 or scope=='subject:M' and 1 or 2 end,
		getAt=function(position,scope)
			if position~=1 then return nil end
			if scope=='subject:RW' then return hintItem end
			if scope=='subject:M' then return Items.getAt(2) end
			return Items.getAt(position)
		end,
	}
	local scopedRecords = {}
	local scoped = Session.new(scopedItems,Scoring,function(_,attempt) table.insert(scopedRecords,attempt) end,
		function() serial=serial+1; return 'scoped-'..serial end)
	assert(scoped.select(a,'unknown').status=='invalid_scope')
	assert(scoped.select(a,'subject:RW').status=='selected')
	local rw = scoped.request(a)
	assert(rw.total==1 and rw.scopeId=='subject:RW')
	assert(scoped.select(a,'subject:M').status=='selected')
	local math = scoped.request(a)
	assert(math.total==1 and math.scopeId=='subject:M' and math.attemptId~=rw.attemptId)
	assert(scoped.select(a,'subject:RW').status=='selected')
	assert(scoped.request(a).attemptId==rw.attemptId)
	local rwResult = scoped.submit(a,{attemptId=rw.attemptId,response='B'})
	assert(rwResult.status=='scored' and #scopedRecords==1)
	assert(scoped.select(a,'subject:M').status=='selected')
	assert(scoped.submit(a,{attemptId=rw.attemptId,response='B'})==rwResult and #scopedRecords==1)
	assert(scoped.request(a).attemptId==math.attemptId)
	local savedProgress={practiceGroups={},activePracticeScope=nil}
	local resumeItems={
		hasScope=function(scope) return scope=='skill:M-ALG-01' end,
		count=function() return 2 end,
		getAt=function(position) return position<=2 and Items.getAt(position) or nil end,
		findPosition=function(_,itemId)
			for position=1,2 do if Items.getAt(position).itemId==itemId then return position end end
		end,
	}
	local callbacks={read=function() return savedProgress.practiceGroups,savedProgress.activePracticeScope end,
		select=function(_,scope) savedProgress.activePracticeScope=scope end}
	local resumeRecords={}
	local function saveAttempt(_,attempt)
		table.insert(resumeRecords,attempt)
		savedProgress.practiceGroups[attempt.scopeId]={position=attempt.nextPosition,
			correct=attempt.correctInScope,nextItemId=attempt.nextItemId}
	end
	local firstRun=Session.new(resumeItems,Scoring,saveAttempt,function() serial=serial+1; return 'resume-'..serial end,callbacks)
	assert(firstRun.select(a,'skill:M-ALG-01').status=='selected')
	local firstPractice=firstRun.request(a)
	assert(firstPractice.position==1)
	assert(firstRun.submit(a,{attemptId=firstPractice.attemptId,response='B'}).status=='scored')
	assert(savedProgress.practiceGroups['skill:M-ALG-01'].position==2 and #resumeRecords==1)
	local secondRun=Session.new(resumeItems,Scoring,saveAttempt,function() serial=serial+1; return 'resume-'..serial end,callbacks)
	local resumed=secondRun.request(a)
	assert(resumed.scopeId=='skill:M-ALG-01' and resumed.position==2)
	assert(secondRun.submit(a,{attemptId=resumed.attemptId,response='9'}).status=='scored')
	assert(secondRun.request(a).status=='complete' and #resumeRecords==2)
	if script then
		local Evidence = require(game:GetService('ReplicatedStorage').Modules.Evidence)
		local Models = require(game:GetService('ReplicatedStorage').Modules.LearnerModels)
		local profile = {evidence={}, recentAttempts={}, itemExposure={}, modelStates={}}
		local first = {attemptId='one', itemId='sample', skillId='M-ALG-01', correct=true,
			answeredAt=1, responseFormat='multiple_choice', representation='text',
			taskMode='sat_format', hintUsed=false}
		Evidence.annotate(profile, first)
		profile.modelStates = Models.nextStates(profile.modelStates, first.skillId, first.correct, first.satEligible)
		Evidence.record(profile, first)
		local repeated = {attemptId='two', itemId='sample', skillId='M-ALG-01', correct=false,
			answeredAt=2, responseFormat='multiple_choice', representation='text',
			taskMode='sat_format', hintUsed=false}
		Evidence.annotate(profile, repeated)
		profile.modelStates = Models.nextStates(profile.modelStates, repeated.skillId, repeated.correct, repeated.satEligible)
		Evidence.record(profile, repeated)
		assert(profile.evidence['M-ALG-01'].attempts == 2)
		assert(profile.evidence['M-ALG-01'].correct == 1 and profile.evidence['M-ALG-01'].incorrect == 1)
		assert(profile.evidence['M-ALG-01'].independentAttempts == 1)
		assert(profile.modelStates.BetaBernoulli['M-ALG-01'].correct == 1)
		assert(not repeated.firstIndependentAttempt)
	end
	print('PASS: numeric parsing, invalid input, private payload, resume, player isolation, duplicate/retry, six-item scoring, cleanup and in-flight lock')
end
