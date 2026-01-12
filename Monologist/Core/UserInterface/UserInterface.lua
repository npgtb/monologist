local _, addon = ...
local module_ = addon.GetModule("core.user_interface")

local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")
local ui_ = addon.GetModule("core.user_interface")

--Global frames available from the xml
local xml_frames_ = {
    monologist = MonologistFrame
}

local addon_title_label_settings_= {
    id = "_Addon_Title",
    text = "LOCAL_MONOLOGIST"
}

local edit_mode_target = -1

--Returns the current edit mode target speech id
function module_.GetEditModeTarget()
    return edit_mode_target
end

--Sets the current edit mode target speech id
function module_.SetEditModeTarget(new_target)
    edit_mode_target = new_target
end

--Displays to the user the editing frame
function module_.ShowEditFrame()
    --Show the editing frame and its visible children
    xml_frames_.monologist:Show()
    ui_.speech_listing.RefreshSpeechScrollList(false)
    ui_.speech_listing.ShowComponents()
end

--User has clicked one of the speech buttons in the left side scroll.
--Initialize the editing area using the corresponding speeches information
function module_.ChangeEditTarget(new_target)
    module_.SetEditModeTarget(new_target)
    ui_.action_listing.ChangeTargetSpeech(new_target)
end

--Sets the addon title label text
local function SetAddonTitleLabel()
    local title_label = util_.frame.GetChildRegion(
        xml_frames_.monologist,
        "FontString",
        (xml_frames_.monologist:GetName() .. addon_title_label_settings_.id)
    )
    title_label:SetText(core_.localization_registry.Localize(addon_title_label_settings_.text, addon.GetVersion()))
end

--Initializes all the ui sub components
local function InitializeUI()
    ui_.manage_actions.InitializeComponents()
    ui_.manage_speeches.InitializeComponents()
    ui_.speech_listing.InitializeComponents()
    SetAddonTitleLabel()
end

--Create a frame to listen for add loaded event and logout event
local control_frame = CreateFrame("Frame")
control_frame:RegisterEvent("ADDON_LOADED")
control_frame:SetScript(
    "OnEvent",
    function(self, event, loaded_addon)
        if event == "ADDON_LOADED" and loaded_addon == addon.GetName() then
            --Finish loading the saved variable and finish creating UI
            core_.speech_registry.WrapSpeechRegistry()
            InitializeUI()
        end
    end
)
control_frame:SetScript(
    "OnUpdate",
    function(self, delta)
        core_.speech_execution.ExecutionUpdate(delta)
    end
)