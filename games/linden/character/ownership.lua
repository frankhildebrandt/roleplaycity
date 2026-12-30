local Armwear = require("games.linden.character.armwear")
local Collection = require("games.linden.character.collection")
local Costumes = require("games.linden.character.costumes")
local bit = require("bit")
local Details = require("games.linden.character.details")
local Look = require("games.linden.character.look")
local Clothing = require("games.linden.character.clothing")
local Pieces = require("games.linden.character.separates")
local Ownership = {}

-- Every choice owns one bit and four choices share a hex digit. Released slots keep their places.
local empty = {outfit = 8, trousers = 8, lower = 5, shoes = 4, socks = 4, mascotHead = 2}
local keys = {"outfit", "dye", "pants", "glasses"}
for _, group in ipairs(Clothing.groups) do
    for _, key in ipairs(group) do keys[#keys + 1] = key end
end
local released = #keys * 2
for i = 1, #Collection.fields - #Collection.trims do keys[#keys + 1] = Collection.fields[i] end

function Ownership.empty(key)
    return empty[key] or 1
end

local index, neutral = {}, ""
local function reserve(key, room)
    local free = (key == "mascotHead" or key == "coatClosure") and 3 or 2 ^ (Ownership.empty(key) - 1)
    neutral = neutral .. string.rep("0", room / 4 - 2) .. ("%02x"):format(free)
    index[key] = {last = #neutral, room = room}
end

local extensions = {coat = 128, shoeCut = 192, top = 128, bottom = 128}
local klint = {dress = 128, bra = 128, briefs = 128, top = 256, bottom = 192, coat = 256,
               shoeCut = 256, headwear = 128, eyewear = 128}
local function extend(key, room)
    local entry = index[key]
    neutral = neutral .. string.rep("0", (room - entry.room) / 4)
    index[key] = {room = room, last = #neutral + entry.room / 4, previous = entry}
end

-- Keep the original bit positions. The extra palette choices follow the entire released block.
for i, key in ipairs(keys) do
    if i <= released / 2 + Collection.released then reserve(key, Collection.labels[key] and 64 or 8) end
end
for _, key in ipairs(keys) do
    local entry = index[key]
    if key == "coatClosure" then
        -- Freeze the end of the published accessory block before any new slots are assigned.
        extend("coat", extensions.coat)
        extend("shoeCut", extensions.shoeCut)
    end
    if not entry then
        reserve(key, klint[key] and 64 or Look.limits[key] > 128 and 132 or Look.limits[key] > 64 and 128 or 64)
    elseif entry.room == 64 and Look.limits[key] > 64 and not extensions[key] and not klint[key] then
        extend(key, 128)
    end
end

-- Each block counts backwards from its own end. Keep both published mask bytes in place.
extend("mask", 16)
extend("mask", 32)
extend("top", extensions.top)
extend("bottom", extensions.bottom)
for _, key in ipairs(Details.jewellery) do extend(key, 16) end
extend("coat", 192)
-- Append in save order, including the second half of existing cut libraries.
for _, key in ipairs(keys) do
    if klint[key] then extend(key, klint[key]) end
end
-- Later choices follow the complete published block.
for _, key in ipairs(Collection.trims) do
    keys[#keys + 1] = key
    reserve(key, 16)
end
extend("neck", 64)
extend("shoeCut", 1024)
extend("bra", 1024)
extend("briefs", 1024)
for _, key in ipairs({"dress", "top", "bottom", "coat"}) do extend(key, 1024) end
for _, key in ipairs(Collection.layers) do
    keys[#keys + 1] = key
    reserve(key, key == "harness" and 1024 or key == "harnessFinish" and 16 or 128)
end

local free = {}
for _, key in ipairs(Collection.alterations) do free[key] = true end

function Ownership.slot(key)
    return index[key] ~= nil or free[key] == true
end

-- A record leaves out its neutral rest, so later slots read as empty in every older one.
local function read(owned, key, value)
    local slot = index[key]
    while slot.previous and value <= slot.previous.room do slot = slot.previous end
    local at = slot.last - math.floor((value - 1) / 4)
    local digit = tonumber((at > #owned and neutral or owned):sub(at, at), 16)
    return at, digit, 2 ^ ((value - 1) % 4)
end

local function unlocked(owned, key, value)
    local _, digit, flag = read(owned, key, value)
    return bit.band(digit, flag) ~= 0
end

function Ownership.has(owned, key, value)
    if not Ownership.slot(key) or type(value) ~= "number" or value % 1 ~= 0 or value < 1 or value > Look.limits[key] then
        return false
    end
    if free[key] then return true end
    if key == "bra" and value == 17 or unlocked(owned, key, value) then return true end
    if key == "mascotHead" then
        local suit = Costumes.suits[value]
        return suit ~= nil and unlocked(owned, "costume", suit)
    end
    -- A pair of gloves includes its closed fingers even when bought with an open finish.
    if key == "armEnd" and value == 3 then
        for cut in pairs(Armwear.gloves) do
            if unlocked(owned, "armwear", cut) then return true end
        end
    end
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
            if Ownership.slot(key) then
                if not shop and not Ownership.has(owned, key, after[key]) then return false end
            elseif not salon then
                return false
            end
        end
    end
    return true
end

return Ownership
