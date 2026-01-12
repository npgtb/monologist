local _, addon = ...
local module_ = addon.GetModule("util.table")

--Wraps the storage table with utility metatable
function module_.MetaWrap(storage)
    --Count table members?
    if storage.__count == nil then 
        storage.__count = 0
        for key, _ in pairs(storage) do
            if string.find(key, "__") == nil then
                storage.__count = storage.__count + 1
            end
        end
    end
    
    --Variables get captured by the metatable
    local proxy = {}
    local children = {}

    --Retrieves/Creates Childs metatable wrapper
    local function GetChildWrap(key, value)
        if not children[key] then
            children[key] = module_.MetaWrap(value)
        end
        return children[key]
    end

    --Removes child wrap
    local function RemoveChildWrap(key)
        if children[key] then
            children[key] = nil
        end
    end

    --Provide access to the utility and values
    local function Index(table, key)
        --Utility access
        local utility = {
            Size = getmetatable(table).__size,
            Iter = getmetatable(table).__iter,
            Clear = getmetatable(table).__clear
        }
        if utility[key] then
            return utility[key]
        end
        --Value access
        local value = storage[key]
        --Wrap tables without metatable
        if type(value) == "table" and getmetatable(value) == nil then
            value = GetChildWrap(key, value)
        end
        return value
    end

    --Shuffle remover
    local function RemoveIndex(remove_index)
        --Shuffle everything with numeric index back by one
        local shuffle_current, shuffle_next  = remove_index, remove_index + 1
        while storage[shuffle_current] and storage[shuffle_next] do
            storage[shuffle_current] = storage[shuffle_next]
            RemoveChildWrap(shuffle_current)
            shuffle_current, shuffle_next = shuffle_next, shuffle_next + 1
        end
        --Mark last space as removed
        if storage[shuffle_current] then
            RemoveChildWrap(shuffle_current)
            storage[shuffle_current] = nil
            rawset(storage, "__count", storage.__count - 1)
        end
    end

    --Keep track of the size of the table
    local function NewIndex(table, key, value)
        --New key and value is not null
        if rawget(storage, key) == nil and value ~= nil then
            rawset(storage, "__count", storage.__count + 1)
            rawset(storage, key, value)
        --Removing item from the table
        elseif rawget(storage, key) ~= nil and value == nil then
            --For numeric keys inhib array like behaviour
            if type(number) == "number" or tonumber(key) then
                RemoveIndex(key)
            else
                rawset(storage, "__count", storage.__count - 1)
                RemoveChildWrap(key)
                rawset(storage, key, value)
            end
        else
            rawset(storage, key, value)
        end
    end

    --Allow easy iteration of the table data
    local function Iter()
        --Next data pair
        local function NextDataPair(table, last_key)
            --Loop until we get key without __ or nil
            local next_key, next_value = next(table, last_key)
            while next_key ~= nil and string.find(next_key, "__") ~= nil do
                next_key, next_value = next(table, next_key)
            end
            --Wrap tables if they dont have metatable
            if next_key and type(next_value) == "table" and getmetatable(next_value) == nil then
                next_value = GetChildWrap(next_key, next_value)
            end
            return next_key, next_value
        end
        --Return iterator
        return NextDataPair, storage, nil
    end

    --Clear the data fields from the table
    local function ClearData(table)
        for data_key, _ in table:Iter() do
            storage[data_key] = nil
            if children[data_key] then
                children[data_key] = nil
            end
        end
        storage["__count"] = 0
    end
    
    --Size getter
    local function Size(table)
        return rawget(storage, "__count")
    end

    --Size utility meta table
    local metatable = {
        __index = Index,
        __newindex = NewIndex,
        __iter = Iter,
        __clear = ClearData,
        __size = Size
    }
    return setmetatable(proxy, metatable)
end

--Returns a table array containing the data keys of given table
function module_.DataKeys(table)
    local dkeys = module_.MetaWrap({})
    for key, _ in table:Iter() do
        --Ignore functionality
        if string.find(key, "__") == nil then
            dkeys[dkeys:Size() + 1] = key
        end
    end
    return dkeys
end

--Prints the given tables data contents
function module_.Print(table)
    for key, value in table:Iter() do
        print("Table @", key, ":", value)
    end
end