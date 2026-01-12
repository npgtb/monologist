local _, addon = ...
local module_ = addon.GetModule("core.user_interface.action_dragging")

local core_ = addon.GetModule("core")
local util_ = addon.GetModule("util")
local ui_ = addon.GetModule("core.user_interface")

local spot_hightlight_settings_ = {
    active_blue = {0.3, 0.6, 1, 1}, 
    inactive_grey = {0.3, 0.3, 0.3, 1},
}

--Global frames available from the xml
local xml_frames_ = {
    action_viewport = MFEA_ActionEditScrollViewPort
}

local active_highlight = -1

--Returns index of the current active highglight
local function GetActiveHighlight()
    return active_highlight
end

--Sets the index of the current active highlight
local function SetActiveHighlight(new_index)
    active_highlight = new_index
end

--Stores the frame drag start positions into the frame, offset by the viewport
local function SetDragStartData(viewport, frame)
    frame.__drag_start_cursor_y = util_.frame.Scale(frame, select(2, GetCursorPosition()))
    frame.__drag_start_x, frame.__drag_start_y = (frame:GetLeft() - viewport:GetLeft()), (frame:GetBottom() - viewport:GetBottom())
end

--Records starting position of the frame and cursor and enables dragging
function module_.Start(frame)
    SetDragStartData(xml_frames_.action_viewport, frame)
    local order_map, spot_highlight_map = core_.speech_registry.GetActionOrder(ui_.GetEditModeTarget()), ui_.action_listing.GetSpotHighlightMap()
    --Detatch the frame from the scroll flow, if we are not the last action
    if not (frame.__action_ord_num >= order_map:Size()) then
        --Figure out if we are relative to the top of the viewport or the previous action
        local previous_frame, relative_location  = xml_frames_.action_viewport, "TOPLEFT"
        if frame.__action_ord_num > 1 then
            previous_frame, relative_location = spot_highlight_map[frame.__action_ord_num - 1], "BOTTOMLEFT"
        end
        --Get the next actions frame and set the relativity
        local next_frame = ui_.action_listing.GetActionFrameMap()[order_map[frame.__action_ord_num + 1]]
        util_.frame.ClearSetPoint(next_frame, "TOPLEFT", previous_frame, relative_location)
    end
    --Set dragging frame relative off the viewport
    util_.frame.ClearSetPoint(frame, "BOTTOMLEFT", xml_frames_.action_viewport, "BOTTOMLEFT", frame.__drag_start_x, frame.__drag_start_y)
    spot_highlight_map[frame.__action_ord_num]:Hide()
    frame.dragging = true
end

--Frame has been dragged in y direction, calculates the frame that should be
--above our frame being dragged, A.K.A the frame we should be relative off
local function CalculateOverlaidAction(frame, start_y, current_y, offset)
    local order_map = core_.speech_registry.GetActionOrder(ui_.GetEditModeTarget())
    --Calculate drag frame bottom and top y
    local viewport_y = xml_frames_.action_viewport:GetBottom()
    local drag_frame_bottom = (frame:GetBottom() - viewport_y)
    local drag_frame_top = drag_frame_bottom + frame:GetHeight()

    --From start, have we moved up or down? We need to search in that direction
    local search_ord_num, end_ord_num, search_direction = (frame.__action_ord_num + 1), (order_map:Size() + 1), 1
    if(start_y < current_y) then
        search_ord_num, end_ord_num, search_direction = (frame.__action_ord_num - 1), 0, -1
    end
    --Loop trough action frames, identifying the frame we are currently overlaying
    local overlaying, inspected_frame_top, inspected_frame_bottom, inspected_frame = false, 0, 0, nil
    while not (search_ord_num == end_ord_num) do
        inspected_frame = ui_.action_listing.GetActionFrameMap()[order_map[search_ord_num]]
        inspected_frame_bottom = inspected_frame:GetBottom() - viewport_y
        inspected_frame_top = inspected_frame_bottom + inspected_frame:GetHeight()
        --intersection?
        if(
            (drag_frame_bottom <= inspected_frame_top and drag_frame_bottom >= inspected_frame_bottom) or -- Bottom intersecting from top
            (drag_frame_top >= inspected_frame_bottom and drag_frame_top <= inspected_frame_top) -- Top intersecting from bottom
        ) then
            overlaying = true
            break
        end
        search_ord_num = search_ord_num + search_direction
    end
    --Return result
    return overlaying and search_ord_num or -1
end

--Calculates the current frame y. Preventing it going above the viewport
local function CalculateFrameY(frame, viewport)
    local delta_y = (util_.frame.Scale(frame, select(2, GetCursorPosition())) - frame.__drag_start_cursor_y)
    return math.min(
        (viewport:GetHeight() - frame:GetHeight()), 
        (frame.__drag_start_y + delta_y)
    )
end

--Update function for the action drag event
function module_.Update(frame)
    if frame.dragging then
        local spot_highlight_map = ui_.action_listing.GetSpotHighlightMap()
        --Calculate current Y and possible overlaying frame
        local current_frame_y = CalculateFrameY(frame, xml_frames_.action_viewport)
        util_.frame.ClearSetPoint(frame, "BOTTOMLEFT", xml_frames_.action_viewport, "BOTTOMLEFT", frame.__drag_start_x, current_frame_y)
        local overlaying_act_num = CalculateOverlaidAction(frame, frame.__drag_start_y, current_frame_y)
        --Should previous highlight be disabled?
        if GetActiveHighlight() > 0 and not (GetActiveHighlight() == overlaying_act_num) then
            util_.frame.GetChildRegion(
                spot_highlight_map[GetActiveHighlight()],
                "Texture",
                spot_highlight_map[GetActiveHighlight()]:GetName() .. "_Highlight"
            ):SetTexture(unpack(spot_hightlight_settings_.inactive_grey))
        end
        --Should current highlight be enabled?
        if overlaying_act_num > 0 and not (GetActiveHighlight() == overlaying_act_num) then
            util_.frame.GetChildRegion(
                spot_highlight_map[overlaying_act_num],
                "Texture",
                spot_highlight_map[overlaying_act_num]:GetName() .. "_Highlight"
            ):SetTexture(unpack(spot_hightlight_settings_.active_blue))    
        end
        SetActiveHighlight(overlaying_act_num)
    end
end

--Shuffle order table and rerender after drag
function module_.End(frame)
    local order_table = core_.speech_registry.GetActionOrder(ui_.GetEditModeTarget())
    local original_ord_num = frame.__action_ord_num
    local current_frame_y = CalculateFrameY(frame, xml_frames_.action_viewport)
    local new_ord_num = CalculateOverlaidAction(frame, frame.__drag_start_y, current_frame_y)
    --If drag calculation returned -1 we move to the end of the order table
    new_ord_num = (new_ord_num == -1) and order_table:Size() or new_ord_num
    if not (original_ord_num == new_ord_num) then
        --Are we shuffling up or down
        local order_dif = original_ord_num - new_ord_num
        local shuffle_direction, shuffle_progression, shuffle_end = (order_dif/math.abs(order_dif)), new_ord_num, original_ord_num
        --Shuffle the inbetweeners
        local current = order_table[shuffle_progression]
        repeat
            local next = order_table[shuffle_progression + shuffle_direction]
            order_table[shuffle_progression + shuffle_direction] = current
            current, shuffle_progression = next, (shuffle_progression + shuffle_direction)
        until shuffle_progression == shuffle_end
        --Swap the original value to the new position
        order_table[new_ord_num] = current
    end
    frame.dragging = false
    ui_.action_listing.RebuildEditViewport()
end
