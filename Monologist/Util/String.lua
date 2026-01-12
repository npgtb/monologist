local _, addon = ...
local module_ = addon.GetModule("util.string")


--Returns a session safeish uuid
function module_.Uuid()
    return addon.GetName() .. "_" .. tostring(GetTime() * 1000)
end

--Removes the last charecter and returns string
function module_.RemoveLastChar(string)
    if #string > 0 then
        string = string:sub(1, -2)
    end
    return string
end

--Removes all non numbers from text
function module_.OnlyNumbers(string)
    return string:gsub("[^0-9]", "")
end
