-- Persistence remains a prototype without cross-server session locking
local DataStoreService = game:GetService('DataStoreService')
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local Recency = require(game:GetService('ReplicatedStorage').Modules.Recency)
local Selector = require(script.Parent.AdaptiveSelector)
local function hintLevel(row)
 local n=row.hintLevel
 if type(n)=='number' and n==math.floor(n) and n>=0 and n<=3 then return n end
 return row.hintUsed==true and 1 or 0
end
local ShopEconomy = require(script.Parent.ShopEconomy)
local Onboarding = require(script.Parent.OnboardingService)
local Service = {}
local cache, loading, canSave, saving, saveQueued = {}, {}, {}, {}, {}
local dirtyVersion, savedVersion = {}, {}
local persistenceMessage = {}
local AUTOSAVE_INTERVAL = 30
-- Studio uses a separate store in the same published experience, keyed by UserId
-- Play sessions in Studio so resume each other without touching live profiles
local studioProfile = RunService:IsStudio()
local storeName = studioProfile and 'PlayerMastery_Studio_v1' or 'PlayerMastery_v1'
local function copy(value)
	if type(value)~='table' then return value end
	local result={}
	for key,entry in pairs(value) do result[key]=copy(entry) end
	return result
end
local store
local storeOk, openedStore = pcall(function() return DataStoreService:GetDataStore(storeName) end)
if storeOk then store = openedStore end
local function unavailableMessage(err)
	if RunService:IsStudio() and game.GameId == 0 then
		return 'Publish this experience, then enable Studio Access to API Services in Experience Settings > Security. Restart Play to test saving.'
	end
	local detail = tostring(err or ''):lower()
	if RunService:IsStudio() and (detail:find('studioaccesstoapisnotallowed', 1, true) or
		detail:find('api service', 1, true) or detail:find('403', 1, true)) then
		return 'Studio API access is off. In Experience Settings > Security, enable Studio Access to API Services, save, then restart Play.'
	end
	return 'Your profile could not be loaded from DataStore. This session is temporary; check Studio Output and retry in a new Play session.'
