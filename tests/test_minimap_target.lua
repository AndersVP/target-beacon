-- Run from repository root with: lua tests/test_minimap_target.lua
local addon = {}
assert(loadfile("CWMinimapTarget/Core.lua"))("CWMinimapTarget", addon)

local function MakeApi(filters)
    local calls = {}
    local api = {
        GetNumTrackingTypes = function() return #filters end,
        GetTrackingFilter = function(index) return {filterID = filters[index].id} end,
        GetTrackingInfo = function(index) return {active = filters[index].active} end,
        SetTracking = function(index, enabled)
            calls[#calls + 1] = {index, enabled}
            filters[index].active = enabled
        end,
    }
    return api, calls
end

local trackingEnum = { Target = 16384, Focus = 32768 }
local filters = {{id = 128, active = true}, {id = 32768, active = true}, {id = 16384, active = false}}
local api, calls = MakeApi(filters)
local index, active = addon.FindTargetTracking(api, trackingEnum)
assert(index == 3 and active == false, "find by filter rather than hardcoded index")
assert(addon.ApplyTargetTracking(api, trackingEnum, true))
assert(#calls == 1 and calls[1][1] == 3 and calls[1][2] == true)
assert(filters[1].active and filters[2].active, "other filters untouched")
assert(addon.ApplyTargetTracking(api, trackingEnum, true) and #calls == 1, "idempotent")
assert(addon.ApplyTargetTracking(api, trackingEnum, false) and #calls == 2)
assert(not addon.ApplyTargetTracking(nil, trackingEnum, true), "missing API")

local emptyApi, emptyCalls = MakeApi({{id = 128, active = true}})
assert(not addon.ApplyTargetTracking(emptyApi, trackingEnum, true))
assert(#emptyCalls == 0, "missing target cannot change unrelated filters")

local unchangedApi = MakeApi({{id = 16384, active = false}})
unchangedApi.SetTracking = function() end
assert(not addon.ApplyTargetTracking(unchangedApi, trackingEnum, true), "readback required")

-- Event adapter with synthetic WoW globals. No live client claims.
local events, timerQueue = {}, {}
local frame = {}
function frame:RegisterEvent(event) events[event] = true end
function frame:UnregisterEvent(event) events[event] = nil end
function frame:SetScript(name, callback) self.callback = callback end
local function Fire(event, argument)
    assert(events[event], "event must be registered: " .. event)
    frame.callback(frame, event, argument)
end
local function RunTimers()
    local queued = timerQueue
    timerQueue = {}
    for _, callback in ipairs(queued) do callback() end
end

local combat = false
CreateFrame = function() return frame end
InCombatLockdown = function() return combat end
C_Timer = {After = function(seconds, callback) timerQueue[#timerQueue + 1] = callback end}
Enum = {MinimapTrackingFilter = trackingEnum}
C_Minimap = api
SlashCmdList = {}
CWMinimapTargetSettings = nil
-- Native vertical Settings API fixture; proxy reads/writes the same persisted preference.
local categoryAdded, checkboxCreated, refreshCount, openedID = false, false, 0, nil
local getPreference, setPreference
local fakeCategory = { GetID = function() return 271 end }
Settings = {
    VarType = {Boolean = "boolean"},
    RegisterVerticalLayoutCategory = function(name)
        assert(name == "Target Beacon")
        return fakeCategory
    end,
    RegisterProxySetting = function(category, variable, variableType, name, defaultValue, getter, setter)
        assert(category == fakeCategory and variable == "CWMinimapTarget_ShowTarget")
        assert(variableType == "boolean" and defaultValue == true)
        getPreference, setPreference = getter, setter
        return {name = name}
    end,
    CreateCheckbox = function(category, setting, tooltip)
        assert(category == fakeCategory and setting.name == "Show current target on minimap")
        assert(type(tooltip) == "string")
        checkboxCreated = true
    end,
    RegisterAddOnCategory = function(category)
        assert(category == fakeCategory)
        assert(not categoryAdded, "settings category registered once")
        categoryAdded = true
    end,
    NotifyUpdate = function(variable)
        assert(variable == "CWMinimapTarget_ShowTarget")
        refreshCount = refreshCount + 1
    end,
    OpenToCategory = function(id) openedID = id end,
}
assert(loadfile("CWMinimapTarget/Options.lua"))("CWMinimapTarget", addon)
assert(not addon.RegisterOptions({}, function() end, function() end), "missing settings API")
local messages = {}
local originalPrint = print
print = function(message) messages[#messages + 1] = message end
assert(loadfile("CWMinimapTarget/Main.lua"))("CWMinimapTarget", addon)
Fire("ADDON_LOADED", "CWMinimapTarget")
assert(CWMinimapTargetSettings.enabled == true)
assert(SLASH_CWMINIMAPTARGET3 == "/targetbeacon", "new display-name alias")
assert(categoryAdded and checkboxCreated and getPreference(), "native settings page and checked default")
Fire("PLAYER_ENTERING_WORLD")
assert(filters[3].active == true)
local command = SlashCmdList.CWMINIMAPTARGET
command("off")
assert(CWMinimapTargetSettings.enabled == false and filters[3].active == false)
assert(not getPreference() and refreshCount == 1, "slash change updates checkbox")
setPreference(true)
assert(getPreference() and filters[3].active and CWMinimapTargetSettings.enabled, "checkbox enables target")
setPreference(false)
assert(not getPreference() and not filters[3].active, "checkbox disables target")
command("options")
assert(openedID == 271, "opens correct native category")
combat = true
openedID = nil
command("options")
assert(openedID == nil, "does not open settings in combat")
combat = false
filters[3].active = true -- Simulate client reset/changed state on zoning.
Fire("PLAYER_ENTERING_WORLD")
assert(filters[3].active == false, "saved off preference reapplied")
combat = true
command("on")
assert(CWMinimapTargetSettings.enabled and not filters[3].active, "combat deferral")
combat = false
Fire("PLAYER_REGEN_ENABLED")
assert(filters[3].active, "combat deferred write")
command("toggle")
assert(not filters[3].active and not CWMinimapTargetSettings.enabled)

C_Minimap = emptyApi
command("on")
assert(#timerQueue == 1, "one bounded retry")
C_Minimap = api
RunTimers()
assert(filters[3].active and #timerQueue == 0)
command("status")
assert(messages[#messages]:find("client tracking: on", 1, true))
assert(messages[#messages]:find("Target Beacon:", 1, true), "updated chat prefix")
C_Minimap = emptyApi
Fire("PLAYER_ENTERING_WORLD")
RunTimers()
assert(#timerQueue == 0, "missing filter does not poll indefinitely")
assert(messages[#messages]:find("not available", 1, true))

print = originalPrint
print("PASS: core, event adapter and native settings fixtures")
