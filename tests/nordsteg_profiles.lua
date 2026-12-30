local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")

-- Captured with the released codec, including the last seven-bit value in a 128-entry catalogue.
local fixtures = {
    {"C002070VVVVVVOOOOOJ000000000033022222000000000000000000_", 64, 343, 352310988},
    {"C002070VVVVVVOOOOOJ0000000000-000000000000000000000000s1", 119, 2047, 625374749},
    {"C002070VVVVVVOOOOOJ0000000000-000000000000000000000000_1", 128, 2045, 593563338},
    {"C002070VVVVVVOOOOOJ0000000000z08000000000000000000000000000mV0000000000000000000000000000000000000000000000000000000000000000001", 128, 2045, 593563338},
    {"C0t2070VVVVVVOOOOOJ00m0000300xy080000000000000000000002100000_100000000000000000000000000000000000000000000000000000010000000000m0000S", 128, 2172, 1896889004},
}

local function released(code, coat, length, checksum)
    local look = Look.decode(code)
    assert(look.coat == coat and Look.encode(look) == code)
    local owned, hash = Ownership.initial(code), 0
    for i = 1, #owned do hash = (hash * 131 + owned:byte(i)) % 2147483647 end
    assert(#owned == length and hash == checksum and Ownership.valid(owned))
    assert(Ownership.has(owned, "coat", coat) and Ownership.add(owned, look) == owned)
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

-- Bits 129..192 count backwards through sixteen new digits after all published jewellery.
local function acquired(cut)
    local digit = ("%x"):format(2^((cut - 129) % 4))
    return inventory .. string.rep("0", math.floor((192 - cut) / 4)) .. digit
end

local published, hair = Look.limits.coat, Look.limits.hair
for cut = published + 1, 192 do
    local look = Look.neutral()
    look.coat = cut - 64
    local code = plain .. "x" .. Look.encode(look):sub(31)
    assert(not Look.valid(code) and not Ownership.valid(acquired(cut)))
    look.coat = cut
    assert(not pcall(Look.encode, look))
end

-- Exercise the reserved range without adding future labels to the public catalogue.
Look.limits.coat, Look.limits.hair = 192, 138
local releasedSizes = {dress = 58, bra = 27, briefs = 41, skirt = 24, belt = 32, top = 97, bottom = 96,
             headwear = 49, eyewear = 51, shoeCut = 256, neck = 16, bustGap = 3}
local Collection = require("games.linden.character.collection")
for _, key in ipairs(Collection.trims) do releasedSizes[key] = 1 end
for _, key in ipairs(Collection.fits) do releasedSizes[key] = 1 end
for _, key in ipairs({"hairDye", "tipDye", "beardDye", "browDye", "eyeStyle"}) do releasedSizes[key] = 1 end
releasedSizes.lipstick, releasedSizes.eyeshadow = 8, 8
local all = inventory
for cut = 129, 192 do
    local look = Look.neutral()
    look.coat = cut
    local purchase = Look.decode(fixtures[#fixtures][1])
    purchase.coat = cut
    local owned = Ownership.add(inventory, purchase)
    all = Ownership.add(all, purchase)
    assert(owned == acquired(cut) and Ownership.valid(owned))
    for n = 1, 192 do
        assert(Ownership.has(owned, "coat", n) == (n == 1 or n == 128 or n == cut))
    end
    assert(Ownership.has(owned, "ringR5", 12) and not Ownership.has(inventory, "coat", cut))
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
assert(all == inventory .. string.rep("f", 16) and Ownership.valid(all))
assert(Ownership.add(all, Look.decode(fixtures[#fixtures][1])) == all)
Look.limits.coat, Look.limits.hair = published, hair
assert(Ownership.valid(all) == (published >= 192))
print("PASS Nordsteg profiles | released bytes, 64 additional coat bits, three layouts within 136 symbols")
