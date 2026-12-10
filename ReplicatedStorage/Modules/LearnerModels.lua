-- Comparable, uncalibrated learner-model baselines
-- All consume only first, independent SAT-format attempts - No value here is an SAT score :D
local BKT = require(script.Parent.BKT)
local Recency = require(script.Parent.Recency)
local Models = {}

Models.Definitions = {
	Recency = {initial=Recency.initial, update=Recency.update, estimate=function(state) return state.value end},
	BKT = {
		initial = function() return BKT.DEFAULT_PARAMS.pInit end,
		update = function(state, correct) return BKT.update(state, correct, BKT.DEFAULT_PARAMS) end,
		estimate = function(state) return state end,
	},
	BetaBernoulli = {
		initial = function() return {correct=0, incorrect=0} end,
		update = function(state, correct)
			return {correct=state.correct + (correct and 1 or 0),
				incorrect=state.incorrect + (correct and 0 or 1)}
		end,
		estimate = function(state)
			return (state.correct + 1) / (state.correct + state.incorrect + 2)
		end,
	},
}

function Models.nextStates(existing, skillId, correct, eligible)
	local nextStates = {}
	for name, definition in pairs(Models.Definitions) do
		local source = existing and existing[name] or nil
		local states = {}
		if type(source) == 'table' then
			for key, value in pairs(source) do states[key] = value end
		end
		if eligible then
			local current = states[skillId] or definition.initial()
			states[skillId] = definition.update(current, correct)
		end
		nextStates[name] = states
	end
	return nextStates
end

function Models.snapshot(profile)
	local result = {}
	for skillId, counts in pairs(profile.evidence or {}) do
		local row = {eligibleAttempts=counts.satEligibleAttempts or 0,
			eligibleCorrect=counts.satEligibleCorrect or 0,
			eligibleIncorrect=counts.satEligibleIncorrect or 0,
			exposureHistoryComplete=profile.exposureHistoryComplete ~= false}
		for name, definition in pairs(Models.Definitions) do
			local state = profile.modelStates and profile.modelStates[name] and profile.modelStates[name][skillId]
			state = state or definition.initial()
			row[name] = {estimate=definition.estimate(state),
				calibrated=false}
			if name == 'Recency' then
				row[name].observations=state.count
				row[name].hasEvidence=state.count>0
				row[name].partialHistory=state.partialHistory
				row[name].weight=Recency.WEIGHT
			end
			if name == 'BetaBernoulli' then
				local alpha, beta = state.correct + 1, state.incorrect + 1
				local total = alpha + beta
				row[name].correctEvidence = state.correct
				row[name].incorrectEvidence = state.incorrect
				row[name].posteriorStdDev = math.sqrt(alpha * beta / (total * total * (total + 1)))
			end
		end
		result[skillId] = row
	end
	return result
end

return Models
