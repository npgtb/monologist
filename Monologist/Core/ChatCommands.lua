--Retrieve global variables passed to the addon
local _, addon = ...
local util_ = addon.GetModule("util")
local core_ = addon.GetModule("core")

--Commands
local commands_ = {
    play = "play",
    stop = "stop",
    edit = "edit",
    status = "status",
    list = "list",
    help = "help"
}

--Lists the available speeches
local function ListSpeeches(args)
    for index, value in core_.speech_registry.GetRegistry():Iter() do
        print(index, ".) ",  value.name)
    end
end

--Executes a given speech
local function PlaySpeech(args)
    if #args < 1 or #args > 1 or tonumber(args[1]) == nil then
        print(
            core_.localization_registry.Localize(
                "LOCAL_PLAY_HELP_STRING",
                commands_.play, commands_.list
            )
        )
        return
    end
    local speech_id = tonumber(args[1])
    if core_.speech_registry.GetRegistration(speech_id) == nil then
        print(
            core_.localization_registry.Localize(
                "LOCAL_PLAY_HELP_STRING",
                commands_.play, commands_.list
            )
        )
        return
    end
    core_.speech_execution.AddToExecutionStack(speech_id)
end

--Stops given speeches execution
local function StopSpeech(args)
    if #args < 1 or #args > 1 or tonumber(args[1]) == nil then
        print(
            core_.localization_registry.Localize(
                "LOCAL_STOP_HELP_STRING",
                commands_.stop, commands_.status
            )
        )
        return
    end
    local speech_id = tonumber(args[1])
    if core_.speech_registry.GetRegistration(speech_id) == nil then
        print(
            core_.localization_registry.Localize(
                "LOCAL_STOP_HELP_STRING",
                commands_.play, commands_.list
            )
        )
        return
    end
    core_.speech_execution.RemoveFromExecutionStack(speech_id)
end

--Enables the editing frame
local function EditSpeeches(args)
    core_.user_interface.ShowEditFrame()
end

--Prints the current status of monologist
local function ShowStatus(args)
    --Get playing speeches as string
    local speech_list = ""
    for speech_id, exec_table  in core_.speech_execution.GetExecutionStack():Iter() do
        speech_list = speech_list .. " " .. speech_id .. " (" .. core_.speech_registry.GetRegistration(speech_id).name .. ")" .. ","
    end
    speech_list = util_.string.RemoveLastChar(speech_list)
    print(core_.localization_registry.Localize("LOCAL_STATUS_TEXT", speech_list))
end

--Parses the user input
local function ParseInput(input)
    --Assume no argumentation
    local command, args = input, {}
    --Split on whitespaces
    for arg in input:gmatch("%S+") do
        table.insert(args, arg)
    end
    --If argumentation, pick cmd from split data
    if #args > 0 then
        command = args[1]
        table.remove(args, 1)
    end
    return command, args
end

--Parses and handles the /monologist slash cmd
--Cmd going to be in format /monologist <edit | list | help | play <speech_id>>
local function MonologistCmd(input)
    local cmd_executors = {
        [commands_.play] =  PlaySpeech,
        [commands_.stop] =  StopSpeech,
        [commands_.edit] = EditSpeeches,
        [commands_.list] = ListSpeeches,
        [commands_.status] = ShowStatus,
    }
    --Parse input and trigger matching activity
    local command, args = ParseInput(input)
    if cmd_executors[command] ~= nil then
        cmd_executors[command](args)
    else 
        --Print the usage information
        print(
            core_.localization_registry.Localize(
                "LOCAL_HELP_STRING",
                commands_.help, commands_.edit, commands_.list, 
                commands_.status, commands_.play, commands_.stop
            )
        )
    end
end

SLASH_MONOLOGIST1 = "/monologist"
SlashCmdList["MONOLOGIST"] = MonologistCmd