ExoyUI = ExoyUI or {}

local Lib = LibExoYsUtilities
-- currentPowerLevel = GetPlayerStat(STAT_SPELL_POWER)
-- GetAttributeSpentPoints(number attributeType)
-- /script ZO_CompassFrame:SetHidden(true)
-- /script ZO_CompassFrame:SetAlpha(0)

-- Checkups ( Todo, Question, Idea, Warning )

-- Addon Variables
ExoyUI.name = "ExoYsUserInterface"
ExoyUI.displayName = "|c00FF00ExoY|rs User Interface"
ExoyUI.author = "@|c00FF00ExoY|r94 (PC/EU)"
ExoyUI.version = "Infinity"

local EM = GetEventManager() 
local WM = GetWindowManager() 


--[[ ---------------- ]]
--[[ -- Modularity -- ]]
--[[ ---------------- ]]

-- entry order defines module loop order
local moduleList = {
	"display", 
	---
	"characterInfo",
	"chat",
	"group",
	"misc",
	"screen",
	"smartCast",
	"statusPanel",
	"unitFrames",
	"widgets",
	--"worldMap",
}

local function CallForEachModules( funcName, param)
	local r = {}
	for _,moduleName in ipairs(moduleList) do
		r[moduleName] = Lib.SecureCall( ExoyUI[moduleName][funcName], param )
	end
	return r
end


local function OnPlayerActivated()
	CallForEachModules('OnPlayerActivated')
end

local function OnInitialPlayerActivated() 
	EM:UnregisterForEvent("ExoYUI_InitialActivation", EVENT_PLAYER_ACTIVATED)
	CallForEachModules('OnInitialPlayerActivated')
	EM:RegisterForEvent("ExoYUI_Activation", EVENT_PLAYER_ACTIVATED, OnPlayerActivated) 
end

--[[ -------------------- ]]
--[[ -- Initialization -- ]]
--[[ -------------------- ]]

local function Initialize()

	local defaults = CallForEachModules('GetDefaults')

	ExoyUI.store = ZO_SavedVars:NewAccountWide("ExoYSaveVariables", 0, nil, defaults, "Settings")

	CallForEachModules('Initialize')

	Lib.RegisterForEvent("CombatStart", "ExoYUI", function() CallForEachModules('OnCombatStart') end )
	Lib.RegisterForEvent("CombatEnd", "ExoYUI", function() CallForEachModules('OnCombatEnd') end )
	
	EM:RegisterForEvent("ExoYUI_InitialActivation", EVENT_PLAYER_ACTIVATED, OnInitialPlayerActivated)
end

local function OnAddOnLoaded(event, addonName)
  if addonName == ExoyUI.name then
		Initialize()
		EM:UnregisterForEvent(ExoyUI.name, EVENT_ADD_ON_LOADED)
  end
end
EM:RegisterForEvent(ExoyUI.name, EVENT_ADD_ON_LOADED, OnAddOnLoaded)



--IDEA for purge Tracking (gameuiart/siege)
