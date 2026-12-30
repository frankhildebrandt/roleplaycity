local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")

-- Captured with the released codec, including the last seven-bit value in a 128-entry catalogue.
local fixtures = {
    {"C002070VVVVVVOOOOOJ000000000033022222000000000000000000_", 64},
    {"C002070VVVVVVOOOOOJ0000000000-000000000000000000000000s1", 119},
    {"C002070VVVVVVOOOOOJ0000000000-000000000000000000000000_1", 128},
    {"C002070VVVVVVOOOOOJ0000000000z08000000000000000000000000000mV0000000000000000000000000000000000000000000000000000000000000000001", 128},
    {"C0t2070VVVVVVOOOOOJ00m0000300xy080000000000000000000002100000_100000000000000000000000000000000000000000000000000000010000000000m0000S", 128},
}

local function released(code, coat)
    local look = Look.decode(code)
    assert(look.coat == coat and Look.encode(look) == code)
    local owned = Holdings.initial(code)
    assert(Holdings.valid(owned))
    assert(Holdings.has(owned, "coat", coat) and Holdings.same(Holdings.add(owned, look), owned))
    return owned
end

local inventory
for _, item in ipairs(fixtures) do inventory = released(unpack(item)) end

-- A page prefix must select a layout with the seventh bit set in the coat slot.
local plain = Look.encode(Look.neutral())
local layouts = {
    {29, "x", "-", "shoeCut"}, {30, "w", "z", "bust"}, {31, "v", "y", "ringR5"},
}
for _, layout in ipairs(layouts) do
    local marker, key = layout[2], layout[4]
    local low = Look.neutral()
    low.coat, low[key] = 64, Look.limits[key]
    assert(not Look.valid(plain .. marker) and not Look.valid(plain .. marker .. "1"))
    assert(not Look.valid(plain .. marker .. Look.encode(low):sub(31)))
end

local published, hair = Look.limits.coat, Look.limits.hair
for cut = published + 1, 192 do
    local look = Look.neutral()
    look.coat = cut - 64
    local code = plain .. "x" .. Look.encode(look):sub(31)
    assert(not Look.valid(code))
    look.coat = cut
    assert(not pcall(Look.encode, look))
end

-- Exercise the reserved range without adding future labels to the public catalogue.
Look.limits.coat, Look.limits.hair = 192, 138
local releasedSizes = {dress = 58, bra = 27, briefs = 41, skirt = 24, belt = 32, top = 97, bottom = 96,
             headwear = 49, eyewear = 51, shoeCut = 256, neck = 16, bustGap = 3, hairDye = 1}
for _, key in ipairs(require("games.linden.character.collection").fits) do releasedSizes[key] = 1 end
for _, key in ipairs(require("games.linden.character.collection").trims) do releasedSizes[key] = 1 end
for _, key in ipairs(require("games.linden.character.materials").fields) do releasedSizes[key] = 1 end
for _, key in ipairs(require("games.linden.character.collection").layers) do releasedSizes[key] = 1 end
for _, key in ipairs(require("games.linden.character.body_hair").fields) do releasedSizes[key] = 1 end
for key, neutral in pairs(require("games.linden.character.face").neutral) do releasedSizes[key] = neutral end
for _, key in ipairs({"hairDye", "tipDye", "beardDye", "browDye", "eyeStyle"}) do releasedSizes[key] = 1 end
for _, field in ipairs(require("games.linden.character.cosmetics").fields) do releasedSizes[field[1]] = 1 end
for key, size in pairs({lipstick = 8, eyeshadow = 8, blush = 4, eyeliner = 4, lashes = 4}) do releasedSizes[key] = size end
local all = inventory
for cut = 129, 192 do
    local look = Look.neutral()
    look.coat = cut
    local purchase = Look.decode(fixtures[#fixtures][1])
    purchase.coat = cut
    local owned = Holdings.add(inventory, purchase)
    all = Holdings.add(all, purchase)
    assert(#owned == #inventory + 1 and Holdings.valid(owned))
    for n = 1, 192 do
        assert(Holdings.has(owned, "coat", n) == (n == 1 or n == 128 or n == cut))
    end
    assert(Holdings.has(owned, "ringR5", 12) and not Holdings.has(inventory, "coat", cut))
    for _, layout in ipairs(layouts) do
        local base, marker, old = unpack(layout)
        if base == 30 then look.hair, look.bust, look.coatClosure = 71, 8.0625, 2 end
        if base == 31 then
            for _, key in ipairs(Look.fields) do look[key] = releasedSizes[key] or Look.limits[key] end
            look.coat = cut
        end
        local code = Look.encode(look)
        assert(#code <= 136 and code:sub(base + 1, base + 1) == marker)
        assert(not Look.valid(code .. string.rep("1", 137 - #code)))
        assert(Look.valid(code) and not Look.valid(code .. "0") and not Look.valid(code .. "!"))
        local copy = Look.decode(code)
        for key, value in pairs(look) do assert(copy[key] == value, key) end
        copy.coat = cut - 64
        assert(Look.encode(copy) == code:sub(1, base) .. old .. code:sub(base + 2))
    end
end
assert(#all == #inventory + 64 and Holdings.valid(all))
assert(Holdings.same(Holdings.add(all, Look.decode(fixtures[#fixtures][1])), all))
Look.limits.coat, Look.limits.hair = published, hair
print("PASS Nordsteg profiles | released bytes, 64 additional coats, three layouts within 136 symbols")
