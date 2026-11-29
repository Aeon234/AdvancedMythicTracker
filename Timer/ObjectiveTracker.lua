local AMT = select(2, ...)

---@class AMTObjectiveTracker
local Tracker = {}
AMT.ObjectiveTracker = Tracker

local hidden = false
local restoreAlpha = 1
local reapplyQueued = false
local hooked = false

---@type table<Frame, boolean>
local savedMouse = {}

---@return { Toggle: fun(self: table, show: boolean?) }?
local function GetKalielsTracker()
	local api = _G.KalielsTracker

	return api and api.Toggle and api or nil
end

---@param frame Frame
---@param visitor fun(frame: Frame)
local function EachFrame(frame, visitor)
	visitor(frame)

	local children = { frame:GetChildren() }

	for index = 1, #children do
		EachFrame(children[index], visitor)
	end
end

---Quest-item buttons are protected. Leaving them alone keeps secure UI untainted.
---@param frame Frame
local function DisableFrameMouse(frame)
	if frame:IsProtected() then
		return
	end

	if savedMouse[frame] == nil then
		savedMouse[frame] = frame:IsMouseEnabled()
	end

	frame:EnableMouse(false)
end

---@param frame Frame
local function RestoreFrameMouse(frame)
	local previous = savedMouse[frame]

	if previous == nil or frame:IsProtected() then
		return
	end

	frame:EnableMouse(previous)
	savedMouse[frame] = nil
end

---@param tracker Frame
local function ApplyHiddenAlpha(tracker)
	if tracker:GetAlpha() ~= 0 then
		tracker:SetAlpha(0)
	end
end

---Blizzard fades the tracker from its own layout. Apply alpha on the next frame so
---this addon never writes tracker state inside that pass. Hide() and Update() taint
---the layout, and the tainted layout calls ShouldShowMawBuffs, which throws
---GetAuraDataByIndex while auras are secret.
local function QueueAlphaReapply()
	if reapplyQueued then
		return
	end

	reapplyQueued = true

	C_Timer.After(0, function()
		reapplyQueued = false

		if hidden and ObjectiveTrackerFrame then
			ApplyHiddenAlpha(ObjectiveTrackerFrame)
		end
	end)
end

local function EnsureHook()
	if hooked or not ObjectiveTrackerFrame then
		return
	end

	hooked = true

	hooksecurefunc(ObjectiveTrackerFrame, "SetAlpha", function(_, alpha)
		if hidden and alpha > 0 then
			QueueAlphaReapply()
		end
	end)
end

---@param value boolean
function Tracker.SetHidden(value)
	if hidden == value then
		return
	end

	local kaliels = GetKalielsTracker()

	if kaliels then
		hidden = value
		kaliels:Toggle(not value)

		return
	end

	local tracker = ObjectiveTrackerFrame

	if not tracker then
		return
	end

	EnsureHook()

	if value then
		local alpha = tracker:GetAlpha()

		if alpha > 0 then
			restoreAlpha = alpha
		end
	end

	hidden = value

	if hidden then
		ApplyHiddenAlpha(tracker)
		EachFrame(tracker, DisableFrameMouse)

		-- Key start builds scenario blocks on the following frame.
		C_Timer.After(0, function()
			if hidden and ObjectiveTrackerFrame then
				ApplyHiddenAlpha(ObjectiveTrackerFrame)
				EachFrame(ObjectiveTrackerFrame, DisableFrameMouse)
			end
		end)

		return
	end

	tracker:SetAlpha(restoreAlpha)
	EachFrame(tracker, RestoreFrameMouse)
	wipe(savedMouse)
end

---@return boolean
function Tracker.IsHidden()
	return hidden
end
