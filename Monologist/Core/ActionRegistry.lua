--Retrieve global variables passed to the addon
local _, addon = ...
local util_ = addon.GetModule("util")
local module_ = addon.GetModule("core.action_registry")

--Create action registry
local action_registery_ = util_.table.MetaWrap({})

--Returns table reference to the action register
function module_.GetRegistry()
    return action_registery_
end

--Returns table reference to the action registration
function module_.GetRegistration(action_id)
    return module_.GetRegistry()[action_id]
end

--Appends a new registration to the action register
function module_.Register(action_id, get_name_func, create_edit_frame_func, setup_table_func, start_exec_func, update_exec_func, has_exec_finished_func)
    module_.GetRegistry()[action_id] = 
    {
        get_name = get_name_func,
        create_edit_frame = create_edit_frame_func,
        setup_table = setup_table_func,
        start_exec = start_exec_func,
        update_exec = update_exec_func,
        has_exec_finished = has_exec_finished_func
    }
    
end

--Returns table reference to the action registration
function module_.HasRegistration(action_id)
    return not (module_.GetRegistration(action_id) == nil)
end

