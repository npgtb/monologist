local _, addon = ...
local module_ = addon.GetModule("core.user_interface.manage_actions")

local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")
local ui_ = addon.GetModule("core.user_interface")


--Global frames available from the xml
local xml_frames_ = {
    new_action_button = MFEA_AddNewAction,
    action_type_drowdown = MFEA_ActionTypeSelector,
}

--Adds new action defined by the action dropdown
local function Add(self)
    local action_type = UIDropDownMenu_GetSelectedValue(xml_frames_.action_type_drowdown)
    --Valid action?
    if core_.action_registry.HasRegistration(action_type) then
        core_.speech_registry.CreateAction(ui_.GetEditModeTarget(), action_type)
        ui_.action_listing.RebuildEditViewport()
    end
end

--Removes the given action
function module_.Remove(self)
    core_.speech_registry.DeleteAction(
        ui_.GetEditModeTarget(), 
        self:GetParent().__action_id --Parent is the action frame
    )
    ui_.action_listing.RebuildEditViewport()
end

--Appends all available options to the action selector dropdown
local function SetActionsDDOptions(self, level)
    --Loop trough registered actions and append them to dd
    for action_id, action_table in core_.action_registry.GetRegistry():Iter() do
        local dd_item = UIDropDownMenu_CreateInfo()
        dd_item.text = action_table.get_name()
        dd_item.func = function() 
            UIDropDownMenu_SetSelectedValue(self, action_id)
            UIDropDownMenu_SetText(self, action_table.get_name())
        end
        UIDropDownMenu_AddButton(dd_item)
    end
end

--Initializes the actions dropdown
local function InitializeActionsDD()
    UIDropDownMenu_Initialize(xml_frames_.action_type_drowdown, SetActionsDDOptions)
    UIDropDownMenu_SetSelectedValue(xml_frames_.action_type_drowdown, nil)
    UIDropDownMenu_SetText(xml_frames_.action_type_drowdown, core_.localization_registry.Localize("LOCAL_CHOOSE_ACTION"))
end

--Initializes all the components
function module_.InitializeComponents()
    xml_frames_.new_action_button:SetScript("OnClick", Add)
    InitializeActionsDD()
end