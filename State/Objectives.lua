local AMT = select(2, ...)

local State = AMT.State

local CRITERIA_TYPE_DUNGEON_ENCOUNTER = 165

-- A journal nobody has opened this session can come back empty, so a key gets a few tries, not one per update.
local MAX_JOURNAL_READS = 10

-- Table addressing inconsistencies in some dungeons.
-- e.g. Pit of Saron's Quarry Camps reporting 1/6 instead of 6/6
local UNRELIABLE_ELAPSED = {
	[556] = { [3] = true },
}

---@class AMTObjectives
local Objectives = {}
AMT.Objectives = Objectives

---@param mapID integer?
---@param index integer
---@param info ScenarioCriteriaInfo
---@return integer
local function ResolveCompletion(mapID, index, info)
	local now = select(2, GetWorldElapsedTime(1))
	local quirks = mapID and UNRELIABLE_ELAPSED[mapID]

	if quirks and quirks[index] then
		return math.floor(now * 1000)
	end

	return math.floor((now - (info.elapsed or 0)) * 1000)
end

---@type table<integer, string> dungeon encounter ID > the journal's name for that boss
local journalNames = {}

---@type integer? the dungeon the names were read for
local journalMapID

local journalReads = 0

local function ReadJournal()
	local journalID = C_EncounterJournal.GetInstanceForGameMap(select(8, GetInstanceInfo()))

	if not journalID then
		return
	end

	local selected = EncounterJournal and EncounterJournal.instanceID

	-- The journal lists no encounters for an instance until one has been selected.
	EJ_SelectInstance(journalID)

	local index = 1
	local name, _, _, _, _, _, encounterID = EJ_GetEncounterInfoByIndex(index, journalID)

	while name and encounterID do
		journalNames[encounterID] = name
		index = index + 1
		name, _, _, _, _, _, encounterID = EJ_GetEncounterInfoByIndex(index, journalID)
	end

	-- Selecting is global, so an open journal goes back to the instance the player was reading.
	if selected and selected ~= journalID then
		EJ_SelectInstance(selected)
	end
end

-- The criteria text is the boss's name plus a localized "defeated". The journal has the name alone, in the
-- player's language, under the same encounter ID.
---@param mapID integer?
---@param fresh boolean a key that has no objectives yet
---@return table<integer, string> names empty until the journal answers
local function JournalNames(mapID, fresh)
	if journalMapID ~= mapID then
		wipe(journalNames)
		journalMapID = mapID
		journalReads = 0
	elseif fresh then
		journalReads = 0
	end

	if mapID and not next(journalNames) and journalReads < MAX_JOURNAL_READS then
		journalReads = journalReads + 1
		ReadJournal()
	end

	return journalNames
end

function Objectives.Update()
	---@type ScenarioStepInfo?
	local step = C_ScenarioInfo.GetScenarioStepInfo()

	if not step or step.numCriteria <= 0 then
		return
	end

	local state = State.current
	local objectives = state.objectives
	local names = JournalNames(state.mapID, #objectives == 0)
	local changed = false
	local slot = 0

	for index = 1, step.numCriteria do
		---@type ScenarioCriteriaInfo?
		local info = C_ScenarioInfo.GetCriteriaInfo(index)

		if info and not info.isWeightedProgress then
			slot = slot + 1

			local objective = objectives[slot]

			if not objective or objective.description ~= info.description then
				---@type AMTObjective
				objective = {
					description = info.description,
					dungeonEncounterID = info.criteriaType == CRITERIA_TYPE_DUNGEON_ENCOUNTER and info.assetID or nil,
				}

				objectives[slot] = objective
				changed = true
			end

			local name = objective.dungeonEncounterID and names[objective.dungeonEncounterID]

			if name and objective.name ~= name then
				objective.name = name
				changed = true
			end

			if info.completed and not objective.completedAtMS then
				objective.completedAtMS = ResolveCompletion(state.mapID, index, info)
				changed = true
			end
		end
	end

	-- Tazavesh reports every boss from both wings. Removes wrong wing bosses once timer starts.
	for extra = #objectives, slot + 1, -1 do
		objectives[extra] = nil
		changed = true
	end

	if changed then
		State.MarkDirty("objectives")
	end
end
