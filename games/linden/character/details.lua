local bit = require("bit")
local symbols = require("games.linden.symbols")
local Details = {}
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

-- Each escape selects a fixed layout. Neither can occur as the first chest value.
local function layout(keys, limits, defaults, extended)
    local slots, bits = {}, 0
    for i, key in ipairs(keys) do
        local count = extended and extra[key] or width(key)
        if extended then assert(limits[key] <= 2^count, key) end
        slots[i] = {key = key, bits = count, mask = 2^count - 1, default = defaults[key] - 1, limit = limits[key]}
        bits = bits + count
    end
    local maxSize = math.ceil(bits / 6)
    assert(31 + 1 + maxSize <= 127, "Character exceeds state budget")
    return slots, maxSize
end

function Details.new(keys, limits, defaults)
    local classic, classicSize = layout(keys, limits, defaults, false)
    local larger, largerSize = layout(keys, limits, defaults, true)
    local codec = {}

    function codec.write(code, look)
        local base, last, wide = #code, 0, false
        local slots, prefix = classic, compact
        for i, slot in ipairs(larger) do
            local value = look[slot.key]
            assert(value and value >= 1 and value <= slot.limit and value % 1 == 0, slot.key)
            if value - 1 ~= slot.default then last = i end
            if value > 64 then
                wide = true
                if extra[slot.key] then slots, prefix = larger, expanded end
            end
        end
        if not wide and last <= released then
            for i = 1, last do code[base + i] = symbols[look[slots[i].key] - 1] end
            return table.concat(code)
        end
        code[base + 1] = prefix
        local count, buffer = 0, 0
        for i = 1, last do
            local slot = slots[i]
            local n = bit.bxor(look[slot.key] - 1, slot.default)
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
        if prefix == expanded then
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
        local extended = false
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
            local n = bit.bxor(bit.band(buffer, slot.mask), slot.default)
            if n >= slot.limit then return false end
            if n >= 64 and extra[slot.key] then extended = true end
            if n >= 64 or i > released and n ~= slot.default then needed = true end
            if look then look[slot.key] = n + 1 end
            count, buffer = count - slot.bits, bit.rshift(buffer, slot.bits)
        end
        return needed and buffer == 0 and extended == (prefix == expanded)
    end

    return codec
end

return Details
