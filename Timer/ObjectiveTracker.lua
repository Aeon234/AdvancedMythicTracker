local AMT = select(2, ...)

---@class AMTObjectiveTracker
local Tracker = {}
AMT.ObjectiveTracker = Tracker

-- The client always filters this roleset, so the tag hides the frame without running Blizzard's tracker code
-- under our taint, while Blizzard keeps showing and hiding it underneath.
local BLOCKED_ROLESET = "alwaysBlocked"

---@type boolean
local hidden = false
---@type boolean
local applied = false

---@return { Toggle: fun(self: table, show: boolean?) }?
local function GetKalielsTracker()
	local api = _G.KalielsTracker

	return api and api.Toggle and api or nil
end

local function Apply()
	if applied == hidden then
		return
	end

	local kaliels = GetKalielsTracker()

	if kaliels then
		kaliels:Toggle(not hidden)
	elseif ObjectiveTrackerFrame then
		if hidden then
			ObjectiveTrackerFrame:AddRoleset(BLOCKED_ROLESET)
		else
			ObjectiveTrackerFrame:RemoveRoleset(BLOCKED_ROLESET)
		end
	end

	applied = hidden
end

-- Roleset changes are protected, and the tracker turns protected when an action bar is snapped to it.
local deferral = CreateFrame("Frame")
deferral:SetScript("OnEvent", function(self, event)
	self:UnregisterEvent(event)
	Apply()
end)

---@param value boolean
function Tracker.SetHidden(value)
	hidden = value

	if InCombatLockdown() then
		deferral:RegisterEvent("PLAYER_REGEN_ENABLED")

		return
	end

	Apply()
end

---@return boolean
function Tracker.IsHidden()
	return hidden
end
