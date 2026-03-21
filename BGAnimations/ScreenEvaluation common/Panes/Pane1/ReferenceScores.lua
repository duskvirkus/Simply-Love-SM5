-- ReferenceScores.lua
-- Shows FA+ and EX reference percentage scores on the evaluation screen,
-- but ONLY when a non-default scoring profile is active.
-- When the default profile is in use, this file returns nothing so Pane1 looks normal.

local player, controller = unpack(...)
local pn = ToEnumShortString(player)

-- Only show reference scores when a non-default scoring profile is active.
if SL.Global.GameMode ~= "ITG" then return end
if (SL.Global.ActiveScoringProfile == nil or SL.Global.ActiveScoringProfile == "default") then return end

local faplus_pct = CalculateProfileScore(player, SL.ReferenceWeights.FAPlus)
local ex_pct     = CalculateProfileScore(player, SL.ReferenceWeights.ITG)

local is_p1 = (controller == PLAYER_1)

-- x positions mirror the main percentage quad layout
local base_x = is_p1 and -149 or 149

return Def.ActorFrame{
	Name="ReferenceScoresContainer"..pn,
	OnCommand=function(self)
		-- Position below the main percentage quad (which is at cy-26, height ~60)
		self:xy(base_x, _screen.cy + 42)
	end,

	-- Background quad for reference scores
	Def.Quad{
		InitCommand=function(self)
			self:diffuse(color("#0A1014")):diffusealpha(0.85)
			self:zoomto(158.5, 46)
			self:horizalign(is_p1 and left or right)
			self:x(1 * (is_p1 and -1 or 1))
		end
	},

	-- "PROFILE / FA+ / EX" header label
	LoadFont("Common Normal")..{
		InitCommand=function(self)
			self:zoom(0.38):horizalign(is_p1 and left or right)
			self:diffuse(color("#FF8800"))
			self:x(is_p1 and 3 or 155)
			self:y(-14)
			self:settext("SCORING PROFILE")
		end
	},

	-- FA+ reference score label
	LoadFont("Common Normal")..{
		InitCommand=function(self)
			self:zoom(0.4):horizalign(left)
			self:diffuse(color("#888888"))
			self:x(is_p1 and 3 or -155 + 310)
			self:y(2)
			self:settext("FA+")
		end
	},
	-- FA+ value
	LoadFont("Wendy/_wendy white")..{
		InitCommand=function(self)
			self:zoom(0.38):horizalign(right)
			self:diffuse(Color.White)
			self:x(is_p1 and 152 or 6)
			self:y(2)
			self:settext(("%.2f%%"):format(faplus_pct))
		end
	},

	-- EX reference score label
	LoadFont("Common Normal")..{
		InitCommand=function(self)
			self:zoom(0.4):horizalign(left)
			self:diffuse(color("#888888"))
			self:x(is_p1 and 3 or -155 + 310)
			self:y(16)
			self:settext("EX")
		end
	},
	-- EX value
	LoadFont("Wendy/_wendy white")..{
		InitCommand=function(self)
			self:zoom(0.38):horizalign(right)
			self:diffuse(SL.JudgmentColors[SL.Global.GameMode][1])
			self:x(is_p1 and 152 or 6)
			self:y(16)
			self:settext(("%.2f%%"):format(ex_pct))
		end
	},
}
