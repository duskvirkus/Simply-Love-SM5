-- ReferenceScores.lua
-- Shows the profile score, FA+ reference, and EX reference on the evaluation
-- screen when a non-default scoring profile is active.

local player, controller = unpack(...)
local pn = ToEnumShortString(player)

if SL.Global.GameMode ~= "ITG" then return end
if (SL.Global.ActiveScoringProfile == nil or SL.Global.ActiveScoringProfile == "default") then return end

local stats = STATSMAN:GetCurStageStats():GetPlayerStageStats(player)
local profile_pct = stats:GetPercentDancePoints() * 100
local faplus_pct  = CalculateProfileScore(player, SL.ReferenceWeights.FAPlus)
local ex_pct      = CalculateProfileScore(player, SL.ReferenceWeights.ITG)

local profile_name = (SCORINGPROFILEMAN and SCORINGPROFILEMAN:GetProfileDisplayName(SL.Global.ActiveScoringProfile)) or SL.Global.ActiveScoringProfile

local is_p1 = (controller == PLAYER_1)
local base_x = is_p1 and -149 or 149

-- layout constants
local label_x  = is_p1 and 3 or 152
local value_x  = is_p1 and 152 or 3
local label_ha = is_p1 and left or right
local value_ha = is_p1 and right or left
local bg_x     = 1 * (is_p1 and -1 or 1)

local row_h = 14  -- pixels between rows
local row1_y = -13
local row2_y = row1_y + row_h
local row3_y = row2_y + row_h

local label_zoom = 0.32
local value_zoom = 0.30

return Def.ActorFrame{
	Name="ReferenceScoresContainer"..pn,
	OnCommand=function(self)
		self:xy(base_x, _screen.cy + 125)
	end,

	Def.Quad{
		InitCommand=function(self)
			self:diffuse(color("#0A1014")):diffusealpha(0.85)
			self:zoomto(158.5, 50)
			self:horizalign(is_p1 and left or right)
			self:x(bg_x)
		end
	},

	-- Profile score row
	LoadFont("Common Normal")..{
		InitCommand=function(self)
			self:zoom(label_zoom):horizalign(label_ha)
			self:diffuse(color("#FF8800"))
			self:xy(label_x, row1_y)
			self:settext(profile_name:upper())
		end
	},
	LoadFont("Wendy/_wendy white")..{
		InitCommand=function(self)
			self:zoom(value_zoom):horizalign(value_ha)
			self:diffuse(color("#FF8800"))
			self:xy(value_x, row1_y)
			self:settext(("%.2f%%"):format(profile_pct))
		end
	},

	-- FA+ reference row
	LoadFont("Common Normal")..{
		InitCommand=function(self)
			self:zoom(label_zoom):horizalign(label_ha)
			self:diffuse(color("#888888"))
			self:xy(label_x, row2_y)
			self:settext("FA+")
		end
	},
	LoadFont("Wendy/_wendy white")..{
		InitCommand=function(self)
			self:zoom(value_zoom):horizalign(value_ha)
			self:diffuse(Color.White)
			self:xy(value_x, row2_y)
			self:settext(("%.2f%%"):format(faplus_pct))
		end
	},

	-- EX reference row
	LoadFont("Common Normal")..{
		InitCommand=function(self)
			self:zoom(label_zoom):horizalign(label_ha)
			self:diffuse(color("#888888"))
			self:xy(label_x, row3_y)
			self:settext("EX")
		end
	},
	LoadFont("Wendy/_wendy white")..{
		InitCommand=function(self)
			self:zoom(value_zoom):horizalign(value_ha)
			self:diffuse(SL.JudgmentColors[SL.Global.GameMode][1])
			self:xy(value_x, row3_y)
			self:settext(("%.2f%%"):format(ex_pct))
		end
	},
}
