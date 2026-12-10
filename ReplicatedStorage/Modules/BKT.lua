--[[
	BKT.lua
	Standard Bayesian Knowledge Tracing update (Corbett & Anderson, 1994) also in research folder
	https://github.com/CAHLR/OATutor

	pKnown   = probability the student already knows the skill, before this attempt
	correct  = whether they answered correctly just now
	params   = { pInit, pTransit, pSlip, pGuess } ------ I also defined DEFAULT_PARAMS below

	Returns the updated P(known) to store for that student+skill

	This basically mirrors the update loop found in OATutor's BKT engine (see the
	oatutor-architecture-findings project doc) but is a from-scratch,
	standard-formula implementation, not a copy of their file
]]

-- BKT table that will hold the parameters and update function
local BKT = {}

-- Starter parameters (expert priors then once pilot
-- response data) fit these per-skill instead of using one global set
-- ("empirical IRT/CDM" step in the item metadata schema)
-- Defines the four starting BKT parameters
BKT.DEFAULT_PARAMS = {
	-- Proposed starting probability that a player knows a skill. 
	-- Important detail: the update function does not read pInit; SO the actual starting 0.3 is currently supplied separately in [PlayerDataService.lua (line 29)]. 
	-- REMEMVER Changing only this line would not change the player’s starting value
	pInit = 0.3,      -- prior P(known) for a student who's attempted this skill 0 times
	pTransit = 0.15,  -- P(learns the skill on this attempt, if they didn't already know it)
	pSlip = 0.1,      -- P(gets it wrong despite knowing the skill)
	pGuess = 0.25,    -- P(gets it right despite NOT knowing the skill)
}

-- Begins BKT.update(pKnown, correct, params)
-- takes the current probability, whether the answer was correct, and optional parameters
function BKT.update(pKnown, correct, params)
	params = params or BKT.DEFAULT_PARAMS
	local pSlip, pGuess, pTransit = params.pSlip, params.pGuess, params.pTransit

	local pKnownGivenEvidence
	if correct then
		local pEvidence = pKnown * (1 - pSlip) + (1 - pKnown) * pGuess
		pKnownGivenEvidence = (pEvidence > 0) and (pKnown * (1 - pSlip)) / pEvidence or pKnown
	else
		local pEvidence = pKnown * pSlip + (1 - pKnown) * (1 - pGuess)
		pKnownGivenEvidence = (pEvidence > 0) and (pKnown * pSlip) / pEvidence or pKnown
	end

	return pKnownGivenEvidence + (1 - pKnownGivenEvidence) * pTransit
end

return BKT
