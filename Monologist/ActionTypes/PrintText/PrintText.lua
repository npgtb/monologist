local _, addon = ...
local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")

--Action constants
local action_id_ = "ACTION_PRINT_TEXT"
local action_name_ = core_.localization_registry.Localize("LOCAL_PRINTTEXT_ACTION")

local title_settings_ = {
    label_id = "_PTAEFT_Title",
    label_text = "LOCAL_PRINTTEXT_ACTION"
}

local channel_dropdown_settings_ = {
    frame_id = "_PTAEFT_ChannelSelector",
    label_id = "_PTAEFT_Select_Channel",
    label_text = "LOCAL_SELECT_CHANNEL",
    channels = util_.table.MetaWrap(
        {
            SAY = core_.localization_registry.Localize("LOCAL_SAY"),
            CHANNEL = core_.localization_registry.Localize("LOCAL_CHANNEL"),
            YELL = core_.localization_registry.Localize("LOCAL_YELL"),
            WHISPER = core_.localization_registry.Localize("LOCAL_WHISPER"),
            GUILD = core_.localization_registry.Localize("LOCAL_GUILD"),
            PARTY = core_.localization_registry.Localize("LOCAL_PARTY"),
            RAID = core_.localization_registry.Localize("LOCAL_RAID"),
            RAID_WARNING = core_.localization_registry.Localize("LOCAL_RAID_WARNING"),
            BATTLEGROUND = core_.localization_registry.Localize("LOCAL_BATTLEGROUND"),
            BATTLEGROUND_LEADER = core_.localization_registry.Localize("LOCAL_BATTLEGROUND_LEADER"),
            OFFICER = core_.localization_registry.Localize("LOCAL_OFFICER"),
        }
    ),
    default_channel = "SAY",
    show_custom_target_input = {CHANNEL = true, WHISPER = true} --nil equals false
}

local text_edit_box_settings_ = {
    frame_id = "_PTAEFT_Edit_Box",
    label_id = "_PTAEFT_Enter_Message_Label",
    label_text = "LOCAL_ENTER_MESSAGE",
    height = 100,
    max_letters = 255,
    text_insets = {12, 12, 12, 12},
    background = {0.9, 0.9, 0.9, 0.5}
}

local target_id_input_settings_ = {
    frame_id = "_PTAEFT_Target_Input",
    label_id = "_PTAEFT_Enter_Target_Label",
    label_text = "LOCAL_ENTER_",
    max_letters = 50,
    text_insets = {10, 10, 10, 10},
    background = {0.9, 0.9, 0.9, 0.5}
}

--Hides or shows the channel input depending on flag
local function ChangeTargetInputVisibility(parent_frame, show)
    --Get Channel Input and its label
    local target_input = util_.frame.GetChildFrame(
        parent_frame,
        (parent_frame:GetName() .. target_id_input_settings_.frame_id)
    )
    local target_label = util_.frame.GetChildRegion(
        parent_frame, "FontString",
        (parent_frame:GetName() .. target_id_input_settings_.label_id)
    )
    if show then
        target_input:Show()
        target_label:SetText(
            core_.localization_registry.Localize(
                target_id_input_settings_.label_text .. parent_frame.action_table.channel_type
            )
        )
        target_label:Show()
    else
        target_input:Hide()
        target_label:Hide()
    end
end

--Called when the channel selection dropdowns value changes
local function ChannelDropdownValueChanged(value, parent_frame)
    parent_frame.action_table.channel_type = value
    --We might need to ask for custom target
    ChangeTargetInputVisibility(
        parent_frame, 
        channel_dropdown_settings_.show_custom_target_input[value]
    )
end

--Appends all available options to the action selector dropdown
local function InitializeChannelDropDownOptions(self, level)
    --Loop trough channels and append them to dd
    for channel_id, channel_name in channel_dropdown_settings_.channels:Iter() do
        local dd_item = UIDropDownMenu_CreateInfo()
        --Capture these variables
        local current_channel_id, current_channel_name = channel_id, channel_name
        dd_item.value = current_channel_id
        dd_item.text = current_channel_name
        dd_item.func = function(button, arg1, arg2, checked)
            UIDropDownMenu_SetSelectedValue(self, current_channel_id)
            UIDropDownMenu_SetText(self, current_channel_name)
            ChannelDropdownValueChanged(current_channel_id, self:GetParent())
        end
        UIDropDownMenu_AddButton(dd_item)
    end
end

