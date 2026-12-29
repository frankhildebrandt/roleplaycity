local bit = require("bit")
local symbols = require("games.linden.symbols")
local bit = require("bit")
local symbols = require("games.linden.symbols")
local Torso = require("games.linden.character.torso")
-- Preserve the first four values in the original group symbols. High bits are append-only.
local high = {"mask"}
local Details = {base = {}}
for _, key in ipairs(high) do Details.base[key] = 4 end
local precise = symbols[61]
local compact, expanded, released = symbols[63], symbols[62], 70
local extra = {shoeCut = 8, coat = 7}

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

-- Each reserved prefix selects a fixed layout. The first two keep all integer profiles byte-compatible.
local function layout(keys, limits, defaults, extended, fine)
    local slots, bits = {}, 0
    for i, key in ipairs(keys) do
        local count = extended and extra[key] or width(key)
        local scale = fine and Torso.scale[key] or 1
        local limit = fine and limits[key] or Torso.legacy[key] or limits[key]
        if scale > 1 then count = Torso.legacy[key] and 8 or 7 end
        -- Compact profiles have three padding bits before the shared high fields.
        if key == "coatClosure" and not extended then count = count + 3 end
        if extended then assert((limit - 1) * scale < 2^count, key) end
        slots[i] = {key = key, bits = count, mask = 2^count - 1, scale = scale,
            default = (defaults[key] - 1) * scale, limit = limit}
        bits = bits + count
    end
    assert(fine or bits == 549, "Released outfit layout changed")
    for _, key in ipairs(high) do
        local count = key == "mask" and 2 or 1
        local base = Details.base[key]
        local limit = 2^count
        assert(limits[key] == base * limit, key)
        slots[#slots+1] = {key = key, bits = count, mask = limit - 1, scale = 1, base = base, default = 0, limit = limit}
        bits = bits + count
    end
    local maxSize = math.ceil(bits / 6)
    assert(31 + 1 + maxSize <= 136, "Character exceeds state budget")
    return slots, maxSize
end

local function stored(value, slot)
    return slot.base and math.ceil(value / slot.base) or value
end

function Details.new(keys, limits, defaults)
    local classic, classicSize = layout(keys, limits, defaults, false)
    local larger, largerSize = layout(keys, limits, defaults, true)
    local refined, refinedSize = layout(keys, limits, defaults, true, true)
    local codec = {}

    function codec.write(code, look)
        local base, last, wide = #code, 0, false
        local slots, prefix, fine = classic, compact, false
        for i, slot in ipairs(larger) do
            local value = look[slot.key]
            local scale = refined[i].scale
            assert(value and value >= 1 and value <= limits[slot.key] and value * scale % 1 == 0, slot.key)
            value = stored(value, slot)
            if value > slot.limit or value % 1 ~= 0 then fine = true end
            if value - 1 ~= slot.default then last = i end
            if value > 64 then
                wide = true
                if extra[slot.key] then slots, prefix = larger, expanded end
            end
        end
        if fine then slots, prefix, wide = refined, precise, true end
        if not wide and last <= released then
            for i = 1, last do code[base + i] = symbols[look[slots[i].key] - 1] end
            return table.concat(code)
        end
        code[base + 1] = prefix
        local count, buffer = 0, 0
        for i = 1, last do
            local slot = slots[i]
            local n = bit.bxor((stored(look[slot.key], slot) - 1) * slot.scale, slot.default)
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
    function codec.read(code, base, look)
        local size = #code - base
        local prefix = code:sub(base + 1, base + 1)
        local slots, maxSize = classic, classicSize
        if prefix == precise then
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
        local extended, fine = false, false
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
            if n >= larger[i].limit or n % 1 ~= 0 then fine = true end
            if n >= 64 and extra[slot.key] then extended = true end
            if n >= 64 or i > released and n * slot.scale ~= slot.default then needed = true end
            if look then look[slot.key] = n + 1 end
            count, buffer = count - slot.bits, bit.rshift(buffer, slot.bits)
        end
        if fine or prefix == precise then return fine and prefix == precise and buffer == 0 end
        return needed and buffer == 0 and extended == (prefix == expanded)
    end

    return codec
end

return Details
local compact, expanded, released = symbols[63], symbols[62], 70
local extra = {shoeCut = 8, coat = 7}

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

-- Each reserved prefix selects a fixed layout. The first two keep all integer profiles byte-compatible.
local function layout(keys, limits, defaults, extended, fine)
    local slots, bits = {}, 0
    for _, key in ipairs(keys) do
        local count = extended and extra[key] or width(key)
local bit = require("bit")
local symbols = require("games.linden.symbols")
local Torso = require("games.linden.character.torso")
-- Preserve the first four values in the original group symbols. High bits are append-only.
local high = {"mask"}
local Details = {base = {}}
for _, key in ipairs(high) do Details.base[key] = 4 end
local precise = symbols[61]
local compact, expanded, released = symbols[63], symbols[62], 70
local extra = {shoeCut = 8, coat = 7}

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

-- Each reserved prefix selects a fixed layout. The first two keep all integer profiles byte-compatible.
local function layout(keys, limits, defaults, extended, fine)
    local slots, bits = {}, 0
    for i, key in ipairs(keys) do
        local count = extended and extra[key] or width(key)
        local scale = fine and Torso.scale[key] or 1
        local limit = fine and limits[key] or Torso.legacy[key] or limits[key]
        if scale > 1 then count = Torso.legacy[key] and 8 or 7 end
        -- Compact profiles have three padding bits before the shared high fields.
        if key == "coatClosure" and not extended then count = count + 3 end
        if extended then assert((limit - 1) * scale < 2^count, key) end
        slots[i] = {key = key, bits = count, mask = 2^count - 1, scale = scale,
            default = (defaults[key] - 1) * scale, limit = limit}
        bits = bits + count
    end
    assert(fine or bits == 549, "Released outfit layout changed")
    for _, key in ipairs(high) do
        local count = key == "mask" and 2 or 1
        local base = Details.base[key]
        local limit = 2^count
        assert(limits[key] == base * limit, key)
        slots[#slots+1] = {key = key, bits = count, mask = limit - 1, scale = 1, base = base, default = 0, limit = limit}
        bits = bits + count
    end
    local maxSize = math.ceil(bits / 6)
    assert(31 + 1 + maxSize <= 136, "Character exceeds state budget")
    return slots, maxSize
end

local function stored(value, slot)
    return slot.base and math.ceil(value / slot.base) or value
end

function Details.new(keys, limits, defaults)
    local classic, classicSize = layout(keys, limits, defaults, false)
    local larger, largerSize = layout(keys, limits, defaults, true)
    local refined, refinedSize = layout(keys, limits, defaults, true, true)
    local codec = {}

    function codec.write(code, look)
        local base, last, wide = #code, 0, false
        local slots, prefix, fine = classic, compact, false
        for i, slot in ipairs(larger) do
            local value = look[slot.key]
            local scale = refined[i].scale
            assert(value and value >= 1 and value <= limits[slot.key] and value * scale % 1 == 0, slot.key)
            value = stored(value, slot)
            if value > slot.limit or value % 1 ~= 0 then fine = true end
            if value - 1 ~= slot.default then last = i end
            if value > 64 then
                wide = true
                if extra[slot.key] then slots, prefix = larger, expanded end
            end
        end
        if fine then slots, prefix, wide = refined, precise, true end
        if not wide and last <= released then
            for i = 1, last do code[base + i] = symbols[look[slots[i].key] - 1] end
            return table.concat(code)
        end
        code[base + 1] = prefix
        local count, buffer = 0, 0
        for i = 1, last do
            local slot = slots[i]
            local n = bit.bxor((stored(look[slot.key], slot) - 1) * slot.scale, slot.default)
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
    function codec.read(code, base, look)
        local size = #code - base
        local prefix = code:sub(base + 1, base + 1)
        local slots, maxSize = classic, classicSize
        if prefix == precise then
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
        local extended, fine = false, false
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
            if n >= larger[i].limit or n % 1 ~= 0 then fine = true end
            if n >= 64 and extra[slot.key] then extended = true end
            if n >= 64 or i > released and n * slot.scale ~= slot.default then needed = true end
            if look then look[slot.key] = n + 1 end
            count, buffer = count - slot.bits, bit.rshift(buffer, slot.bits)
        end
        if fine or prefix == precise then return fine and prefix == precise and buffer == 0 end
        return needed and buffer == 0 and extended == (prefix == expanded)
    end

    return codec
end

return Details
        bits = bits + count
        if key == "coatClosure" then
            -- Only the high two bits follow the released detail block, even as later fields are added.
            assert(bits == 549 and limits.mask == Details.base.mask * 4)
            slots[#slots+1] = {key = "mask", bits = 2, mask = 3, default = 0, limit = 4, base = Details.base.mask}
            bits = bits + 2
        end
    end
    local maxSize = math.ceil(bits / 6)
    assert(31 + 1 + maxSize <= 136, "Character exceeds state budget")
    return slots, maxSize
end

local function choice(look, slot)
    local value = look[slot.key]
    return slot.base and math.ceil(value / slot.base) or value
end

function Details.new(keys, limits, defaults)
    local classic, classicSize = layout(keys, limits, defaults, false)
    local larger, largerSize = layout(keys, limits, defaults, true)
    local refined, refinedSize = layout(keys, limits, defaults, true, true)
    local codec = {}

    function codec.write(code, look)
        local base, last, wide = #code, 0, false
        local slots, prefix, fine = classic, compact, false
        for i, slot in ipairs(larger) do
local bit = require("bit")
local symbols = require("games.linden.symbols")
local Torso = require("games.linden.character.torso")
-- Preserve the first four values in the original group symbols. High bits are append-only.
local high = {"mask"}
local Details = {base = {}}
for _, key in ipairs(high) do Details.base[key] = 4 end
local precise = symbols[61]
local compact, expanded, released = symbols[63], symbols[62], 70
local extra = {shoeCut = 8, coat = 7}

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

-- Each reserved prefix selects a fixed layout. The first two keep all integer profiles byte-compatible.
local function layout(keys, limits, defaults, extended, fine)
    local slots, bits = {}, 0
    for i, key in ipairs(keys) do
        local count = extended and extra[key] or width(key)
        local scale = fine and Torso.scale[key] or 1
        local limit = fine and limits[key] or Torso.legacy[key] or limits[key]
        if scale > 1 then count = Torso.legacy[key] and 8 or 7 end
        -- Compact profiles have three padding bits before the shared high fields.
        if key == "coatClosure" and not extended then count = count + 3 end
        if extended then assert((limit - 1) * scale < 2^count, key) end
        slots[i] = {key = key, bits = count, mask = 2^count - 1, scale = scale,
            default = (defaults[key] - 1) * scale, limit = limit}
        bits = bits + count
    end
    assert(fine or bits == 549, "Released outfit layout changed")
    for _, key in ipairs(high) do
        local count = key == "mask" and 2 or 1
        local base = Details.base[key]
        local limit = 2^count
        assert(limits[key] == base * limit, key)
        slots[#slots+1] = {key = key, bits = count, mask = limit - 1, scale = 1, base = base, default = 0, limit = limit}
        bits = bits + count
    end
    local maxSize = math.ceil(bits / 6)
    assert(31 + 1 + maxSize <= 136, "Character exceeds state budget")
    return slots, maxSize
end

local function stored(value, slot)
    return slot.base and math.ceil(value / slot.base) or value
end

function Details.new(keys, limits, defaults)
    local classic, classicSize = layout(keys, limits, defaults, false)
    local larger, largerSize = layout(keys, limits, defaults, true)
    local refined, refinedSize = layout(keys, limits, defaults, true, true)
    local codec = {}

    function codec.write(code, look)
        local base, last, wide = #code, 0, false
        local slots, prefix, fine = classic, compact, false
        for i, slot in ipairs(larger) do
            local value = look[slot.key]
            local scale = refined[i].scale
            assert(value and value >= 1 and value <= limits[slot.key] and value * scale % 1 == 0, slot.key)
            value = stored(value, slot)
            if value > slot.limit or value % 1 ~= 0 then fine = true end
            if value - 1 ~= slot.default then last = i end
            if value > 64 then
                wide = true
                if extra[slot.key] then slots, prefix = larger, expanded end
            end
        end
        if fine then slots, prefix, wide = refined, precise, true end
        if not wide and last <= released then
            for i = 1, last do code[base + i] = symbols[look[slots[i].key] - 1] end
            return table.concat(code)
        end
        code[base + 1] = prefix
        local count, buffer = 0, 0
        for i = 1, last do
            local slot = slots[i]
            local n = bit.bxor((stored(look[slot.key], slot) - 1) * slot.scale, slot.default)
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
    function codec.read(code, base, look)
        local size = #code - base
        local prefix = code:sub(base + 1, base + 1)
        local slots, maxSize = classic, classicSize
        if prefix == precise then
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
        local extended, fine = false, false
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
            if n >= larger[i].limit or n % 1 ~= 0 then fine = true end
            if n >= 64 and extra[slot.key] then extended = true end
            if n >= 64 or i > released and n * slot.scale ~= slot.default then needed = true end
            if look then look[slot.key] = n + 1 end
            count, buffer = count - slot.bits, bit.rshift(buffer, slot.bits)
        end
        if fine or prefix == precise then return fine and prefix == precise and buffer == 0 end
        return needed and buffer == 0 and extended == (prefix == expanded)
    end

    return codec
end

return Details
            if value - 1 ~= slot.default then last = i end
            if value > 64 then
                wide = true
                if extra[slot.key] then slots, prefix = larger, expanded end
            end
        end
        if fine then slots, prefix, wide = refined, precise, true end
        if not wide and last <= released then
            for i = 1, last do code[base + i] = symbols[look[slots[i].key] - 1] end
            return table.concat(code)
        end
        code[base + 1] = prefix
        local count, buffer = 0, 0
        for i = 1, last do
            local slot = slots[i]
local bit = require("bit")
local symbols = require("games.linden.symbols")
local Torso = require("games.linden.character.torso")
-- Preserve the first four values in the original group symbols. High bits are append-only.
local high = {"mask"}
local Details = {base = {}}
for _, key in ipairs(high) do Details.base[key] = 4 end
local precise = symbols[61]
local compact, expanded, released = symbols[63], symbols[62], 70
local extra = {shoeCut = 8, coat = 7}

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

-- Each reserved prefix selects a fixed layout. The first two keep all integer profiles byte-compatible.
local function layout(keys, limits, defaults, extended, fine)
    local slots, bits = {}, 0
    for i, key in ipairs(keys) do
        local count = extended and extra[key] or width(key)
        local scale = fine and Torso.scale[key] or 1
        local limit = fine and limits[key] or Torso.legacy[key] or limits[key]
        if scale > 1 then count = Torso.legacy[key] and 8 or 7 end
        -- Compact profiles have three padding bits before the shared high fields.
        if key == "coatClosure" and not extended then count = count + 3 end
        if extended then assert((limit - 1) * scale < 2^count, key) end
        slots[i] = {key = key, bits = count, mask = 2^count - 1, scale = scale,
            default = (defaults[key] - 1) * scale, limit = limit}
        bits = bits + count
    end
    assert(fine or bits == 549, "Released outfit layout changed")
    for _, key in ipairs(high) do
        local count = key == "mask" and 2 or 1
        local base = Details.base[key]
        local limit = 2^count
        assert(limits[key] == base * limit, key)
        slots[#slots+1] = {key = key, bits = count, mask = limit - 1, scale = 1, base = base, default = 0, limit = limit}
        bits = bits + count
    end
    local maxSize = math.ceil(bits / 6)
    assert(31 + 1 + maxSize <= 136, "Character exceeds state budget")
    return slots, maxSize
end

local function stored(value, slot)
    return slot.base and math.ceil(value / slot.base) or value
end

function Details.new(keys, limits, defaults)
    local classic, classicSize = layout(keys, limits, defaults, false)
    local larger, largerSize = layout(keys, limits, defaults, true)
    local refined, refinedSize = layout(keys, limits, defaults, true, true)
    local codec = {}

    function codec.write(code, look)
        local base, last, wide = #code, 0, false
        local slots, prefix, fine = classic, compact, false
        for i, slot in ipairs(larger) do
            local value = look[slot.key]
            local scale = refined[i].scale
            assert(value and value >= 1 and value <= limits[slot.key] and value * scale % 1 == 0, slot.key)
            value = stored(value, slot)
            if value > slot.limit or value % 1 ~= 0 then fine = true end
            if value - 1 ~= slot.default then last = i end
            if value > 64 then
                wide = true
                if extra[slot.key] then slots, prefix = larger, expanded end
            end
        end
        if fine then slots, prefix, wide = refined, precise, true end
        if not wide and last <= released then
            for i = 1, last do code[base + i] = symbols[look[slots[i].key] - 1] end
            return table.concat(code)
        end
        code[base + 1] = prefix
        local count, buffer = 0, 0
        for i = 1, last do
            local slot = slots[i]
            local n = bit.bxor((stored(look[slot.key], slot) - 1) * slot.scale, slot.default)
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
    function codec.read(code, base, look)
        local size = #code - base
        local prefix = code:sub(base + 1, base + 1)
        local slots, maxSize = classic, classicSize
        if prefix == precise then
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
        local extended, fine = false, false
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
            if n >= larger[i].limit or n % 1 ~= 0 then fine = true end
            if n >= 64 and extra[slot.key] then extended = true end
            if n >= 64 or i > released and n * slot.scale ~= slot.default then needed = true end
            if look then look[slot.key] = n + 1 end
            count, buffer = count - slot.bits, bit.rshift(buffer, slot.bits)
        end
        if fine or prefix == precise then return fine and prefix == precise and buffer == 0 end
        return needed and buffer == 0 and extended == (prefix == expanded)
    end

    return codec
end

return Details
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
    function codec.read(code, base, look)
        local size = #code - base
        local prefix = code:sub(base + 1, base + 1)
        local slots, maxSize = classic, classicSize
        if prefix == precise then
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
        local extended, fine = false, false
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
            if n >= larger[i].limit or n % 1 ~= 0 then fine = true end
            if n >= 64 and extra[slot.key] then extended = true end
            if n >= 64 or i > released and n * slot.scale ~= slot.default then needed = true end
            if look then look[slot.key] = n + 1 end
            count, buffer = count - slot.bits, bit.rshift(buffer, slot.bits)
        end
        if fine or prefix == precise then return fine and prefix == precise and buffer == 0 end
        return needed and buffer == 0 and extended == (prefix == expanded)
    end

    return codec
end

return Details
