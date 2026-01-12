--Retrieve global variables passed to the addon
local _, addon = ...
local util_ = addon.GetModule("util")
local core_ = addon.GetModule("core")
local module_ = addon.GetModule("core.speech_execution")

--Create execution stack and settings
local execution_stack_ = util_.table.MetaWrap({})
local execution_elapsed_ = 0
local execution_settings_ = {
    fps = 2
}

--Returns reference to the execution stack table
function module_.GetExecutionStack()
    return execution_stack_
end

--Returns a reference to the speeches execution stack table
function module_.GetSpeechExecutionTable(speech_id)
    return module_.GetExecutionStack()[speech_id]
end

--Returns flag if the speech exists in the execution stack
function module_.SpeechIsBeingExecuted(speech_id)
    return not (module_.GetExecutionStack()[speech_id] == nil)
end

--Appends the speech_id for execution 
function module_.AddToExecutionStack(speech_id)
    module_.GetExecutionStack()[speech_id] = 
    {
        program_counter = 1
    }
end

--Retrieves the speeches program counter
function module_.GetExecutionProgramCounter(speech_id)
    if module_.SpeechIsBeingExecuted(speech_id) then
        return module_.GetSpeechExecutionTable(speech_id).program_counter
    end
    return nil
end

--Changes the speeches program counter
function module_.SetExecutionProgramCounter(speech_id, new_value)
    if module_.SpeechIsBeingExecuted(speech_id) then
        module_.GetSpeechExecutionTable(speech_id).program_counter = new_value
    end
end

--Removes the speech_id from the execution stack
function module_.RemoveFromExecutionStack(speech_id)
    if module_.SpeechIsBeingExecuted(speech_id) then
        module_.GetExecutionStack()[speech_id] = nil
    end
end

--Executors update function
local function RunExecutionUpdate()
    for speech_id, execution_table in module_.GetExecutionStack():Iter() do
        if core_.speech_registry.ValidActionOrderIndex(speech_id, execution_table.program_counter) then
            local current_action_table = core_.speech_registry.GetActionTable(
                speech_id, 
                core_.speech_registry.GetActionIdFromOrder(speech_id, execution_table.program_counter)
            )
            local action_registration = core_.action_registry.GetRegistration(current_action_table.action_type)
            --Check status of action: Needs to be started, Needs update
            if not current_action_table.action_started then
                action_registration.start_exec(current_action_table, speech_id)
                current_action_table.action_started = true
            else 
                action_registration.update_exec(current_action_table, speech_id)
            end

            --Check for action end. if pc is modified by the action, we need to finish the action now
            if action_registration.has_exec_finished(current_action_table) then
                execution_table.program_counter = execution_table.program_counter + 1
                current_action_table.action_started = false
            end
        else
            module_.RemoveFromExecutionStack(speech_id)
        end
    end
end

--Check if the execution needs a update
function module_.ExecutionUpdate(delta_time)
    local update_threshold = (1 / execution_settings_.fps)
    execution_elapsed_ = execution_elapsed_ + delta_time
    if execution_elapsed_ >= update_threshold then
        RunExecutionUpdate()
        execution_elapsed_ = 0
    end
end

