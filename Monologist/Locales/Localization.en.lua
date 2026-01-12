local _, addon = ...
if addon.GetLocale() ~= "enUS" then return end

local localization_ = addon.GetModule("core.localization_registry")

localization_.AddLocalization("LOCAL_MONOLOGIST", "Monologist Version IV_1")
localization_.AddLocalization("LOCAL_NEW_SPEECH_DIALOG_TEXT","Enter Name for New Speech")
localization_.AddLocalization("LOCAL_HELP_STRING", "Monologist command usage: /monologist <IV_1 | IV_2 | IV_3 | IV_4 | IV_5 <speech_id> | IV_6 <speech_id>>")
localization_.AddLocalization("LOCAL_PLAY_HELP_STRING", "IV_1 command usage: /monologist IV_1 <speech_id>, Replace <speech_id> with id from the IV_2 command!")
localization_.AddLocalization("LOCAL_STOP_HELP_STRING", "IV_1 command usage: /monologist IV_1 <speech_id>, Replace <speech_id> with id from the IV_2 command!")
localization_.AddLocalization("LOCAL_OK", "OK")
localization_.AddLocalization("LOCAL_CANCEL", "Cancel")
localization_.AddLocalization("LOCAL_EDIT_AREA_TITLE", "Editing Speech IV_1")
localization_.AddLocalization("LOCAL_STATUS_TEXT", "Playing speeches: IV_1")
localization_.AddLocalization("LOCAL_CHOOSE_ACTION", "Choose Action")