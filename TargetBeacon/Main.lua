-- Saved preference and event-driven integration with the live WoW client.
local addonName, addon = ...
local eventFrame = CreateFrame("Frame")
local settings
local pendingApply = false
local requestGeneration = 0
local warned = false

local function PrintMessage(message)
    print("|cffffd36bTarget Beacon:|r " .. message)
end

local function GetTrackingEnum()
    if Enum then
        return Enum.MinimapTrackingFilter
    end
    return nil
end

local function ApplyPreference(reportResult, retryAllowed)
    if not settings then
        return
    end

    -- Defer changes in combat instead of risking a protected action.
    if InCombatLockdown and InCombatLockdown() then
        pendingApply = true
        if reportResult then
            PrintMessage("Preference saved; will apply after combat.")
        end
        return
    end

    pendingApply = false
    local callSucceeded, applied, reason = pcall(
        addon.ApplyTargetTracking, C_Minimap, GetTrackingEnum(), settings.enabled
    )

    if callSucceeded and applied then
        warned = false
        if reportResult then
            PrintMessage(settings.enabled and "Target tracking enabled." or "Target tracking disabled.")
        end
        return
    end

    -- A single delayed retry accommodates tracking data loading after zoning.
    if retryAllowed and C_Timer and C_Timer.After then
        local generation = requestGeneration
        C_Timer.After(1, function()
            if generation == requestGeneration then
                ApplyPreference(reportResult, false)
            end
        end)
        return
    end

    if reportResult or not warned then
        warned = true
        local detail = callSucceeded and reason or "The client rejected the tracking API call."
        PrintMessage(detail .. " Try /console minimapTrackingShowAll 1, then /cwtarget on (or off).")
    end
end

local function RequestApply(reportResult)
    requestGeneration = requestGeneration + 1
    ApplyPreference(reportResult, true)
end

-- Both the checkbox and slash commands write the same per-character preference.
local function SetEnabled(enabled, refreshOptions)
    settings.enabled = enabled == true
    RequestApply(true)
    if refreshOptions then
        pcall(addon.RefreshOptions, Settings)
    end
end

local function ReportStatus()
    local success, index, active = pcall(addon.FindTargetTracking, C_Minimap, GetTrackingEnum())
    local observed = "unavailable"
    if success and index then
        observed = active and "on" or "off"
    end
    PrintMessage("Saved preference: " .. (settings.enabled and "on" or "off") .. "; client tracking: " .. observed .. ".")
end

local function HandleCommand(message)
    local command = string.lower(string.match(message or "", "^%s*(.-)%s*$"))
    if command == "on" or command == "off" or command == "toggle" then
        if command == "toggle" then
            SetEnabled(not settings.enabled, true)
        else
            SetEnabled(command == "on", true)
        end
    elseif command == "" or command == "status" then
        ReportStatus()
    elseif command == "options" then
        if InCombatLockdown and InCombatLockdown() then
            PrintMessage("Open settings after combat.")
            return
        end
        local success, opened = pcall(addon.OpenOptions, Settings)
        if not success or not opened then
            PrintMessage("Settings page unavailable. Use /cwtarget on or off.")
        end
    else
        PrintMessage("Commands: /targetbeacon on | off | toggle | status | options")
    end
end

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:SetScript("OnEvent", function(self, event, loadedAddonName)
    if event == "ADDON_LOADED" and loadedAddonName == addonName then
        -- WoW loads the saved file for this addon name before ADDON_LOADED.
        -- If the user copied the old file, import its legacy preference once.
        TargetBeaconSettings = addon.ResolveSettings(TargetBeaconSettings, CWMinimapTargetSettings)
        CWMinimapTargetSettings = nil
        settings = TargetBeaconSettings

        SLASH_TARGETBEACON1 = "/targetbeacon"
        SLASH_TARGETBEACON2 = "/mtarget"
        SLASH_TARGETBEACON3 = "/cwtarget"
        SlashCmdList.TARGETBEACON = HandleCommand

        -- A missing or incompatible Settings API must not disable tracking.
        local success, registered = pcall(addon.RegisterOptions, Settings,
            function()
                return settings.enabled
            end,
            function(enabled)
                SetEnabled(enabled, false)
            end
        )
        if not success or not registered then
            PrintMessage("Settings page unavailable. Use /cwtarget on or off.")
        end

        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_ENTERING_WORLD" then
        RequestApply(false)
    elseif event == "PLAYER_REGEN_ENABLED" and pendingApply then
        RequestApply(false)
    end
end)
