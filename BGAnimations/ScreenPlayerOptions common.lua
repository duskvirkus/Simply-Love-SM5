local af = Def.ActorFrame{}

-- Orange warning color used to indicate a non-default scoring profile is active
local warning_color = color("#FF8800")

-- Apply warning color to the ScoringProfile row title when a non-default profile is active.
-- Scans all rows on the current screen to find the ScoringProfile row.
local function ApplyScoringProfileTitleWarning()
	if not SCORINGPROFILEMAN then return end
	local screen = SCREENMAN:GetTopScreen()
	if not screen or not screen.GetNumRows then return end
	for i = 0, screen:GetNumRows() - 1 do
		local optrow = screen:GetOptionRow(i)
		if optrow and optrow:GetName() == "ScoringProfile" then
			local title = optrow:GetChild(""):GetChild("Title")
			if title and SL.Global.ActiveScoringProfile ~= "default" then
				title:diffuse(warning_color)
			end
			break
		end
	end
end

-- Apply initial warning color shortly after the screen loads
af.OnCommand=function(self)
	self:sleep(0.15):queuecommand("InitScoringProfileColor")
end
af.InitScoringProfileColorCommand=function(self)
	ApplyScoringProfileTitleWarning()
end

-- Re-apply warning color when the player changes the scoring profile selection
af.ScoringProfileChangedMessageCommand=function(self)
	ApplyScoringProfileTitleWarning()
end

-- this is broadcast from [OptionRow] TitleGainFocusCommand in metrics.ini
-- we use it to color the active OptionRow's title appropriately by PlayerColor()
af.OptionRowChangedMessageCommand=function(self, params)
	local CurrentRowIndex = {"P1", "P2"}

	-- There is always the possibility that a diffuseshift is still active;
	-- cancel it now (and re-apply below, if applicable).
	params.Title:stopeffect()

	-- get the index of PLAYER_1's current row
	if GAMESTATE:IsPlayerEnabled(PLAYER_1) then
		CurrentRowIndex.P1 = SCREENMAN:GetTopScreen():GetCurrentRowIndex(PLAYER_1)
	end

	-- get the index of PLAYER_2's current row
	if GAMESTATE:IsPlayerEnabled(PLAYER_2) then
		CurrentRowIndex.P2 = SCREENMAN:GetTopScreen():GetCurrentRowIndex(PLAYER_2)
	end

	local optionRow = params.Title:GetParent():GetParent()

	-- color the active optionrow's title appropriately
	if optionRow:HasFocus(PLAYER_1) then
		params.Title:diffuse(PlayerColor(PLAYER_1))
	end

	if optionRow:HasFocus(PLAYER_2) then
		params.Title:diffuse(PlayerColor(PLAYER_2))
	end

	if CurrentRowIndex.P1 and CurrentRowIndex.P2 then
		if CurrentRowIndex.P1 == CurrentRowIndex.P2 then
			params.Title:diffuseshift()
			params.Title:effectcolor1(PlayerColor(PLAYER_1))
			params.Title:effectcolor2(PlayerColor(PLAYER_2))
		end
	end

	-- When ScoringProfile row loses focus, restore warning color if non-default profile is active
	if optionRow:GetName() == "ScoringProfile" then
		if not optionRow:HasFocus(PLAYER_1) and not optionRow:HasFocus(PLAYER_2) then
			if SL.Global.ActiveScoringProfile ~= "default" then
				params.Title:diffuse(warning_color)
			end
		end
	end
end

-- Description subtitle shown below the ScoringProfile row when it has focus
af[#af+1] = LoadFont("Common Normal")..{
	Name="ScoringProfileDescription",
	InitCommand=function(self)
		self:zoom(0.5)
		self:horizalign(left)
		self:xy(WideScale(146, 160), 0)
		self:diffuse(warning_color)
		self:diffusealpha(0)
		self:maxwidth(WideScale(700, 900))
	end,
	OptionRowChangedMessageCommand=function(self, params)
		if not SCORINGPROFILEMAN then return end
		local optionRow = params.Title:GetParent():GetParent()
		if optionRow:GetName() == "ScoringProfile" then
			if optionRow:HasFocus(PLAYER_1) or optionRow:HasFocus(PLAYER_2) then
				-- Row is focused: show description of currently active profile
				local desc = SCORINGPROFILEMAN:GetProfileDescription(SL.Global.ActiveScoringProfile or "default")
				if desc and desc ~= "" then
					-- Position below the focused row
					local screen = SCREENMAN:GetTopScreen()
					local row_idx = 0
					for i = 0, screen:GetNumRows() - 1 do
						if screen:GetOptionRow(i):GetName() == "ScoringProfile" then
							row_idx = i
							break
						end
					end
					self:y( (row_idx + 1) * 30 + 15 )
					self:settext(desc)
					self:stoptweening():linear(0.15):diffusealpha(0.85)
				end
			else
				self:stoptweening():linear(0.15):diffusealpha(0)
			end
		elseif optionRow:HasFocus(PLAYER_1) or optionRow:HasFocus(PLAYER_2) then
			-- Another row is focused; hide description
			self:stoptweening():linear(0.15):diffusealpha(0)
		end
	end,
	ScoringProfileChangedMessageCommand=function(self)
		-- Update displayed description if the row is still focused
		if not SCORINGPROFILEMAN then return end
		local screen = SCREENMAN:GetTopScreen()
		if not screen or not screen.GetNumRows then return end
		for i = 0, screen:GetNumRows() - 1 do
			local optrow = screen:GetOptionRow(i)
			if optrow and optrow:GetName() == "ScoringProfile" then
				if optrow:HasFocus(PLAYER_1) or optrow:HasFocus(PLAYER_2) then
					local desc = SCORINGPROFILEMAN:GetProfileDescription(SL.Global.ActiveScoringProfile or "default")
					if desc and desc ~= "" then
						self:settext(desc)
					end
				end
				break
			end
		end
	end,
}

return af