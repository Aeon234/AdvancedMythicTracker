local AMT = select(2, ...)

local Modules = AMT.Modules

local function StartChallenge()
	if AMT.Demo.IsActive() then
		AMT.Demo.Exit()
	end

	AMT.State.Reset()
	AMT.State.current.inChallenge = true

	-- The tick repaints the clock only when its second changes, so a new key asks for its first paint here.
	AMT.State.MarkAllDirty()

	-- The season is unknown until the server has answered this once in the session.
	C_MythicPlus.RequestMapInfo()

	AMT.Challenge.Load()
	AMT.Frames.SetShown(AMT.Challenge.HasActiveKey())

	for module in Modules.Iterate() do
		if module.OnChallengeStart then
			module:OnChallengeStart()
		end
	end

	-- Tracking is event-driven; the ticker only feeds the HUD.
	if AMT.Frames.IsTimerEnabled() then
		AMT.Render.StartTicker()
	end
end

local function EndChallenge()
	AMT.Render.StopTicker()
	local completed = AMT.State.current.challengeCompleted

	for module in Modules.Iterate() do
		if module.OnChallengeEnd then
			module:OnChallengeEnd(completed)
		end
	end

	AMT.Events.UnregisterChallenge()
	AMT.State.Reset()
	AMT.Frames.SetShown(false)
end

local function CheckForChallenge()
	local inInstance = AMT.Challenge.IsInChallengeInstance()

	if inInstance == AMT.State.current.inChallenge then
		return
	end

	if inInstance then
		StartChallenge()
	else
		EndChallenge()
	end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")

frame:SetScript("OnEvent", function(self, event, ...)
	if event == "ADDON_LOADED" then
		local addon = ...
		if addon ~= AMT.name then
			return
		end

		self:UnregisterEvent(event)

		AMT.DB.Initialize()
		AMT.Profiles.Initialize()
		AMT.Render.SetInterval(AMT.DB.settings.updateInterval)
		AMT.Frames.Initialize()

		for module in Modules.Iterate() do
			if module.OnInitialize then
				module:OnInitialize()
			end
		end
	elseif event == "PLAYER_LOGIN" then
		self:UnregisterEvent(event)

		for module in Modules.Iterate() do
			Modules.Enable(module)
		end

		AMT.Layout.Seed()
		AMT.Profiles.Refresh()

		self:RegisterEvent("PLAYER_ENTERING_WORLD")
		self:RegisterEvent("ZONE_CHANGED_NEW_AREA")
		self:RegisterEvent("PLAYER_DIFFICULTY_CHANGED")
		self:RegisterEvent("CHALLENGE_MODE_START")
		self:RegisterEvent("CHALLENGE_MODE_MAPS_UPDATE")
		self:RegisterEvent("CHALLENGE_MODE_COMPLETED")
	elseif event == "CHALLENGE_MODE_MAPS_UPDATE" then
		local state = AMT.State.current

		-- Best times are read and saved by season, so a key loaded before the answer is loaded again.
		if state.inChallenge and (state.timeLimit == 0 or not state.seasonID) then
			AMT.Challenge.Load()
			AMT.State.MarkAllDirty()
		end
	elseif event == "CHALLENGE_MODE_COMPLETED" then
		if not AMT.State.current.inChallenge then
			return
		end

		AMT.Challenge.Complete()

		for module in Modules.Iterate() do
			if module.OnChallengeComplete then
				module:OnChallengeComplete()
			end
		end
	else
		CheckForChallenge()

		-- Zoning in before the keystone goes in starts the challenge with no key to load, and the key's arrival
		-- does not restart it.
		if event == "CHALLENGE_MODE_START" and AMT.State.current.inChallenge then
			AMT.Challenge.Load()
			AMT.Frames.SetShown(true)
		end
	end
end)
