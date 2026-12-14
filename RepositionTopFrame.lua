-- RepositionTopFrame: moves the top center widget frame (battleground scores,
-- reinforcements, flag captures etc.) further down the screen.
-- Works on Retail, Classic (all flavors) and WoW Forever.

local ADDON = "RepositionTopFrame"
local DEFAULT_Y = -50

local f = CreateFrame("Frame")
local hooked = false
local applying = false
local announced = false

local function GetOffset()
	if type(RepositionTopFrame) ~= "table" then
		RepositionTopFrame = {}
	end
	return tonumber(RepositionTopFrame.y) or DEFAULT_Y
end

local function GetTopFrame()
	return _G.UIWidgetTopCenterContainerFrame
end

local function Apply()
	local frame = GetTopFrame()
	if not frame or applying then return end
	-- Never touch a protected frame in combat; retry when combat ends.
	if InCombatLockdown() and frame.IsProtected and frame:IsProtected() then
		f:RegisterEvent("PLAYER_REGEN_ENABLED")
		return
	end
	applying = true
	frame:ClearAllPoints()
	frame:SetPoint("TOP", UIParent, "TOP", 0, GetOffset())
	applying = false
end

local function Hook()
	local frame = GetTopFrame()
	if hooked or not frame then return end
	hooked = true
	-- Blizzard's layout code (edit mode, UIParent position manager) can move the
	-- frame back after we've placed it, so re-apply whenever it gets moved.
	hooksecurefunc(frame, "SetPoint", function()
		if not applying then Apply() end
	end)
end

local function Setup()
	Hook()
	Apply()
	if GetTopFrame() and not announced then
		announced = true
		print("|cffffff00<RepositionTopFrame>|r |cff00ff00Top Center Frame is now repositioned!|r")
	end
end

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")

f:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		-- The widget frame lives in Blizzard_UIWidgets, which can load after us.
		if arg1 == ADDON or arg1 == "Blizzard_UIWidgets" then
			GetOffset()
			if GetTopFrame() then Setup() end
		end
	elseif event == "PLAYER_REGEN_ENABLED" then
		self:UnregisterEvent("PLAYER_REGEN_ENABLED")
		Apply()
	else
		Setup()
	end
end)

SLASH_REPOSITIONTOPFRAME1 = "/rtf"
SlashCmdList.REPOSITIONTOPFRAME = function(msg)
	msg = (msg or ""):match("^%s*(.-)%s*$")
	local y = tonumber(msg)
	if msg == "reset" then
		y = DEFAULT_Y
	end
	if y then
		GetOffset()
		RepositionTopFrame.y = y
		Apply()
		print("|cffffff00<RepositionTopFrame>|r Offset set to " .. y .. ".")
	else
		print("|cffffff00<RepositionTopFrame>|r Current offset: " .. GetOffset() .. ". Use /rtf <number> (e.g. /rtf -80) or /rtf reset.")
	end
end
