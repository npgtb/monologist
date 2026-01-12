local addonName, addon = ...

--Returns addons current name
function addon.GetName()
    return addonName
end

--Returns addons version number
function addon.GetVersion()
    return GetAddOnMetadata(addon.GetName(), "Version")
end

--Returns game locale
function addon.GetLocale()
    return GetLocale()
end

--Resolves and creates module paths
function addon.GetModule(path)
    local current_module = addon
    --Split path on .
    for sub_module in path:gmatch("[^%.]+") do
        if not current_module[sub_module] then
            current_module[sub_module] = {}
        end
        current_module = current_module[sub_module]  
    end
    return current_module
end