--Retrieve global variables passed to the addon
local _, addon = ...
local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")
local module_ = addon.GetModule("core.speech_registry")


--Create/Retrieve saved variable
monologist_speech_registry_storage = monologist_speech_registry_storage or {}
local speech_registry_wrapper = nil

--Wraps the stored variable in a functionality metatable. Called from addon_loaded func
function module_.WrapSpeechRegistry()
    if not speech_registry_wrapper then
        speech_registry_wrapper = util_.table.MetaWrap(monologist_speech_registry_storage)
    end
end

--Returns reference to the speech registry
function module_.GetRegistry()
    return speech_registry_wrapper
end

--Returns a reference to the speech registration
function module_.GetRegistration(speech_id)
    return module_.GetRegistry()[speech_id]
end

--Registers a new speech to the speech registry
function module_.Register(speech_name)
    local registry = module_.GetRegistry()
    local new_id = registry:Size() + 1
    registry[new_id] = 
    {
        name = speech_name,
        speech_actions = {},
        action_order = {}
    }
    return new_id
end

function module_.Remove(speech_id)
    module_.GetRegistry()[speech_id] = nil
end

--Returns a reference to the speech actions table
function module_.GetActions(speech_id)
    return module_.GetRegistration(speech_id).speech_actions
end

--Returns a reference to the speech's action's table
function module_.GetActionTable(speech_id, action_id)
    return module_.GetActions(speech_id)[action_id]
end

--Returns a reference to the speech action order table
function module_.GetActionOrder(speech_id)
    return module_.GetRegistration(speech_id).action_order
end

--Checks if the given id is valid speech action order index
function module_.ValidActionOrderIndex(speech_id, order_index)
    return not (module_.GetActionOrder(speech_id)[order_index] == nil)
end

--Returns action id for the given order index in the speech
function module_.GetActionIdFromOrder(speech_id, order_index)
    return module_.GetActionOrder(speech_id)[order_index]
end

--Initializes a new action and adds it to the speech
function module_.CreateAction(speech_id, action_type)
    local actions = module_.GetActions(speech_id)
    local order = module_.GetActionOrder(speech_id)
    --Create action
    local action_id = action_type .. util_.string.Uuid()
    actions[action_id] = 
    {
        action_type = action_type,
        action_id = action_id,
        action_started = false,
    }
    
    core_.action_registry.GetRegistration(action_type).setup_table(actions[action_id])
    --Set actions execution order as the last
    order[order:Size() +1] = action_id
end

--Removes action from speech
function module_.DeleteAction(speech_id, action_id)
    local actions = module_.GetActions(speech_id)
    local order = module_.GetActionOrder(speech_id)
    --Remove the action from the order table
    local shift = 0
    for index, index_action_id in order:Iter() do
        --Shift actions forward of the removal, back by one
        local new_index = index - shift
        order[new_index] = order[index]
        --Start shifting?
        if action_id == index_action_id then
            shift = 1
        end
    end
    order[order:Size()] = nil
    actions[action_id] = nil
end