end
function Service.load(player)
	local id = player.UserId
	if cache[id] or loading[id] then return end
	loading[id] = true
	local ok, data = storeOk, openedStore
	if store then ok, data = pcall(function() return store:GetAsync('Player_' .. id) end) end
	if player.Parent ~= Players then loading[id] = nil; return end
	local valid = data == nil or (type(data) == 'table' and type(data.mastery) == 'table')
	local profile = {schemaVersion=11, mastery={}, evidence={}, recentAttempts={},
		itemExposure={}, modelStates={BKT={}, BetaBernoulli={}, Recency={}}, selectionLog={}, exposureHistoryComplete=true,
		reviewItems={}, flashcardDecks={}, practiceGroups={}, activePracticeScope=nil, saveRevision=0,
		assessmentHistory={}, skillHistory={}, historyBackfilled=false}
	if ok and valid and data then
        if type(data.assessmentHistory)=='table' then
         for _,row in ipairs(data.assessmentHistory) do
          if type(row)=='table' and type(row.id)=='string' and type(row.correct)=='number' and type(row.total)=='number' and type(row.answered)=='number' and type(row.elapsed)=='number' and type(row.minutes)=='number' and type(row.section)=='string' then
           table.insert(profile.assessmentHistory,{id=row.id,at=row.at,correct=row.correct,total=row.total,answered=row.answered,elapsed=row.elapsed,minutes=row.minutes,section=row.section,reason=row.reason,format=row.format})
           if #profile.assessmentHistory>20 then table.remove(profile.assessmentHistory,1) end
          end
         end
        end
		if type(data.saveRevision)=='number' and data.saveRevision>=0 and data.saveRevision==math.floor(data.saveRevision) then
			profile.saveRevision=data.saveRevision
		end
		profile.exposureHistoryComplete = type(data.itemExposure) == 'table' and data.exposureHistoryComplete ~= false
		for skill, value in pairs(data.mastery) do
			if type(skill) == 'string' and type(value) == 'number' and value >= 0 and value <= 1 then profile.mastery[skill] = value end
		end
		if type(data.evidence) == 'table' then
			for skill, counts in pairs(data.evidence) do
				if type(skill) == 'string' and type(counts) == 'table' and
					type(counts.attempts) == 'number' and type(counts.correct) == 'number' and type(counts.incorrect) == 'number' and
					counts.attempts >= 0 and counts.correct >= 0 and counts.incorrect >= 0 and
					counts.attempts == counts.correct + counts.incorrect then
					local independentAttempts = type(counts.independentAttempts) == 'number' and counts.independentAttempts or 0
					local independentCorrect = type(counts.independentCorrect) == 'number' and counts.independentCorrect or 0
					local independentIncorrect = type(counts.independentIncorrect) == 'number' and counts.independentIncorrect or 0
					if independentAttempts < 0 or independentAttempts > counts.attempts or
						independentCorrect < 0 or independentIncorrect < 0 or
						independentCorrect + independentIncorrect ~= independentAttempts then
						independentAttempts, independentCorrect, independentIncorrect = 0, 0, 0
					end
					local satEligibleAttempts = type(counts.satEligibleAttempts) == 'number' and counts.satEligibleAttempts or 0
					local satEligibleCorrect = type(counts.satEligibleCorrect) == 'number' and counts.satEligibleCorrect or 0
					local satEligibleIncorrect = type(counts.satEligibleIncorrect) == 'number' and counts.satEligibleIncorrect or 0
					if satEligibleAttempts < 0 or satEligibleAttempts > independentAttempts or
						satEligibleCorrect < 0 or satEligibleIncorrect < 0 or
						satEligibleCorrect + satEligibleIncorrect ~= satEligibleAttempts then
						satEligibleAttempts, satEligibleCorrect, satEligibleIncorrect = 0, 0, 0
					end
					profile.evidence[skill] = {attempts=counts.attempts, correct=counts.correct,
						incorrect=counts.incorrect, independentAttempts=independentAttempts,
						independentCorrect=independentCorrect, independentIncorrect=independentIncorrect,
						satEligibleAttempts=satEligibleAttempts, satEligibleCorrect=satEligibleCorrect,
						satEligibleIncorrect=satEligibleIncorrect,
						hintedAttempts=type(counts.hintedAttempts) == 'number' and counts.hintedAttempts or 0,
						byFormat=type(counts.byFormat) == 'table' and counts.byFormat or {},
						byRepresentation=type(counts.byRepresentation) == 'table' and counts.byRepresentation or {},
						byTaskMode=type(counts.byTaskMode) == 'table' and counts.byTaskMode or {}}
				end
			end
		end
		if type(data.recentAttempts) == 'table' then
			for _, attempt in ipairs(data.recentAttempts) do
				if type(attempt) == 'table' and type(attempt.attemptId) == 'string' and type(attempt.itemId) == 'string' and
					type(attempt.skillId) == 'string' and type(attempt.correct) == 'boolean' then
					table.insert(profile.recentAttempts, {attemptId=attempt.attemptId, itemId=attempt.itemId,
						skillId=attempt.skillId, correct=attempt.correct,
						response=type(attempt.response) == 'string' and attempt.response:sub(1,64) or nil,
						answeredAt=attempt.answeredAt,
						responseFormat=attempt.responseFormat, representation=attempt.representation,
						taskMode=attempt.taskMode, hintUsed=attempt.hintUsed == true,hintLevel=hintLevel(attempt),
						scopeId=type(attempt.scopeId)=='string' and attempt.scopeId or nil,
						firstAttempt=attempt.firstAttempt == true,
						firstIndependentAttempt=attempt.firstIndependentAttempt == true,
						satEligible=attempt.satEligible == true})
				end
			end
			while #profile.recentAttempts > 100 do table.remove(profile.recentAttempts, 1) end
		end
		if type(data.skillHistory)=='table' then
			profile.historyBackfilled=data.historyBackfilled==true
			for skillId,history in pairs(data.skillHistory) do
				if type(skillId)=='string' and #skillId<=64 and type(history)=='table' then
					local recent={}
					for _,row in ipairs(history) do
						if type(row)=='table' and type(row.attemptId)=='string' and type(row.itemId)=='string' and
							type(row.correct)=='boolean' then
							table.insert(recent,{attemptId=row.attemptId,itemId=row.itemId,correct=row.correct,
								answeredAt=type(row.answeredAt)=='number' and row.answeredAt or 0,
								responseFormat=type(row.responseFormat)=='string' and row.responseFormat or 'unknown',
								representation=type(row.representation)=='string' and row.representation or 'unknown',
								scopeId=type(row.scopeId)=='string' and row.scopeId or nil,
								hintUsed=row.hintUsed==true,hintLevel=hintLevel(row),firstIndependentAttempt=row.firstIndependentAttempt==true,
								satEligible=row.satEligible==true})
							if #recent>20 then table.remove(recent,1) end
						end
					end
					profile.skillHistory[skillId]=recent
				end
			end
		elseif next(profile.evidence)~=nil then
			profile.historyBackfilled=true
			for _,row in ipairs(profile.recentAttempts) do
				local recent=profile.skillHistory[row.skillId] or {}
				table.insert(recent,{attemptId=row.attemptId,itemId=row.itemId,correct=row.correct,
					answeredAt=type(row.answeredAt)=='number' and row.answeredAt or 0,
					responseFormat=row.responseFormat or 'unknown',representation=row.representation or 'unknown',
					scopeId=row.scopeId,hintUsed=row.hintUsed,hintLevel=hintLevel(row),firstIndependentAttempt=row.firstIndependentAttempt,
					satEligible=row.satEligible})
				if #recent>20 then table.remove(recent,1) end
				profile.skillHistory[row.skillId]=recent
			end
		end
		if type(data.itemExposure) == 'table' then
			for itemId, count in pairs(data.itemExposure) do
				if type(itemId) == 'string' and type(count) == 'number' and count >= 0 and count == math.floor(count) then
					profile.itemExposure[itemId] = count
				end
			end
		else
			for _, attempt in ipairs(profile.recentAttempts) do
				profile.itemExposure[attempt.itemId] = (profile.itemExposure[attempt.itemId] or 0) + 1
			end
		end
		if type(data.modelStates) == 'table' then
			for skill, value in pairs(type(data.modelStates.BKT) == 'table' and data.modelStates.BKT or {}) do
				if type(skill) == 'string' and type(value) == 'number' and value >= 0 and value <= 1 then
					profile.modelStates.BKT[skill] = value
				end
			end
			for skill, state in pairs(type(data.modelStates.BetaBernoulli) == 'table' and data.modelStates.BetaBernoulli or {}) do
				if type(skill) == 'string' and type(state) == 'table' and
					type(state.correct) == 'number' and type(state.incorrect) == 'number' and
					state.correct >= 0 and state.incorrect >= 0 then
					profile.modelStates.BetaBernoulli[skill] = {correct=state.correct, incorrect=state.incorrect}
				end
			end
		end
		if type(data.reviewItems) == 'table' then
			local count = 0
			for itemId, saved in pairs(data.reviewItems) do
				if count >= 200 then break end
				if type(itemId) == 'string' and type(saved) == 'table' then
					local reasons = {}
					local allowed = {guessed=true, missed=true, tricky=true, remember=true, similar=true}
					for _, reason in ipairs(type(saved.reasons) == 'table' and saved.reasons or {}) do
						if allowed[reason] and #reasons < 5 then table.insert(reasons, reason) end
					end
					profile.reviewItems[itemId] = {itemId=itemId, reasons=reasons,
						note=type(saved.note) == 'string' and saved.note:sub(1,300) or '',
						savedAt=type(saved.savedAt) == 'number' and saved.savedAt or 0}
					count = count + 1
				end
			end
		end
		if type(data.flashcardDecks) == 'table' then
			for _, deck in ipairs(data.flashcardDecks) do
				if #profile.flashcardDecks >= 20 then break end
				if type(deck) == 'table' and type(deck.id) == 'string' and type(deck.name) == 'string' then
					local clean = {id=deck.id:sub(1,64), name=deck.name:sub(1,50), cards={}}
					for _, card in ipairs(type(deck.cards) == 'table' and deck.cards or {}) do
						if #clean.cards >= 100 then break end
						if type(card) == 'table' and type(card.id) == 'string' and type(card.front) == 'string' and type(card.back) == 'string' then
							table.insert(clean.cards,{id=card.id:sub(1,64),sourceItemId=type(card.sourceItemId)=='string' and card.sourceItemId or nil,
								front=card.front:sub(1,300),back=card.back:sub(1,500)})
						end
					end
					table.insert(profile.flashcardDecks,clean)
				end
			end
		end
		if type(data.practiceGroups) == 'table' then
			for scopeId, progress in pairs(data.practiceGroups) do
				if type(scopeId)=='string' and #scopeId<=64 and type(progress)=='table' and
					type(progress.position)=='number' and progress.position>=1 and progress.position==math.floor(progress.position) and
					type(progress.correct)=='number' and progress.correct>=0 and progress.correct==math.floor(progress.correct) and
					progress.correct<=progress.position-1 then
					profile.practiceGroups[scopeId]={position=progress.position,correct=progress.correct,
						nextItemId=type(progress.nextItemId)=='string' and progress.nextItemId or nil}
				end
			end
		end
		if type(data.activePracticeScope)=='string' and #data.activePracticeScope<=64 then
			profile.activePracticeScope=data.activePracticeScope
		end
	end
	profile.telemetry=require(script.Parent.TelemetryService).restore(ok and valid and data and data.telemetry)
	profile.onboarding=Onboarding.restore(ok and valid and data and data.onboarding)
	profile.shop=ShopEconomy.restore(ok and valid and data and data.shop,os.time())
	profile.modelStates.Recency=Recency.restore(profile,ok and valid and data and type(data.modelStates)=='table' and data.modelStates.Recency)
	profile.selectionLog=Selector.cleanLog(ok and valid and data and data.selectionLog)
	cache[id], canSave[id], loading[id] = profile, ok and valid and store ~= nil, nil
	if canSave[id] then
		persistenceMessage[id] = nil
	else
		persistenceMessage[id] = not valid and 'Stored profile data could not be read safely. This session is temporary; check Studio Output.' or unavailableMessage(data)
		warn('[PlayerData] Temporary profile for', player.Name, '(load unavailable or invalid; will not overwrite stored data):', data)
	end
