-- Resolve Blizzard's native Target tracking filter without assuming its list index.
local addonName, addon = ...

function addon.FindTargetTracking(minimapAPI, trackingEnum)
    if type(minimapAPI) ~= "table"
        or type(minimapAPI.GetNumTrackingTypes) ~= "function"
        or type(minimapAPI.GetTrackingFilter) ~= "function"
        or type(minimapAPI.GetTrackingInfo) ~= "function"
        or type(minimapAPI.SetTracking) ~= "function"
        or type(trackingEnum) ~= "table"
        or type(trackingEnum.Target) ~= "number" then
        return nil, nil, "Target tracking API is unavailable."
    end

    local trackingCount = minimapAPI.GetNumTrackingTypes()
    for trackingIndex = 1, trackingCount do
        local filter = minimapAPI.GetTrackingFilter(trackingIndex)
        if filter and filter.filterID == trackingEnum.Target then
            local trackingInfo = minimapAPI.GetTrackingInfo(trackingIndex)
            if trackingInfo then
                return trackingIndex, trackingInfo.active == true
            end
        end
    end

    return nil, nil, "Target tracking is not available in the current tracking list."
end

-- Change only the Target filter. Never toggle Focus or profession tracking.
function addon.ApplyTargetTracking(minimapAPI, trackingEnum, enabled)
    local trackingIndex, active, reason = addon.FindTargetTracking(minimapAPI, trackingEnum)
    if not trackingIndex then
        return false, reason
    end

    if active ~= enabled then
        minimapAPI.SetTracking(trackingIndex, enabled)
    end

    local _, observed = addon.FindTargetTracking(minimapAPI, trackingEnum)
    if observed ~= enabled then
        return false, "The client has not confirmed the requested tracking state."
    end

    return true
end

-- Prefer a valid new preference, then a valid legacy setting from a copied
-- SavedVariables file. A fresh install defaults to enabled.
function addon.ResolveSettings(currentSettings, legacySettings)
    if type(currentSettings) ~= "table" then
        currentSettings = {}
    end

    if type(currentSettings.enabled) ~= "boolean" then
        if type(legacySettings) == "table" and type(legacySettings.enabled) == "boolean" then
            currentSettings.enabled = legacySettings.enabled
        else
            currentSettings.enabled = true
        end
    end

    return currentSettings
end
