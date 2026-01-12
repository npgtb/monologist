local _, addon = ...

local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")

local action_id_ = "ACTION_GOTO"
local action_name_ = core_.localization_registry.Localize("LOCAL_GOTO_ACTION")

--Component settings
local title_settings_ = {
    label_id = "_GAEFT_Title",
    label_text = "LOCAL_GOTO_ACTION"
}
local target_input_settings_ = {
    frame_id = "_GAEFT_Target_Input",
    label_id = "_GAEFT_Enter_Goto_Target_Label",
    label_text = "LOCAL_ENTER_GOTO_TARGET",
    max_letters = 50,
    text_insets = {10, 10, 10, 10},
    background = {0.9, 0.9, 0.9, 0.5}
}

--Initializes the text editing box
local function InitializeTargetInput(action_table, parent_frame)
    local target_input = util_.frame.GetChildFrame(
        parent_frame, 
        (parent_frame:GetName() .. target_input_settings_.frame_id)
    )
    local target_label = util_.frame.GetChildRegion(
        parent_frame, "FontString",
        (parent_frame:GetName() .. target_input_settings_.label_id)
    )
    target_label:SetText(core_.localization_registry.Localize(target_input_settings_.label_text))
    target_input:SetTextInsets(unpack(target_input_settings_.text_insets))
    target_input:SetBackdropColor(unpack(target_input_settings_.background))
    target_input:SetMaxLetters(target_input_settings_.max_letters)
    target_input:SetText(action_table.target)
    --Clear focus when clicking elsewhere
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
                --Get text and clean any non numbers
                local target_text = util_.string.OnlyNumbers(self:GetText())
                self:SetText(target_text)
                action_table.target = tonumber(target_text) or nil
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
    local editing_frame = util_.frame.Create("Frame", parent_frame, "GotoActionEditFrameTemplate")
    editing_frame.action_table = action_table
    editing_frame.action_id = action_table.element_id
    local title_label = util_.frame.GetChildRegion(
        editing_frame,
        "FontString",
        (editing_frame:GetName() .. title_settings_.label_id)
    )
    title_label:SetText(action_number .. ") " .. core_.localization_registry.Localize(title_settings_.label_text))
    InitializeTargetInput(action_table, editing_frame)
    return editing_frame
end

--Creates a fresh action table containing the actions data
local function SetupTable(table)
    table.action_running = false
    table.target = 0
end

--Signals the start of the actions execution
local function StartExec(action_table, speech_id)
    action_table.action_running = true
end

--Updates the actions execution
local function UpdateExec(action_table, speech_id)
    if action_table.target then
        --Set pc to target offset by 1 (pc increments after finishing action)
        core_.speech_execution.SetExecutionProgramCounter(speech_id, (action_table.target - 1))
    end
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
