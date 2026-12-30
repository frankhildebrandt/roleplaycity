local bit = require("bit")
local symbols = require("games.linden.symbols")
local Torso = require("games.linden.character.torso")

-- The first four choices remain in the original group symbols. Keep the published jewellery order.
local Details = {
    base = {mask = 4, socks = 4},
    jewellery = {"neck", "wristL", "wristR", "ringL1", "ringL2", "ringL3",
        "ringL4", "ringL5", "ringR1", "ringR2", "ringR3", "ringR4", "ringR5"},
}
for _, key in ipairs(Details.jewellery) do Details.base[key] = 4 end
local collection, precise = symbols[60], symbols[61]
local compact, expanded, released = symbols[63], symbols[62], 70
-- Reserve a second page of each seven-bit coat layout without adding a byte to long profiles.
local klint = symbols[56]
local coatPage = {[klint] = symbols[55], [expanded] = symbols[59], [precise] = symbols[58], [collection] = symbols[57]}
local basePrefix = {}
for prefix, page in pairs(coatPage) do basePrefix[page] = prefix end
local extra = {shoeCut = 8, coat = 7}
-- Two five-bit fields leave room for every new cut within the same 136-symbol envelope.
local island = {bra = 7, briefs = 7, dress = 7, top = 8, bottom = 8, headwear = 7,
                eyewear = 7, belt = 6, skirt = 6, beardCut = 5, vest = 5}
local sizes = {top = 7, bottom = 7, headwear = 6, armwear = 6}

-- Widths are part of the save format, independent of how many cuts are currently offered.
local widths = {
    coatClosure = 1, skirt = 5, headwear = 5, belt = 5, armwear = 5, shorts = 4,
    chest = 3, bust = 3, neckline = 3, bustL = 3, bustR = 3, liftL = 3, liftR = 3, cleavage = 3,
    fullness = 4, belly = 4, hipWidth = 4, glutes = 4, thighSize = 4, armSize = 4, thighGap = 4, calfSize = 4,
    stockingsCuff = 4, stockingsWeave = 3, armSide = 2, armEnd = 2, mascotHead = 3, shoeAccent = 7,
    shirtColor = 8, trousersColor = 8, lowerColor = 8, glovesColor = 8, socksColor = 8, mascotColor = 8,
}

local function width(key)
    if widths[key] then return widths[key] end
    if key:find("Color$") or key:find("Print$") then return 7 end
    return 6
end

-- A reserved prefix selects a fixed layout. Never widen a slot in a published layout.
local function layout(keys, limits, defaults, extended, fine, current, localCuts)
    local slots, bits = {}, 0
    for i, key in ipairs(keys) do
        local count = localCuts and island[key] or current and sizes[key] or extended and extra[key] or width(key)
        local scale = fine and Torso.scale[key] or 1
        local limit = fine and limits[key] or Torso.legacy[key] or limits[key]
        if scale > 1 then count = Torso.legacy[key] and 8 or 7 end
        -- Compact profiles have three padding bits before the shared high fields.
        if key == "coatClosure" and not extended then count = count + 3 end
        if key == "coat" then limit = math.min(limit, 128) end
        if not localCuts and (sizes[key] or island[key]) then limit = math.min(limit, 2^count) end
        if extended then assert((limit - 1) * scale < 2^count, key) end
        slots[i] = {key = key, bits = count, mask = 2^count - 1, scale = scale,
            default = (defaults[key] - 1) * scale, limit = limit}
        bits = bits + count
    end
    assert(fine or bits == 549, "Released outfit layout changed")
    local function append(key, base, count, limit)
        slots[#slots+1] = {key = key, bits = count, mask = 2^count - 1, scale = 1, base = base,
            default = 0, limit = limit or 2^count}
        bits = bits + count
    end
    -- Leave both published mask bits before the jewellery. Bit five follows the socks.
    append("mask", Details.base.mask, 2)
    for _, key in ipairs(Details.jewellery) do
        local groups = limits[key] / Details.base[key]
        assert(groups % 1 == 0 and groups >= 2 and groups <= 4, key)
        append(key, Details.base[key], current and 2 or 1, current and groups or 2)
    end
    assert(limits.socks == 8)
    append("socks", Details.base.socks, 1)
    assert(limits.mask <= 32)
    append("mask", 16, 1)
    local maxSize = math.ceil(bits / 6)
    assert(31 + 1 + maxSize <= 136, "Character exceeds state budget")
    return slots, maxSize
end

-- Reuse values 65..128 so every coat on the second page still selects a seven-bit layout.
local function stored(value, slot, localCuts)
    if value > 128 and slot.key == "coat" then return value - (localCuts and 128 or 64) end
    return slot.base and math.floor((value - 1) / slot.base) % slot.limit + 1 or value
end

