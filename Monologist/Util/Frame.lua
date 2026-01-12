local _, addon = ...

local util_ = addon.GetModule("util")
local module_ = addon.GetModule("util.frame")

--Storage for the frame recycling
local frame_recycler_registry_ = util_.table.MetaWrap({})

--Returns a reference to the frame recycler registry
local function GetFrameRecyclerRegistry()
    return frame_recycler_registry_
end

--Helper to fetch the child frames from parent frames
function module_.GetChildFrame(parent_frame, child_id)
    for _, child in ipairs({ parent_frame:GetChildren() }) do
        if child:GetName() == child_id then
            return child
        end
    end
    return nil
end

--Helper to fetch the child Regions (Textures etc) from parent frames
function module_.GetChildRegion(parent_frame, region_type, child_id)
    for _, child in ipairs({ parent_frame:GetRegions() }) do
        if child:GetObjectType() == region_type and child:GetName() == child_id then
            return child
        end
    end
    return nil
end

--Clears the frames points and sets a new one
function module_.ClearSetPoint(frame, ...)
    frame:ClearAllPoints()
    frame:SetPoint(...)
end

--Scales the value from screen space to the frames space
function module_.Scale(frame, value)
    return value / frame:GetEffectiveScale()
end

--Sends the given frame down the recycling pipeline
function module_.Recycle(frame)
    local frame_recycler_registry = GetFrameRecyclerRegistry()
    local type = frame:GetObjectType()
    local keyd_template = frame.__parent_template
    --Create storage buckets if needed
    if frame_recycler_registry[type] == nil then 
        frame_recycler_registry[type] = {}
    end
    if frame_recycler_registry[type][keyd_template] == nil then
        frame_recycler_registry[type][keyd_template] = {}
    end
    --Store the frame at the tail of the bucket
    local tail = frame_recycler_registry[type][keyd_template]:Size() + 1
    frame_recycler_registry[type][keyd_template][tail] = frame
end

--Recyclable frames. Recycled based on their type and template.
function module_.Create(type, parent, template)
    local frame_recycler_registry = GetFrameRecyclerRegistry()
    local available_frame, keyd_template = nil, (template or "NOT_TEMPLATED")
    --Is pre-existing frame available that fills our recuirements?
    if frame_recycler_registry[type] and frame_recycler_registry[type][keyd_template] and frame_recycler_registry[type][keyd_template]:Size() > 0 then
        local tail = frame_recycler_registry[type][keyd_template]:Size()
        available_frame = frame_recycler_registry[type][keyd_template][tail]
        frame_recycler_registry[type][keyd_template][tail] = nil
        available_frame:SetParent(parent)
    end
    --If not create a new frame with the settings
    if available_frame == nil then
        local frame_id = addon.GetName() .. "_frame_" .. util_.string.Uuid()
        available_frame = CreateFrame(type, frame_id, parent, template)
        available_frame.__parent_template = keyd_template
    end
    return available_frame
end

