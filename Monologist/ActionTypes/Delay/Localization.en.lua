local _, addon = ...
if addon.GetLocale() ~= "enUS" then return end

local localization_ = addon.GetModule("core.localization_registry")

localization_.AddLocalization("LOCAL_DELAY_ACTION", "Delay")
localization_.AddLocalization("LOCAL_ENTER_DELAY_LENGTH", "Enter delay in seconds")