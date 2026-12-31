local bit = require("bit")
local symbols = require("games.linden.symbols")
local Torso = require("games.linden.character.torso")
local BodyHair = require("games.linden.character.body_hair")
local Collection = require("games.linden.character.collection")
local Cosmetics = require("games.linden.character.cosmetics")
local Face = require("games.linden.character.face")
local trims, alterations, layers, fits = Collection.trims, Collection.alterations, Collection.layers, Collection.fits
-- Features that only the spacious page stores, with their widths. Append new ones. Each dye has room for 255 shades.
local late = {}
for _, key in ipairs(Torso.spacious) do late[#late + 1] = {key, 7} end
for _, key in ipairs({"hairDye", "tipDye", "beardDye", "browDye"}) do late[#late + 1] = {key, 8} end
late[#late + 1] = {"eyeStyle", 3}
-- They follow the second half of the makeup palettes. The original facial sliders keep their whole step in the head
-- of the code and store just the sixteenths above it here.
local visage = {}
for _, key in ipairs(Face.fields) do visage[#visage + 1] = {key, 8} end
for _, key in ipairs(Face.refined) do visage[#visage + 1] = {key, 4, steps = Face.scale[key]} end

-- The first four choices remain in the original group symbols. Keep the published jewellery order.
local Details = {
    base = {mask = 4, socks = 4, lipstick = 8, eyeshadow = 8, blush = 4, eyeliner = 4, lashes = 4},
    jewellery = {"neck", "wristL", "wristR", "ringL1", "ringL2", "ringL3",
        "ringL4", "ringL5", "ringR1", "ringR2", "ringR3", "ringR4", "ringR5"},
}
for _, key in ipairs(Details.jewellery) do Details.base[key] = 4 end
Details.longest, Details.late = 384, {}
-- Steps between two whole values of each finely adjustable feature.
Details.scale, Details.refined = {}, {}
for _, source in ipairs({Torso.scale, Face.scale}) do
    for key, steps in pairs(source) do Details.scale[key] = steps end
end
for _, key in ipairs(Face.refined) do Details.refined[key] = true end
for _, group in ipairs({late, visage, Cosmetics.fields}) do
    for _, field in ipairs(group) do
        if not field.steps then Details.late[#Details.late + 1] = field[1] end
    end
end
local collection, precise = symbols[60], symbols[61]
local compact, expanded, released = symbols[63], symbols[62], 70
-- Reserve a second page of each seven-bit coat layout without adding a byte to long profiles.
local klint = symbols[56]
local coatPage = {[klint] = symbols[55], [expanded] = symbols[59], [precise] = symbols[58], [collection] = symbols[57]}
-- The spacious page holds every coat itself and needs no second prefix.
local spacious = symbols[54]
local basePrefix = {}
for prefix, page in pairs(coatPage) do basePrefix[page] = prefix end
local extra = {shoeCut = 8, coat = 7}
-- Two five-bit fields leave room for every new cut within the same 136-symbol envelope.
local island = {bra = 7, briefs = 7, dress = 7, top = 8, bottom = 8, headwear = 7,
                eyewear = 7, belt = 6, skirt = 6, beardCut = 5, vest = 5}
-- Every garment catalogue may grow to 1024 cuts on the spacious page.
local spare = {beardCut = 6}
for _, key in ipairs({"top", "bottom", "shoeCut", "coat", "dress", "bra", "briefs", "headwear", "eyewear", "belt",
                      "skirt", "armwear", "stockings", "swim", "swimTop", "swimBottom", "costume", "vest", "shorts"}) do
    spare[key] = 10
end
local trimBits = 3
-- Only the new material fields are packed this tightly. Keep the published prefix intact.
local alterationBits = {Cloth = 5, Sheer = 3, Cover = 3}
local layerBits = {harness = 10, harnessColor = 7, harnessMetal = 7, harnessFinish = 4}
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
local function layout(keys, limits, defaults, extended, fine, current, own)
    local slots, bits, roomy = {}, 0, own == spare
    local first = #keys - #trims - #BodyHair.fields - #alterations - #layers - #fits - #Details.late
    for i = 1, first do
        local key = keys[i]
        local count = own and own[key] or current and sizes[key] or extended and extra[key] or width(key)
        local scale = fine and Details.scale[key] or 1
        local limit = fine and limits[key] or Torso.legacy[key] or limits[key]
        if scale > 1 then count = Torso.legacy[key] and 8 or 7 end
        -- Compact profiles have three padding bits before the shared high fields.
        if key == "coatClosure" and not extended then count = count + 3 end
        if key == "coat" and not roomy then limit = math.min(limit, 128) end
        if spare[key] then limit = math.min(limit, 2^count) end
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
        local groups = math.min(limits[key], 16) / Details.base[key]
        assert(groups % 1 == 0 and groups >= 2 and groups <= 4, key)
        append(key, Details.base[key], current and 2 or 1, current and groups or 2)
    end
    assert(limits.socks == 8)
    append("socks", Details.base.socks, 1)
    assert(limits.mask <= 32)
    append("mask", 16, 1)
    -- Published pages carry empty slots here, which keeps them byte-identical.
    for i, key in ipairs(trims) do
        assert(keys[first + i] == key and limits[key] <= 2^trimBits)
        append(key, 1, roomy and trimBits or 0, roomy and limits[key] or 1)
    end
    assert(limits.neck <= 64)
    append("neck", 16, roomy and 2 or 0)
    -- New defaults are encoded as zero, so they cost nothing in existing profiles.
    local index = first + #trims
    local function extend(key, count)
        index = index + 1
        assert(keys[index] == key and limits[key] <= 2^count, key)
        append(key, 1, roomy and count or 0, roomy and limits[key] or 1)
    end
    for _, key in ipairs(BodyHair.fields) do extend(key, BodyHair.bits[key]) end
    for _, key in ipairs(alterations) do extend(key, alterationBits[key:sub(-5)]) end
    for _, key in ipairs(layers) do extend(key, layerBits[key]) end
    for _, key in ipairs(fits) do extend(key, trimBits) end
    local function settle(field)
        local key, count, steps = field[1], roomy and field[2] or 0, field.steps
        local neutral = steps and 1 or defaults[key]
        local scale = roomy and not steps and Details.scale[key] or 1
        -- The smoky eyes were published with three bits. Later techniques add theirs in Cosmetics.higher.
        local base = key == "eyeStyle" and 1 or nil
        local limit = roomy and (steps or base and 2^count or limits[key]) or neutral
        assert(not roomy or (limit - 1) * scale < 2^count, key)
        slots[#slots + 1] = {
            key = key, bits = count, mask = 2^count - 1, scale = scale, default = (neutral - 1) * scale,
            limit = limit, neutral = neutral, steps = steps, base = base, spacious = true,
        }
        bits = bits + count
    end
    for _, field in ipairs(late) do settle(field) end
    for _, key in ipairs({"lipstick", "eyeshadow"}) do
        assert(limits[key] == 2 * Details.base[key])
        append(key, Details.base[key], roomy and 1 or 0, roomy and 2 or 1)
    end
    for _, field in ipairs(visage) do settle(field) end
    -- Later styles of the make-up follow the finer face.
    for _, slot in ipairs(Cosmetics.higher) do
        local key, base, count = unpack(slot)
        local pages = limits[key] / base
        assert(pages % 1 == 0 and pages <= 2^count, key)
        append(key, base, roomy and count or 0, roomy and pages or 1)
    end
    for _, field in ipairs(Cosmetics.fields) do settle(field) end
    -- What a slot restores when its bits are missing.
    for _, slot in ipairs(slots) do slot.rest = slot.steps and 0 or slot.default / slot.scale + 1 end
    local maxSize = math.ceil(bits / 6)
    assert(31 + 1 + maxSize <= Details.longest, "Character exceeds state budget")
    return slots, maxSize
end

-- Reuse values 65..128 so every coat on the second page still selects a seven-bit layout.
local function stored(value, slot, localCuts, grown)
    if value > 128 and slot.key == "coat" and not grown then return value - (localCuts and 128 or 64) end
    return slot.base and math.floor((value - 1) / slot.base) % slot.limit + 1 or value
end

-- A fraction counts the steps above the whole value. All other slots hold the value itself.
local function chosen(look, slot, limits)
    local value, scale = look[slot.key], slot.steps or Details.scale[slot.key] or 1
    assert(value and value >= 1 and value <= limits[slot.key] and value * scale % 1 == 0, slot.key)
    return slot.steps and value % 1 * scale + 1 or value
end

function Details.new(keys, limits, defaults)
    assert(limits.coat <= 1024, "coat")
    local classic, classicSize = layout(keys, limits, defaults, false)
    local larger, largerSize = layout(keys, limits, defaults, true)
    local refined, refinedSize = layout(keys, limits, defaults, true, true)
    local latest, latestSize = layout(keys, limits, defaults, true, true, true)
    local city, citySize = layout(keys, limits, defaults, true, true, true, island)
    local open, openSize = layout(keys, limits, defaults, true, true, true, spare)
    local codec = {}

    local coatSlot
    for i, slot in ipairs(larger) do
        if slot.key == "coat" then coatSlot = i end
    end

    -- Only choices beyond the last published page select the spacious one.
    local function beyond(value, i)
        if open[i].spacious then return value ~= open[i].neutral end
        return value > (open[i].key == "coat" and 256 or city[i].limit)
    end

    -- Values that need neither a symbol nor a prefix. Most fields of a look rest there.
    local resting = {}

    function codec.write(code, look)
        local base, last, wide, localCuts = #code, 0, false, false
        local slots, prefix, fine, current, grown = classic, compact, false, false, false
        for i, slot in ipairs(larger) do
            if look[slot.key] ~= resting[i] then
                local value = chosen(look, slot, limits)
                local own = stored(value, open[i], true, true)
                if beyond(own, i) then grown = true end
                if own - 1 ~= slot.default then last = i end
                if value > (slot.key == "coat" and 192 or latest[i].limit) and not slot.base then localCuts = true end
                value = stored(value, latest[i])
                if value > refined[i].limit then current = true end
                if value > slot.limit or value % 1 ~= 0 then fine = true end
                if value > 64 then
                    wide = true
                    if extra[slot.key] then slots, prefix = larger, expanded end
                end
            end
        end
        if grown then slots, prefix, wide = open, spacious, true
        elseif localCuts then slots, prefix, wide = city, klint, true
        elseif current then slots, prefix, wide = latest, collection, true
        elseif fine then slots, prefix, wide = refined, precise, true end
        if not wide and last <= released then
            for i = 1, last do code[base + i] = symbols[chosen(look, slots[i], limits) - 1] end
            return table.concat(code)
        end
        code[base + 1] = look.coat > 128 and coatPage[prefix] or prefix
        local count, buffer = 0, 0
        for i = 1, last do
            local slot = slots[i]
            if look[slot.key] ~= resting[i] then
                local value = stored(chosen(look, slot, limits), slot, localCuts, grown)
                buffer = buffer + bit.lshift(bit.bxor((value - 1) * slot.scale, slot.default), count)
            end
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

    -- An empty code proves that no resting value needs a symbol, so writing may skip them all.
    local plain = {}
    for _, slot in ipairs(larger) do plain[slot.key] = defaults[slot.key] or 1 end
    assert(codec.write({}, plain) == "", "A neutral look needs a symbol")
    for i, slot in ipairs(larger) do resting[i] = plain[slot.key] end

    -- Restore the fields behind the last symbol. Three of them gather their value from several slots.
    local function restore(look, slots, first, mask, neck, style)
        for i = first, #slots do look[slots[i].key] = slots[i].rest end
        look.mask, look.neck = math.floor(mask / Details.base.mask) + 1, neck / Details.base.neck + 1
        look.eyeStyle = style + 1
    end

    -- Missing high bits have value zero, which restores the neutral value of each omitted field.
    function codec.read(code, base, look, mask)
        local size = #code - base
        local prefix = code:sub(base + 1, base + 1)
        local highCoat = basePrefix[prefix]
        prefix = highCoat or prefix
        local slots, maxSize = classic, classicSize
        if prefix == spacious then
            slots, maxSize = open, openSize
        elseif prefix == klint then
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
                if look then look[slot.key] = (n or slot.default) + (slot.steps and 0 or 1) end
            end
            return true
        end
        if size < 2 or size > maxSize + 1 or code:sub(-1) == symbols[0] then return false end
        local at, buffer, count, needed = base + 2, 0, 0, false
        local extended, fine, current, localCuts, grown, neck, style = false, false, false, false, false, 0, 0
        for i, slot in ipairs(slots) do
            -- A coat of the second page has to be checked before the rest may be skipped.
            if at > #code and buffer == 0 and i > coatSlot then
                if look then restore(look, slots, i, mask, neck, style) end
                break
            end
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
            if beyond(n + 1, i) then grown = true end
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
            elseif slot.key == "neck" then
                neck = neck + n * slot.base
                if neck >= limits.neck then return false end
                n = neck / Details.base.neck
            elseif slot.key == "eyeStyle" then
                style = style + n * slot.base
                n = style
            end
            if not slot.base and n >= (slot.key == "coat" and 192 or latest[i].limit) then localCuts = true end
            if look then look[slot.key] = slot.steps and n / slot.steps or n + 1 end
            count, buffer = count - slot.bits, bit.rshift(buffer, slot.bits)
        end
        if prefix == spacious then return grown and buffer == 0 end
        if prefix == klint then return localCuts and buffer == 0 end
        if prefix == collection then return current and buffer == 0 end
        if fine or prefix == precise then return fine and prefix == precise and buffer == 0 end
        return needed and buffer == 0 and extended == (prefix == expanded)
    end

    return codec
end

return Details
