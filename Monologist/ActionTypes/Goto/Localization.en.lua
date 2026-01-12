local _, addon = ...
if addon.GetLocale() ~= "enUS" then return end

local localization_ = addon.GetModule("core.localization_registry")

localization_.AddLocalization("LOCAL_GOTO_ACTION", "Goto")
localization_.AddLocalization("LOCAL_ENTER_GOTO_TARGET", "Enter Goto target action")