local _, addon = ...
local module_ = addon.GetModule("core.user_interface.action_listing")

local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")
local ui_ = addon.GetModule("core.user_interface")

local spot_hightlight_settings_ = {
    inactive_grey = {0.3, 0.3, 0.3, 1}
}

local xml_frames_ = {
    action_viewport = MFEA_ActionEditScrollViewPort,
    edit_area_parent = MonologistFrame_EditingArea,
    edit_area_title = MFEA_Edit_Area_Title,
}

local action_frame_map_ = util_.table.MetaWrap({})
local action_spot_highlight_map_ = util_.table.MetaWrap({})

--Returns a reference to the action to frame map table
function module_.GetActionFrameMap()
    return action_frame_map_
end

--Returns a reference to the spot highlight map
function module_.GetSpotHighlightMap()
    return action_spot_highlight_map_
end

--Attaches a X button for removing the action
local function AttachRemoveButton(action_frame)
    local button_id = action_frame:GetName() .. "_CloseButton"
    --Search for existing close button
    if util_.frame.GetChildFrame(action_frame, button_id) == nil then
        --Attach a new one
        local close = CreateFrame("Button", button_id, action_frame, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", -5, -5)
        close:SetScript(
            "OnClick",
            ui_.manage_actions.Remove
        )
    end
end

--Creates and setups the action editing frame
local function CreateEditFrame(action_type, parent_frame, action_table, action_id, action_order_number, relative_point, relative_location)
    --Create Action edit frame
    local action_edit_frame = core_.action_registry.GetRegistration(action_type).create_edit_frame(
        action_table, parent_frame, action_order_number
    )
    action_edit_frame.__action_ord_num, action_edit_frame.__action_id = action_order_number, action_id
    action_edit_frame:RegisterForDrag("LeftButton")
    action_edit_frame:SetScript("OnDragStart", ui_.action_dragging.Start)
    action_edit_frame:SetScript("OnUpdate", ui_.action_dragging.Update)
    action_edit_frame:SetScript("OnDragStop", ui_.action_dragging.End)
    util_.frame.ClearSetPoint(action_edit_frame, "TOPLEFT", relative_point, relative_location)
    AttachRemoveButton(action_edit_frame)
    action_edit_frame:Show()
    return action_edit_frame
end

--Creates the drag spot highlighter
local function CreateDragHighlight(parent_frame, relative_point)
    local drag_highlight_frame = util_.frame.Create("Frame", parent_frame, "ActionDragSpotHighlightTemplate")
    util_.frame.ClearSetPoint(drag_highlight_frame, "TOPLEFT", relative_point, "BOTTOMLEFT")
    util_.frame.GetChildRegion(
        drag_highlight_frame,
        "Texture",
        drag_highlight_frame:GetName() .. "_Highlight"
    ):SetTexture(unpack(spot_hightlight_settings_.inactive_grey))
    drag_highlight_frame:Show()
    return drag_highlight_frame
end

--Clears the ActionEditScroll content area of previous content
local function ClearScrollViewport()
    --Go trough viewports child elements
    for _, viewport_element in ipairs({xml_frames_.action_viewport:GetChildren()}) do
        --Detach the element and recycle it
        viewport_element:Hide()
        viewport_element:SetParent(nil)
        util_.frame.Recycle(viewport_element)
    end
end

--Rebuilds the ActionEditScroll area from data
function module_.RebuildEditViewport()
    ClearScrollViewport()
    local order_table = core_.speech_registry.GetActionOrder(ui_.GetEditModeTarget())
    local frame_map, spot_highlight_map = module_.GetActionFrameMap(), module_.GetSpotHighlightMap()
    frame_map:Clear(); spot_highlight_map:Clear()
    --Start relative to the viewport
    local relative_point, relative_location = xml_frames_.action_viewport, "TOPLEFT"
    for action_ord_num = 1, order_table:Size() do
        local action_id = order_table[action_ord_num]
        local action_table = core_.speech_registry.GetActionTable(ui_.GetEditModeTarget(), action_id)
        frame_map[action_id] = CreateEditFrame(
            action_table.action_type, xml_frames_.action_viewport, action_table, action_id, action_ord_num,
            relative_point, relative_location
        )
        spot_highlight_map[action_ord_num] = CreateDragHighlight(
            xml_frames_.action_viewport, frame_map[action_id]
        )
        --Change the relativity to be from the last created drag highlight
        relative_point, relative_location = spot_highlight_map[action_ord_num], "BOTTOMLEFT"
    end
end

--Display the components
function module_.ShowComponents()
    xml_frames_.edit_area_parent:Show()
end

--Hide the components
function module_.HideComponents()
    xml_frames_.edit_area_parent:Hide()
end

--Sets the edit area data based on the new speech
function module_.ChangeTargetSpeech(speech_id)
    xml_frames_.edit_area_title:SetText(
        core_.localization_registry.Localize(
            "LOCAL_EDIT_AREA_TITLE",
            core_.speech_registry.GetRegistration(speech_id).name
        )
    )
    module_.RebuildEditViewport()
    module_.ShowComponents()
end