local _, addon = ...
local module_ = addon.GetModule("core.user_interface.speech_listing")

local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")
local ui_ = addon.GetModule("core.user_interface")

local speech_scroll_settings_ = {
    list_max = 38,
    line_size = 16
}

local xml_frames_ = {
    speech_buttons_scoll = MF_SpeechScroll,
    speech_buttons_parent = MF_SpeechScrollButtons,
}

--Updates main frames left side speech scroll
local function SpeechScrollUpdate()
    local speech_registry = core_.speech_registry.GetRegistry()
    local speech_data_size = speech_registry:Size()
    FauxScrollFrame_Update(
        xml_frames_.speech_buttons_scoll, speech_data_size, 
        speech_scroll_settings_.list_max, 
        speech_scroll_settings_.line_size
    )
    --Get the keys, they may be desynced from normal index
    local speech_table_keys = util_.table.DataKeys(speech_registry)
    for update_line, speech_button in ipairs({ xml_frames_.speech_buttons_parent:GetChildren() }) do
        new_table_index = update_line + FauxScrollFrame_GetOffset(xml_frames_.speech_buttons_scoll)
        --Do we have speeches left to display?
        if new_table_index <= speech_data_size then
            speech_button:SetText(
                speech_table_keys[new_table_index] .. ") " .. speech_registry[speech_table_keys[new_table_index]].name
            )
            speech_button.__speech_id = speech_table_keys[new_table_index]
            speech_button:Show()
        else
            --Hide left overs
            speech_button:Hide()
        end
    end
end

--Refreshes the speech selection scroll list.
function module_.RefreshSpeechScrollList(set_scroll_to_end)
    if set_scroll_to_end then
        local max_list_offset = core_.speech_registry.GetRegistry():Size() - speech_scroll_settings_.list_max
        if max_list_offset > 0 then
            FauxScrollFrame_SetOffset(xml_frames_.speech_buttons_scoll, max_list_offset)
        end
    end
    SpeechScrollUpdate()
end

--Initializes the left side speech scroll list
local function CreateSpeechScrollList(scroll_list_size)
    --Start relative to the scroll
    local relative_point, relative_location = xml_frames_.speech_buttons_scoll, "TOPLEFT"
    for key = 1, scroll_list_size do
        local speech_button = util_.frame.Create(
            "Button",
            xml_frames_.speech_buttons_parent, 
            "SpeechSelectorTemplate"
        )
        speech_button:SetScript("OnClick", function(target, _, _) ui_.ChangeEditTarget(target.__speech_id) end)
        speech_button:SetPoint("TOPLEFT", relative_point, relative_location)
        speech_button:SetText(key)
        speech_button.__speech_id = key
        speech_button:Hide()
        --Move to be relative off the previous button
        relative_point, relative_location  = speech_button, "BOTTOMLEFT"
    end
end

--Initializes all the components
function module_.InitializeComponents()
    CreateSpeechScrollList(speech_scroll_settings_.list_max)
    xml_frames_.speech_buttons_scoll:SetScript(
        "OnVerticalScroll",
        function(self, offset) 
            FauxScrollFrame_OnVerticalScroll(self, offset, 16, SpeechScrollUpdate)
        end
    )
end

--Display components
function module_.ShowComponents()
    xml_frames_.speech_buttons_parent:Show()
    xml_frames_.speech_buttons_scoll:Show()
end