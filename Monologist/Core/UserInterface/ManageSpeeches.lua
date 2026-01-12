local _, addon = ...
local module_ = addon.GetModule("core.user_interface.manage_speeches")

local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")
local ui_ = addon.GetModule("core.user_interface")

local speech_name_input_dialog_settings_ = {
    id = "SPEECH_NAME_INPUT_DIALOG",
    title = "LOCAL_NEW_SPEECH_DIALOG_TEXT",
    ok_text = "LOCAL_OK",
    cancel_text = "LOCAL_CANCEL",
    has_edit_box = 1,
    max_letters = 100,
    show_while_dead = 1,
    timeout = 60
}

local xml_frames_ = {
    new_speech_button = MF_NewSpeechButton,
    remove_speech_button = MFEA_RemoveButton,
}

--Appends new speech to the data table.
--Refreshes the speech scroll list and Editing display
local function Add(speech_name)
    local speech_id = core_.speech_registry.Register(speech_name)
    ui_.speech_listing.RefreshSpeechScrollList(true)
    ui_.ChangeEditTarget(speech_id)
end

--Creates and shows a input dialog that
--Asks the user to give a name to the speech
local function ShowNameInputDialog(self)
    StaticPopupDialogs[speech_name_input_dialog_settings_.id] = {
        text = core_.localization_registry.Localize(speech_name_input_dialog_settings_.title),
        button1 = core_.localization_registry.Localize(speech_name_input_dialog_settings_.ok_text),
        button2 = core_.localization_registry.Localize(speech_name_input_dialog_settings_.cancel_text),
        OnAccept = function() Add(getglobal(this:GetParent():GetName().."EditBox"):GetText()) end,
        hasEditBox = speech_name_input_dialog_settings_.has_edit_box,
        maxLetters = speech_name_input_dialog_settings_.max_letters,
        whileDead = speech_name_input_dialog_settings_.show_while_dead,
        timeout = speech_name_input_dialog_settings_.timeout,
    }
    StaticPopup_Show(speech_name_input_dialog_settings_.id)
end

--User has clicked the remove speech button.
--Removes the speech from the scroll and the data table
local function Remove(target)
    ui_.action_listing.HideComponents()
    core_.speech_registry.Remove(ui_.GetEditModeTarget())
    ui_.speech_listing.RefreshSpeechScrollList(false)
end

--Initializes all the components
function module_.InitializeComponents()
    xml_frames_.new_speech_button:SetScript("OnClick", ShowNameInputDialog)
    xml_frames_.remove_speech_button:SetScript("OnClick", Remove)
end