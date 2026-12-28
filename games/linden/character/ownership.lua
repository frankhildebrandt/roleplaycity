local Collection = require("games.linden.character.collection")
local bit = require("bit")
local Look = require("games.linden.character.look")
local Clothing = require("games.linden.character.clothing")
local Pieces = require("games.linden.character.separates")
local Ownership = {}

-- Every choice owns one bit and four choices share a hex digit. Released slots keep their places.
local empty = {outfit = 8, trousers = 8, lower = 5, shoes = 4, socks = 4}
local keys = {"outfit", "dye", "pants", "glasses"}
for _, group in ipairs(Clothing.groups) do
    for _, key in ipairs(group) do keys[#keys + 1] = key end
end
local released = #keys * 2
for _, key in ipairs(Collection.fields) do keys[#keys + 1] = key end

function Ownership.empty(key)
    return empty[key] or 1
end

local index, neutral = {}, ""
for _, key in ipairs(keys) do
    local room = Collection.labels[key] and Collection.room or 8
    neutral = neutral .. ("%0" .. room / 4 .. "x"):format(2 ^ (Ownership.empty(key) - 1))
    index[key] = {last = #neutral, room = room}
end

function Ownership.slot(key)
    return index[key] ~= nil
end

-- A record leaves out its neutral rest, so later slots read as empty in every older one.
local function read(owned, key, value)
    local at = index[key].last - math.floor((value - 1) / 4)
    local digit = tonumber((at > #owned and neutral or owned):sub(at, at), 16)
    return at, digit, 2 ^ ((value - 1) % 4)
end

local function unlocked(owned, key, value)
    local _, digit, flag = read(owned, key, value)
    return bit.band(digit, flag) ~= 0
end

function Ownership.has(owned, key, value)
    if not index[key] or type(value) ~= "number" or value % 1 ~= 0 or value < 1 or value > Look.limits[key] then
        return false
    end
    if key == "bra" and value == 17 or unlocked(owned, key, value) then return true end
    local old, id, pair, cuts = Pieces.previous(key, value)
    if not old or not id or not unlocked(owned, old, id) then return false end
    if not pair then return true end
    for i = 2, #cuts do
        if unlocked(owned, pair, cuts[i]) then return true end
    end
    return false
end

function Ownership.valid(owned)
    if type(owned) ~= "string" or #owned < released or #owned > #neutral then return false end
    if owned:find("[^0-9a-f]") then return false end
    for _, key in ipairs(keys) do
        if not unlocked(owned, key, Ownership.empty(key)) then return false end
        for value = Look.limits[key] + 1, index[key].room do
            if unlocked(owned, key, value) then return false end
        end
    end
    return true
end

function Ownership.add(owned, look)
    local record = owned or ""
    record = record .. neutral:sub(#record + 1)
    for _, key in ipairs(keys) do
        local at, digit, flag = read(record, key, look[key])
        record = record:sub(1, at - 1) .. ("%x"):format(bit.bor(digit, flag)) .. record:sub(at + 1)
    end
    local size = #record
    while size > released and record:byte(size) == neutral:byte(size) do size = size - 1 end
    return record:sub(1, size)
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
