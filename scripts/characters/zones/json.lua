-- Read the JSON header of a GLB. Escapes keep their backslash, since mesh names never contain any.
local text, at

local function skip()
    at = text:find("[^%s,:]", at)
    return text:sub(at, at)
end

local value

local function word()
    local stop = at + 1
    while true do
        stop = text:find('["\\]', stop)
        if text:byte(stop) == 34 then break end
        stop = stop + 2
    end
    local found = text:sub(at + 1, stop - 1)
    at = stop + 1
    return found
end

local function list()
    local items = {}
    at = at + 1
    while skip() ~= "]" do items[#items + 1] = value() end
    at = at + 1
    return items
end

local function object()
    local fields = {}
    at = at + 1
    while skip() ~= "}" do
        local name = word()
        fields[name] = value()
    end
    at = at + 1
    return fields
end

function value()
    local first = skip()
    if first == '"' then return word() end
    if first == "[" then return list() end
    if first == "{" then return object() end
    local found = text:match("^[^%s,%]}]+", at)
    at = at + #found
    return tonumber(found) or found == "true"
end

return function(source)
    text, at = source, 1
    return value()
end
