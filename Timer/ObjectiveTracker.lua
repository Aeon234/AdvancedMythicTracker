local AMT = select(2, ...)

---@class AMTObjectiveTracker
local Tracker = {}
AMT.ObjectiveTracker = Tracker

local hidden = false
local reapplyQueued = false
local hooked = false

---@type table<Frame, boolean>
local savedMouse = {}

---@type table<Region, number>
local savedAlpha = {}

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

---GetAlpha can return a secret value in 12.x. Adding 0 raises in that case.
---@param region Region
---@return number?
local function ReadAlpha(region)
	local ok, alpha = pcall(function()
		return region:GetAlpha() + 0
	end)

	if ok and type(alpha) == "number" then
		return alpha
	end
end

---@param alpha number
---@return boolean
local function AlphaVisible(alpha)
	local ok, visible = pcall(function()
		return alpha > 0
	end)

	-- A secret alpha still means Blizzard put the region back on screen.
	if not ok then
		return true
	end

	return visible == true
end

---@param region Region
local function RememberAlpha(region)
	if savedAlpha[region] ~= nil then
		return
	end

	savedAlpha[region] = ReadAlpha(region) or 1
end

---@param region Region
local function FadeRegion(region)
	RememberAlpha(region)
	region:SetAlpha(0)
end

---@param frame Frame
---@return boolean
local function IgnoresParentAlpha(frame)
	if not frame.IsIgnoringParentAlpha then
		return false
	end

	local ok, ignoring = pcall(frame.IsIgnoringParentAlpha, frame)

	return ok and ignoring == true
end

---@param frame Frame
local function FadeFrameAndRegions(frame)
	FadeRegion(frame)

	local regions = { frame:GetRegions() }

	for index = 1, #regions do
		FadeRegion(regions[index])
	end
end

---The quest panel is the tracker's NineSlice. Edit mode sets that alpha on its
---own, and the slice does not follow the tracker's alpha, so fading the tracker
---hides the quest text and leaves the panel on screen.
---@param tracker Frame
local function FadeBackground(tracker)
	local background = tracker.NineSlice

	if background then
		FadeFrameAndRegions(background)
	end

	EachFrame(tracker, function(frame)
		if frame ~= tracker and frame ~= background and IgnoresParentAlpha(frame) then
			FadeFrameAndRegions(frame)
		end
	end)
end

---@param tracker Frame
local function ApplyHiddenAlpha(tracker)
	FadeRegion(tracker)
	FadeBackground(tracker)
end

local function RestoreAlphas()
	local tracker = ObjectiveTrackerFrame

	for region, alpha in pairs(savedAlpha) do
		if region ~= tracker then
			region:SetAlpha(alpha)
		end
	end

	if tracker then
		tracker:SetAlpha(savedAlpha[tracker] or 1)
	end

	wipe(savedAlpha)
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

---@param region Region
local function WatchAlpha(region)
	hooksecurefunc(region, "SetAlpha", function(_, alpha)
		if hidden and AlphaVisible(alpha) then
			QueueAlphaReapply()
		end
	end)
end

local function EnsureHook()
	if hooked or not ObjectiveTrackerFrame then
		return
	end

	hooked = true

	WatchAlpha(ObjectiveTrackerFrame)

	if ObjectiveTrackerFrame.NineSlice then
		WatchAlpha(ObjectiveTrackerFrame.NineSlice)
	end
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

	RestoreAlphas()
	EachFrame(tracker, RestoreFrameMouse)
	wipe(savedMouse)
end

---@return boolean
function Tracker.IsHidden()
	return hidden
end
