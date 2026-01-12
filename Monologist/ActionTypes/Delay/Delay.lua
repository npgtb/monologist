local _, addon = ...

local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")

local action_id_ = "ACTION_DELAY"
local action_name_ = core_.localization_registry.Localize("LOCAL_DELAY_ACTION")

--Component settings
local title_settings_ = {
    label_id = "_DAEFT_Title",
    label_text = "LOCAL_DELAY_ACTION"
}
local length_input_settings_ = {
    frame_id = "_DAEFT_Length_Input",
    label_id = "_DAEFT_Enter_Delay_Length_Label",
    label_text = "LOCAL_ENTER_DELAY_LENGTH",
    max_letters = 50,
    text_insets = {10, 10, 10, 10},
    background = {0.9, 0.9, 0.9, 0.5}
}

--Initializes the text editing box
local function InitializeLengthInput(action_table, parent_frame)
    local length_input = util_.frame.GetChildFrame(
        parent_frame, 
        (parent_frame:GetName() .. length_input_settings_.frame_id)
    )
    local length_label = util_.frame.GetChildRegion(
        parent_frame, "FontString",
        (parent_frame:GetName() .. length_input_settings_.label_id)
    )
    length_label:SetText(core_.localization_registry.Localize(length_input_settings_.label_text))
    length_input:SetTextInsets(unpack(length_input_settings_.text_insets))
    length_input:SetBackdropColor(unpack(length_input_settings_.background))
    length_input:SetMaxLetters(length_input_settings_.max_letters)
    length_input:SetText(action_table.length)
    --Clear focus when clicking elsewhere
    length_input:SetScript(
        "OnEscapePressed",
        function(self)
            self:ClearFocus()
        end
    )
    length_input:SetScript(
        "OnEnterPressed",
        function(self)
            self:ClearFocus()
        end
    )
    length_input:SetScript("OnTextChanged", 
        function(self, userInput)
            if userInput then
                --Get text and clean any non numbers
                local length_text = util_.string.OnlyNumbers(self:GetText())
                self:SetText(length_text)
                action_table.length = tonumber(length_text) or 0
            end
        end
    )
end

--Returns the name of the action
local function GetName()
    return action_name_
end

--Creates the editing frame for this Action instance
local function CreateEditFrame(action_table, parent_frame, action_number)
    local editing_frame = util_.frame.Create("Frame", parent_frame, "DelayActionEditFrameTemplate")
    editing_frame.action_table = action_table
    editing_frame.action_id = action_table.element_id
    local title_label = util_.frame.GetChildRegion(
        editing_frame,
        "FontString",
        (editing_frame:GetName() .. title_settings_.label_id)
    )
    title_label:SetText(action_number .. ") " .. core_.localization_registry.Localize(title_settings_.label_text))
    InitializeLengthInput(action_table, editing_frame)
    return editing_frame
end

--Creates a fresh action table containing the actions data
local function SetupTable(table)
    table.action_running = false
    table.exec_start_time = 0
    table.length = 0
end

--Signals the start of the actions execution
local function StartExec(action_table, speech_id)
    action_table.action_running = true
    action_table.exec_start_time = time()
end

--Updates the actions execution
local function UpdateExec(action_table, speech_id)
    local now = time()
    if (now - action_table.exec_start_time) >= action_table.length then
        action_table.action_running = false
    end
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
