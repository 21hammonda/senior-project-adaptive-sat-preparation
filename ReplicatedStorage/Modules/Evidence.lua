-- Pure evidence accumulator - One accepted submission contributes one attempt.
local Evidence = {}
Evidence.MAX_RECENT = 100
Evidence.MAX_SKILL_RECENT = 20
local function bump(buckets, key, attempt)
	key = key or 'unknown'
	local counts = buckets[key]
	if type(counts) ~= 'table' or type(counts.attempts) ~= 'number' or type(counts.correct) ~= 'number' then
		counts = {attempts=0, correct=0, independentAttempts=0, independentCorrect=0}
	end
	counts.attempts = counts.attempts + 1
	if attempt.correct then counts.correct = counts.correct + 1 end
	if attempt.firstIndependentAttempt then
		counts.independentAttempts = (counts.independentAttempts or 0) + 1
		if attempt.correct then counts.independentCorrect = (counts.independentCorrect or 0) + 1 end
	end
	buckets[key] = counts
end

function Evidence.annotate(profile, attempt)
	local prior = profile.itemExposure and profile.itemExposure[attempt.itemId] or 0
	attempt.firstAttempt = prior == 0
	attempt.firstIndependentAttempt = attempt.firstAttempt and not attempt.hintUsed
	attempt.satEligible = attempt.firstIndependentAttempt and attempt.taskMode == 'sat_format'
	return attempt
end

function Evidence.record(profile, attempt)
	assert(type(attempt) == 'table' and type(attempt.skillId) == 'string')
	assert(type(attempt.itemId) == 'string' and type(attempt.attemptId) == 'string')
	assert(type(attempt.correct) == 'boolean')
	profile.evidence = profile.evidence or {}
	profile.recentAttempts = profile.recentAttempts or {}
	profile.skillHistory = profile.skillHistory or {}
	profile.itemExposure = profile.itemExposure or {}
	local skill = profile.evidence[attempt.skillId] or {attempts = 0, correct = 0, incorrect = 0,
		independentAttempts=0, independentCorrect=0, independentIncorrect=0,
		satEligibleAttempts=0, satEligibleCorrect=0, satEligibleIncorrect=0}
	skill.attempts = skill.attempts + 1
	if attempt.correct then skill.correct = skill.correct + 1 else skill.incorrect = skill.incorrect + 1 end
	if attempt.firstIndependentAttempt then
		skill.independentAttempts = (skill.independentAttempts or 0) + 1
		if attempt.correct then skill.independentCorrect = (skill.independentCorrect or 0) + 1
		else skill.independentIncorrect = (skill.independentIncorrect or 0) + 1 end
	end
	if attempt.satEligible then
		skill.satEligibleAttempts = (skill.satEligibleAttempts or 0) + 1
		if attempt.correct then skill.satEligibleCorrect = (skill.satEligibleCorrect or 0) + 1
		else skill.satEligibleIncorrect = (skill.satEligibleIncorrect or 0) + 1 end
	end
	skill.hintedAttempts = (skill.hintedAttempts or 0) + (attempt.hintUsed and 1 or 0)
	skill.byFormat = skill.byFormat or {}
	skill.byRepresentation = skill.byRepresentation or {}
	skill.byTaskMode = skill.byTaskMode or {}
	bump(skill.byFormat, attempt.responseFormat, attempt)
	bump(skill.byRepresentation, attempt.representation, attempt)
	bump(skill.byTaskMode, attempt.taskMode, attempt)
	profile.evidence[attempt.skillId] = skill
	profile.itemExposure[attempt.itemId] = (profile.itemExposure[attempt.itemId] or 0) + 1
	table.insert(profile.recentAttempts, {
		attemptId = attempt.attemptId, itemId = attempt.itemId, skillId = attempt.skillId,
		correct = attempt.correct, response = attempt.response, answeredAt = attempt.answeredAt,
		responseFormat = attempt.responseFormat, representation = attempt.representation,
		taskMode = attempt.taskMode, hintUsed = attempt.hintUsed, hintLevel=attempt.hintLevel or 0,
		scopeId = attempt.scopeId,
		firstAttempt = attempt.firstAttempt, firstIndependentAttempt = attempt.firstIndependentAttempt,
		satEligible = attempt.satEligible,
	})
	if #profile.recentAttempts > Evidence.MAX_RECENT then table.remove(profile.recentAttempts, 1) end
	local recent = profile.skillHistory[attempt.skillId] or {}
	table.insert(recent, {attemptId=attempt.attemptId,itemId=attempt.itemId,
		correct=attempt.correct,answeredAt=attempt.answeredAt,
		responseFormat=attempt.responseFormat,representation=attempt.representation,
		scopeId=attempt.scopeId,hintUsed=attempt.hintUsed==true,hintLevel=attempt.hintLevel or 0,
		firstIndependentAttempt=attempt.firstIndependentAttempt==true,
		satEligible=attempt.satEligible==true})
	if #recent>Evidence.MAX_SKILL_RECENT then table.remove(recent,1) end
	profile.skillHistory[attempt.skillId]=recent
	return skill
end

return Evidence
