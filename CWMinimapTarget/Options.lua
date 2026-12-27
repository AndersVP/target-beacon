-- Register a native Settings > AddOns page backed by the same preference as slash commands.
local addonName, addon = ...
local category
local settingVariable = "CWMinimapTarget_ShowTarget"

function addon.RegisterOptions(settingsAPI, getEnabled, setEnabled)
    if category then
        return true
    end

    if type(settingsAPI) ~= "table"
        or type(settingsAPI.RegisterVerticalLayoutCategory) ~= "function"
        or type(settingsAPI.RegisterProxySetting) ~= "function"
        or type(settingsAPI.CreateCheckbox) ~= "function"
        or type(settingsAPI.RegisterAddOnCategory) ~= "function"
        or not settingsAPI.VarType
        or not settingsAPI.VarType.Boolean then
        return false
    end

    local newCategory = settingsAPI.RegisterVerticalLayoutCategory("Minimap Target")
    local setting = settingsAPI.RegisterProxySetting(
        newCategory,
        settingVariable,
        settingsAPI.VarType.Boolean,
        "Show current target on minimap",
        true,
        getEnabled,
        setEnabled
    )

    settingsAPI.CreateCheckbox(
        newCategory,
        setting,
        "Show the selected target using the game's native minimap marker. This preference is saved per character."
    )
    settingsAPI.RegisterAddOnCategory(newCategory)
    category = newCategory
    return true
end

-- Sync the native checkbox when the preference is changed through a slash command.
function addon.RefreshOptions(settingsAPI)
    if category and settingsAPI and type(settingsAPI.NotifyUpdate) == "function" then
        settingsAPI.NotifyUpdate(settingVariable)
    end
end

-- Open the registered category through Blizzard's supported Settings API.
function addon.OpenOptions(settingsAPI)
    if not category or not settingsAPI or type(settingsAPI.OpenToCategory) ~= "function" then
        return false
    end

    settingsAPI.OpenToCategory(category:GetID())
    return true
end