--Initializes the channel dropdown
local function InitializeChannelDropDown(action_table, parent_frame)
    --Get Dropdown label and localize its text
    local dd_label = util_.frame.GetChildRegion(
        parent_frame, "FontString", 
        (parent_frame:GetName() .. channel_dropdown_settings_.label_id)
    )
    dd_label:SetText(core_.localization_registry.Localize(channel_dropdown_settings_.label_text))
    --Get Dropdown and initialize it
    local current_channel_dd = util_.frame.GetChildFrame(
        parent_frame, 
        (parent_frame:GetName() .. channel_dropdown_settings_.frame_id)
    )
    UIDropDownMenu_Initialize(current_channel_dd, InitializeChannelDropDownOptions)
    UIDropDownMenu_SetSelectedValue(current_channel_dd, action_table.channel_type)
    UIDropDownMenu_SetText(current_channel_dd, channel_dropdown_settings_.channels[action_table.channel_type])
end

--Initializes the text editing box
local function InitializeEditBox(action_table, parent_frame)
    --Get edit box label and localize its text
    local edit_box_label = util_.frame.GetChildRegion(
        parent_frame, "FontString", 
        (parent_frame:GetName() .. text_edit_box_settings_.label_id)
    )
    edit_box_label:SetText(
        core_.localization_registry.Localize(
            text_edit_box_settings_.label_text
        )
    )
    --Get Edit Box and set its settings
    local edit_box = util_.frame.GetChildFrame(
        parent_frame, 
        (parent_frame:GetName() .. text_edit_box_settings_.frame_id)
    )
    edit_box:SetTextInsets(unpack(text_edit_box_settings_.text_insets))
    edit_box:SetBackdropColor(unpack(text_edit_box_settings_.background))
    edit_box:SetMaxLetters(text_edit_box_settings_.max_letters)
    edit_box:SetText(action_table.text_contents)
    edit_box:SetScript(
        "OnEscapePressed",
        function(self)
            self:ClearFocus()
        end
    )
    --Force height to prevent scaling with text and store text changes
    edit_box:SetScript("OnTextChanged", 
        function(self, userInput)
            if userInput then
                action_table.text_contents = self:GetText()
            end
            self:SetHeight(text_edit_box_settings_.height)
        end
    )
end

--Initializes the text editing box
local function InitializeTargetInput(action_table, parent_frame)
    --Get target input and set its settings
    local target_input = util_.frame.GetChildFrame(
        parent_frame, 
        (parent_frame:GetName() .. target_id_input_settings_.frame_id)
    )
    target_input:SetTextInsets(unpack(target_id_input_settings_.text_insets))
    target_input:SetBackdropColor(unpack(target_id_input_settings_.background))
    target_input:SetMaxLetters(target_id_input_settings_.max_letters)
    target_input:SetText(action_table.target_id)
    target_input:SetScript(
        "OnEscapePressed",
        function(self)
            self:ClearFocus()
        end
    )
    target_input:SetScript(
        "OnEnterPressed",
        function(self)
            self:ClearFocus()
        end
    )
    target_input:SetScript("OnTextChanged", 
        function(self, userInput)
            if userInput then
                action_table.target_id = self:GetText()
            end
        end
    )
    --Is it visible yet?
    ChangeTargetInputVisibility(
        parent_frame, 
        channel_dropdown_settings_.show_custom_target_input[action_table.channel_type] 
    )
end

--Returns the name of the action
local function GetName()
    return action_name_
end

--Creates the editing frame for this Action instance
local function CreateEditFrame(action_table, parent_frame, action_number)
    local editing_frame = util_.frame.Create("Frame", parent_frame, "PrintTextActionEditFrameTemplate")
    editing_frame.action_table = action_table
    local title_label = util_.frame.GetChildRegion(
        editing_frame,
        "FontString",
        (editing_frame:GetName() .. title_settings_.label_id)
    )
    title_label:SetText(action_number .. ") " .. core_.localization_registry.Localize(title_settings_.label_text))
    editing_frame.action_id = action_table.element_id
    --Initialize sub components
    InitializeChannelDropDown(action_table, editing_frame)
    InitializeEditBox(action_table, editing_frame)
    InitializeTargetInput(action_table, editing_frame)
    return editing_frame
end

--Creates a fresh action table containing the actions data
local function SetupTable(table)
    table.action_running = false
    table.text_contents = ""
    table.channel_type = channel_dropdown_settings_.default_channel
    table.target_id = ""
end

--Signals the start of the actions execution
local function StartExec(action_table, speech_id)
    action_table.action_running = true
end

--Updates the actions execution
local function UpdateExec(action_table, speech_id)
    local message = {
        action_table.text_contents,
        action_table.channel_type
    }
    if channel_dropdown_settings_.show_custom_target_input[action_table.channel_type] then
        table.insert(message, GetDefaultLanguage())
        table.insert(message, action_table.target_id)
    end
    --Fire the message and stop the action execution
    SendChatMessage(unpack(message))
    action_table.action_running = false
end

--Flag for if the action has finished executing
local function HasExecFininished(action_table)
    return not action_table.action_running
end

core_.action_registry.Register(
    action_id_,
    GetName,
    CreateEditFrame,
    SetupTable,
    StartExec,
    UpdateExec,
    HasExecFininished
)