end
function Service.isReady(player) return cache[player.UserId] ~= nil end
function Service.get(player) return assert(cache[player.UserId], 'Profile is not ready') end
function Service.isPersistent(player) return canSave[player.UserId] == true end
function Service.persistenceMessage(player) return persistenceMessage[player.UserId] end
function Service.profileKind() return studioProfile and 'studio-test' or 'live' end
function Service.getPracticeProgress(player)
	local profile=Service.get(player)
	return profile.practiceGroups, profile.activePracticeScope
end
function Service.setActivePracticeScope(player,scopeId)
	local profile=Service.get(player)
	if profile.activePracticeScope~=scopeId then
		profile.activePracticeScope=scopeId
		Service.requestSave(player)
	end
end
function Service.getMastery(player, skillId) return Service.get(player).mastery[skillId] or 0.3 end
function Service.setMastery(player, skillId, value) Service.get(player).mastery[skillId] = value end
function Service.save(player)
	local id = player.UserId
	if not canSave[id] or not cache[id] then return false end
	while saving[id] do task.wait(0.1) end
	if not canSave[id] or not cache[id] then return false end
	saving[id] = true
	local profile = cache[id]
	local version = dirtyVersion[id] or 0
	local expectedRevision=profile.saveRevision or 0
	local snapshot=copy(profile)
	local nextRevision=expectedRevision+1
	local saveId=tostring(os.time())..':'..tostring(math.random(1,1000000000))
	snapshot.saveRevision=nextRevision
	snapshot.lastSaveId=saveId
	local ok, result, err, conflict
	for attempt=1,3 do
		conflict=false
		ok, result = pcall(function()
			return store:UpdateAsync('Player_' .. id,function(current)
				local revision=type(current)=='table' and current.saveRevision or 0
				if revision==nextRevision and type(current)=='table' and current.lastSaveId==saveId then return current end
				if revision~=expectedRevision then conflict=true; return nil end
				return snapshot
			end)
		end)
		if ok and result~=nil then break end
		if ok and conflict then
			canSave[id]=false
			persistenceMessage[id]='Another session saved newer profile data. Rejoin before saving more review changes.'
			warn('[PlayerData] Save stopped for',player.Name,'because another session has newer data')
			break
		end
		err=result
		if attempt<3 then task.wait(math.min(2^(attempt-1),4)+math.random()) end
	end
	local saved=ok and result~=nil
	if saved then
		profile.saveRevision=nextRevision
		profile.lastSaveId=saveId
		savedVersion[id]=version
	elseif not conflict then warn('[PlayerData] Save failed after retries:',err) end
	saving[id] = nil
	if saved and player.Parent==Players and (dirtyVersion[id] or 0)>version then Service.requestSave(player,false) end
	return saved
end
function Service.requestSave(player, changed)
	local id = player.UserId
	if not canSave[id] then return end
	if changed~=false then dirtyVersion[id]=(dirtyVersion[id] or 0)+1 end
	if saveQueued[id] then return end
	saveQueued[id] = true
	task.delay(AUTOSAVE_INTERVAL, function()
		saveQueued[id] = nil
		if player.Parent == Players and cache[id] and (dirtyVersion[id] or 0)>(savedVersion[id] or 0) then
			if not Service.save(player) then Service.requestSave(player,false) end
		end
	end)
end
Players.PlayerRemoving:Connect(function(player)
 if Service.beforeRemove then pcall(Service.beforeRemove,player) end
	Service.save(player)
	cache[player.UserId], loading[player.UserId], canSave[player.UserId], saveQueued[player.UserId] = nil, nil, nil, nil
	dirtyVersion[player.UserId], savedVersion[player.UserId] = nil, nil
	persistenceMessage[player.UserId] = nil
end)
game:BindToClose(function()
	for _, player in ipairs(Players:GetPlayers()) do Service.save(player) end
end)
return Service