function Details.new(keys, limits, defaults)
    assert(limits.coat <= 256, "coat")
    local classic, classicSize = layout(keys, limits, defaults, false)
    local larger, largerSize = layout(keys, limits, defaults, true)
    local refined, refinedSize = layout(keys, limits, defaults, true, true)
    local latest, latestSize = layout(keys, limits, defaults, true, true, true)
    local city, citySize = layout(keys, limits, defaults, true, true, true, true)
    local codec = {}

    function codec.write(code, look)
        local base, last, wide, localCuts = #code, 0, false, false
        local slots, prefix, fine, current = classic, compact, false, false
        for i, slot in ipairs(larger) do
            local value = look[slot.key]
            local scale = refined[i].scale
            assert(value and value >= 1 and value <= limits[slot.key] and value * scale % 1 == 0, slot.key)
            if value > (slot.key == "coat" and 192 or latest[i].limit) and not slot.base then localCuts = true end
            value = stored(value, latest[i])
            if value > refined[i].limit then current = true end
            if value > slot.limit or value % 1 ~= 0 then fine = true end
            if value - 1 ~= slot.default then last = i end
            if value > 64 then
                wide = true
                if extra[slot.key] then slots, prefix = larger, expanded end
            end
        end
        if localCuts then slots, prefix, wide = city, klint, true
        elseif current then slots, prefix, wide = latest, collection, true
        elseif fine then slots, prefix, wide = refined, precise, true end
        if not wide and last <= released then
            for i = 1, last do code[base + i] = symbols[look[slots[i].key] - 1] end
            return table.concat(code)
        end
        code[base + 1] = look.coat > 128 and coatPage[prefix] or prefix
        local count, buffer = 0, 0
        for i = 1, last do
            local slot = slots[i]
            local n = bit.bxor((stored(look[slot.key], slot, localCuts) - 1) * slot.scale, slot.default)
            buffer = buffer + bit.lshift(n, count)
            count = count + slot.bits
            while count >= 6 do
                code[#code + 1] = symbols[bit.band(buffer, 63)]
                buffer, count = bit.rshift(buffer, 6), count - 6
            end
        end
        if buffer > 0 then code[#code + 1] = symbols[buffer] end
        while code[#code] == symbols[0] do code[#code] = nil end
        return table.concat(code)
    end

    -- Missing high bits have value zero, which restores the neutral value of each omitted field.
    function codec.read(code, base, look, mask)
        local size = #code - base
        local prefix = code:sub(base + 1, base + 1)
        local highCoat = basePrefix[prefix]
        prefix = highCoat or prefix
        local slots, maxSize = classic, classicSize
        if prefix == klint then
            slots, maxSize = city, citySize
        elseif prefix == collection then
            slots, maxSize = latest, latestSize
        elseif prefix == precise then
            slots, maxSize = refined, refinedSize
        elseif prefix == expanded then
            slots, maxSize = larger, largerSize
        elseif prefix ~= compact then
            if size > released then return false end
            for i = 1, look and #slots or size do
                local slot = slots[i]
                local n = i <= size and symbols.index[code:byte(base + i)] or nil
                if i <= size and (not n or n >= slot.limit or i == size and n == slot.default) then return false end
                if look then look[slot.key] = (n or slot.default) + 1 end
            end
            return true
        end
        if size < 2 or size > maxSize + 1 or code:sub(-1) == symbols[0] then return false end
        local at, buffer, count, needed = base + 2, 0, 0, false
        local extended, fine, current, localCuts = false, false, false, false
        for i, slot in ipairs(slots) do
            while count < slot.bits do
                if at <= #code then
                    local n = symbols.index[code:byte(at)]
                    if not n then return false end
                    buffer = buffer + bit.lshift(n, count)
                    at = at + 1
                end
                count = count + 6
            end
            local n = bit.bxor(bit.band(buffer, slot.mask), slot.default) / slot.scale
            if n > slot.limit - 1 then return false end
            if n >= refined[i].limit then current = true end
            if n >= larger[i].limit or n % 1 ~= 0 then fine = true end
            if n >= 64 and extra[slot.key] then extended = true end
            if n >= 64 or i > released and n * slot.scale ~= slot.default then needed = true end
            if highCoat and slot.key == "coat" then
                if prefix ~= klint and n < 64 then return false end
                n = n + (prefix == klint and 128 or 64)
                if n >= limits.coat then return false end
            elseif slot.key == "mask" then
                mask = mask + n * slot.base
                if mask >= limits.mask then return false end
                n = math.floor(mask / Details.base.mask)
            end
            if not slot.base and n >= (slot.key == "coat" and 192 or latest[i].limit) then localCuts = true end
            if look then look[slot.key] = n + 1 end
            count, buffer = count - slot.bits, bit.rshift(buffer, slot.bits)
        end
        if prefix == klint then return localCuts and buffer == 0 end
        if prefix == collection then return current and buffer == 0 end
        if fine or prefix == precise then return fine and prefix == precise and buffer == 0 end
        return needed and buffer == 0 and extended == (prefix == expanded)
    end

    return codec
end

return Details
