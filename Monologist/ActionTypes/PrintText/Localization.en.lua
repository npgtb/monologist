local _, addon = ...
if addon.GetLocale() ~= "enUS" then return end

local localization_ = addon.GetModule("core.localization_registry")

localization_.AddLocalization("LOCAL_PRINTTEXT_ACTION", "Print Text")
localization_.AddLocalization("LOCAL_SELECT_CHANNEL", "Select Channel")
localization_.AddLocalization("LOCAL_ENTER_CHANNEL", "Enter Channel ID")
localization_.AddLocalization("LOCAL_ENTER_WHISPER", "Enter Whisper Target")
localization_.AddLocalization("LOCAL_ENTER_MESSAGE", "Enter Message")
localization_.AddLocalization("LOCAL_SAY", "Say")
localization_.AddLocalization("LOCAL_CHANNEL", "Custom Channel")
localization_.AddLocalization("LOCAL_YELL", "Yell")
localization_.AddLocalization("LOCAL_WHISPER", "Whisper")
localization_.AddLocalization("LOCAL_GUILD", "Guild Chat")
localization_.AddLocalization("LOCAL_PARTY", "Party Chat")
localization_.AddLocalization("LOCAL_RAID", "Raid Chat")
localization_.AddLocalization("LOCAL_RAID_WARNING", "Raid Warning")
localization_.AddLocalization("LOCAL_BATTLEGROUND", "Battleground Chat")
localization_.AddLocalization("LOCAL_BATTLEGROUND_LEADER", "Battleground Leader")
localization_.AddLocalization("LOCAL_OFFICER", "Officer Chat")