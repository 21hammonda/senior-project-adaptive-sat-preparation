--[[
	MasteryService.lua
	Updates comparable learner-model baselines from one server-authored attempt
	The historical mastery map remains in the profile for migration reference
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Evidence = require(ReplicatedStorage.Modules.Evidence)
local Models = require(ReplicatedStorage.Modules.LearnerModels)
local Taxonomy = require(ReplicatedStorage.Data.SkillTaxonomy)
local PlayerDataService = require(script.Parent.PlayerDataService)

local ShopEconomy = require(script.Parent.ShopEconomy)
local MasteryService = {}
local minMasteryEvidence = require(script.Parent.AdaptiveSelector).MIN_EVIDENCE

function MasteryService.recordAttempt(player, attempt)
	local profile = PlayerDataService.get(player)
	for _, prior in ipairs(profile.recentAttempts or {}) do
		if prior.attemptId == attempt.attemptId then return Models.snapshot(profile)[attempt.skillId] end
	end
	Evidence.annotate(profile, attempt)
	local nextStates = Models.nextStates(profile.modelStates, attempt.skillId,
		attempt.correct, attempt.satEligible)
	Evidence.record(profile, attempt)
	profile.modelStates = nextStates
	if type(attempt.scopeId)=='string' and type(attempt.nextPosition)=='number' then
		profile.practiceGroups = profile.practiceGroups or {}
		profile.practiceGroups[attempt.scopeId] = {position=attempt.nextPosition,
			correct=attempt.correctInScope or 0,nextItemId=attempt.nextItemId}
		profile.activePracticeScope = attempt.scopeId
	end
	attempt.quillsEarned=ShopEconomy.attempt(profile,attempt,os.time())
	player:SetAttribute('Quills',profile.shop.quills)
	PlayerDataService.requestSave(player)
	return Models.snapshot(profile)[attempt.skillId]
end

-- Full mastery map for this player, keyed by skillId 
-- feeding this straight into the mastery-grid UI (or the 3D personal-study-room visualization)
function MasteryService.getSnapshot(player)
	local profile = PlayerDataService.get(player)
	local snapshot = {}
	for skillId, row in pairs(Models.snapshot(profile)) do
		if row.eligibleAttempts > 0 then snapshot[skillId] = row.BKT.estimate end
	end
	return snapshot
end

function MasteryService.getEvidenceSnapshot(player)
	local profile = PlayerDataService.get(player)
	local snapshot = {}
	for skillId, counts in pairs(profile.evidence or {}) do
		snapshot[skillId] = {attempts=counts.attempts, correct=counts.correct, incorrect=counts.incorrect,
			independentAttempts=counts.independentAttempts or 0,
			independentCorrect=counts.independentCorrect or 0,
			independentIncorrect=counts.independentIncorrect or 0,
			satEligibleAttempts=counts.satEligibleAttempts or 0,
			satEligibleCorrect=counts.satEligibleCorrect or 0,
			satEligibleIncorrect=counts.satEligibleIncorrect or 0,
			hintedAttempts=counts.hintedAttempts or 0,
			byFormat=counts.byFormat or {},
			byRepresentation=counts.byRepresentation or {},
			byTaskMode=counts.byTaskMode or {}}
	end
	return snapshot
end

function MasteryService.getModelSnapshot(player)
	return Models.snapshot(PlayerDataService.get(player))
end

function MasteryService.getSkillHistorySnapshot(player)
	local profile=PlayerDataService.get(player)
	local models=Models.snapshot(profile)
	local skills={}
	for skillId,definition in pairs(Taxonomy.Skills) do
		local counts=profile.evidence[skillId] or {}
		local stored=profile.skillHistory and profile.skillHistory[skillId] or {}
		local recent,eligibleRecent,eligibleCorrect={},0,0
		for i=#stored,1,-1 do
			local row=stored[i]
			table.insert(recent,{itemId=row.itemId,correct=row.correct,answeredAt=row.answeredAt,
				responseFormat=row.responseFormat,representation=row.representation,scopeId=row.scopeId,
				hintUsed=row.hintUsed,hintLevel=row.hintLevel or (row.hintUsed and 1 or 0),firstIndependentAttempt=row.firstIndependentAttempt,satEligible=row.satEligible})
			if row.satEligible and eligibleRecent<10 then
				eligibleRecent=eligibleRecent+1
				if row.correct then eligibleCorrect=eligibleCorrect+1 end
			end
		end
		local model=models[skillId]
		local estimate=model and model.eligibleAttempts>=minMasteryEvidence and model.BKT.estimate or nil
		skills[skillId]={skillId=skillId,skillLabel=definition.displayName,domainCode=definition.domainCode,
			masteryEstimate=estimate,
			modelEstimates=estimate and {
				BKT=estimate,
				BetaBernoulli=model.BetaBernoulli.estimate,
				Recency=model.Recency.hasEvidence and model.Recency.estimate or nil,
				recencyPartial=model.Recency.partialHistory or nil,
			} or nil,
			attempts=counts.attempts or 0,correct=counts.correct or 0,
			independentAttempts=counts.independentAttempts or 0,
			satEligibleAttempts=counts.satEligibleAttempts or 0,
			satEligibleCorrect=counts.satEligibleCorrect or 0,
			hintedAttempts=counts.hintedAttempts or 0,
			recentEligible=eligibleRecent,recentEligibleCorrect=eligibleCorrect,recent=recent}
	end
	return {status='ok',historyBackfilled=profile.historyBackfilled==true,skills=skills}
end

return MasteryService
