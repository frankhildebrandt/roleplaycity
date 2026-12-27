local bit = require("bit")
local Look = require("games.linden.character.look")
local Clothing = require("games.linden.character.clothing")
local Ownership = {}

-- A byte per slot records every choice acquired so far. The empty option is always available.
local empty = {outfit = 8, trousers = 8, lower = 5, shoes = 4, socks = 4}
local keys = {"outfit", "dye", "pants", "glasses"}
for _, group in ipairs(Clothing.groups) do
    for _, key in ipairs(group) do keys[#keys + 1] = key end
end
local index = {}
for i, key in ipairs(keys) do index[key] = i * 2 - 1 end

function Ownership.empty(key)
    return empty[key] or 1
end

function Ownership.slot(key)
    return index[key] ~= nil
end

local function mask(owned, key)
    local i = index[key]
    return tonumber(owned:sub(i, i + 1), 16)
end

function Ownership.valid(owned)
    if type(owned) ~= "string" or #owned ~= 2 * #keys or not owned:match("^[0-9a-f]+$") then return false end
    for _, key in ipairs(keys) do
        local n = mask(owned, key)
        if n >= 2 ^ Look.limits[key] or bit.band(n, 2 ^ (Ownership.empty(key) - 1)) == 0 then return false end
    end
    return true
end

function Ownership.has(owned, key, value)
    return bit.band(mask(owned, key), 2 ^ (value - 1)) ~= 0
end

function Ownership.add(owned, look)
    local nextItems = {}
    for i, key in ipairs(keys) do
        local n = owned and mask(owned, key) or 2 ^ (Ownership.empty(key) - 1)
        nextItems[i] = ("%02x"):format(bit.bor(n, 2 ^ (look[key] - 1)))
    end
    return table.concat(nextItems)
end

function Ownership.initial(code)
    return Ownership.add(nil, Look.decode(code))
end

-- Shopping may add pieces, the salon alters only appearance, home dressing uses the owner's wardrobe.
function Ownership.accept(owned, before, after, salon, shop)
    for _, key in ipairs(Look.fields) do
        if before[key] ~= after[key] then
            if index[key] then
                if not shop and not Ownership.has(owned, key, after[key]) then return false end
            elseif not salon then
                return false
            end
        end
    end
    return true
end

return Ownership
