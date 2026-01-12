--Retrieve global variables passed to the addon
local _, addon = ...
local module_ = addon.GetModule("core.localization_registry")

--Setup localization registry
local localization_registry_ = setmetatable({}, {__index=function(t,k) return k end})

--Returns a reference to the localization registry
local function GetRegistry()
    return localization_registry_
end

--Appends a localization to the localization registry
function module_.AddLocalization(text_key, localization_text)
    GetRegistry()[text_key] = localization_text
end

--Returns localized text with potential variables replaced into the string
function module_.Localize(localization_key, ...)
    local args = {...}
    local localized_text = GetRegistry()[localization_key]
    --Replace variables in string
    for index = 1, #args do
        if args[index] then
            localized_text = string.gsub(localized_text, "IV_" .. index, args[index])
        end
    end
    return localized_text
end