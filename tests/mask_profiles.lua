local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local symbols = require("games.linden.symbols")

-- Captured before adding the high mask bits, with both wrists changed independently.
local classic = {
    {"C002070VVVVVVOOOOOJ0003000000", "810101018111010109090101010109010101010101010101010101"},
    {"C002070VVVVVVOOOOOJ000M000000", "810101018111010109090101030305010101010101010101010101"},
    {"C002070VVVVVVOOOOOJ000f000000", "810101018111010109090101050503010101010101010101010101"},
    {"C002070VVVVVVOOOOOJ000y000000", "810101018111010109090101090901010101010101010101010101"},
}

-- Both published bit layouts include an escaped haircut, high dye, cap, glasses and closed coat.
local compact = "C0t2070VVVVVVOOOOOJ000y000000x_0000000000000000000000000000000000m700000000000000000000000000000000000mo_0300000000000000m"
local expanded = "C0t2070VVVVVVOOOOOJ000y000000x-0000000000000000000000000000000000ma000000000000000000000000000000000000M-7O0000000000000006"

local function inventory(code, length, checksum)
    local owned, hash = Ownership.initial(code), 0
    for i = 1, #owned do hash = (hash * 131 + owned:byte(i)) % 2147483647 end
    assert(#owned == length and hash == checksum and Ownership.valid(owned))
    return owned
end

-- Captured with mask 16, high socks and jewellery before the last mask bit was assigned.
local function lastBit(code, weight, checksum)
    local look = Look.decode(code)
    assert(look.mask == 16 and look.socks == 8 and look.ringR5 == 8 and Look.encode(look) == code)
    local owned = inventory(code, 2109, checksum)
    for unused = Look.limits.mask+1, 32 do
        local reserved = ("%04x"):format(2^(unused - 17))
        assert(not Ownership.valid(owned .. "0" .. reserved))
    end
    for low = 1, 16 do
        look.mask = low
        local old = Look.encode(look)
        local new = old:sub(1, -2) .. symbols[symbols.index[old:byte(-1)] + weight]
        assert(Look.valid(new) == (16+low <= Look.limits.mask))
        if 16+low <= Look.limits.mask then
            look.mask = 16 + low
            local copy = Look.decode(new)
            for key, value in pairs(look) do assert(copy[key] == value, key) end
            assert(Look.encode(look) == new and not Ownership.has(owned, "mask", look.mask))
            local added = Ownership.add(owned, look)
            local bits = ("0%04x"):format(2^(low-1)):gsub("0+$", "")
            assert(added == owned .. bits and Ownership.valid(added))
            for id = 1, Look.limits.mask do
                assert(Ownership.has(added, "mask", id) == (id == 1 or id == 16 or id == look.mask))
            end
        end
    end
end

local function previous(code, shoes, length, checksum)
    local look = Look.decode(code)
    assert(look.mask == 4 and look.wristL == 4 and look.wristR == 1 and look.shoeCut == shoes)
    assert(look.hatColor == 115 and look.headwear == 25 and look.eyewear == 32 and look.frameColor == 97)
    assert(look.glovesColor == 129 and look.coatClosure == 2 and Look.encode(look) == code)
    local owned = inventory(code, length, checksum)
    for mask = 5, 16 do assert(not Ownership.has(owned, "mask", mask)) end
    for left = 1, 4 do
        for right = 1, 4 do
            look.wristL, look.wristR = left, right
            for mask = 1, 16 do
                look.mask = mask
                local encoded = Look.encode(look)
                local copy = Look.decode(encoded)
                assert(copy.mask == mask and copy.wristL == left and copy.wristR == right)
                assert(copy.coatClosure == 2 and copy.shoeCut == shoes and Look.encode(copy) == encoded)
                if mask > 4 then
                    -- Bits 550 and 551 begin at offset three in the last six-bit symbol.
                    local high = math.floor((mask-1)/4)
                    assert(math.floor(symbols.index[encoded:byte(-1)] / 8) == high)
                    if shoes == 63 then assert(not Look.valid(encoded:sub(1, -2) .. symbols[8*high+1])) end
                end
            end
        end
    end
end

return function(Game, world)
    lastBit("C0t2070VVVVVVOOOOOJ00yz000300x_00000000000000000000000000000000000000000000000000000000000000000000000u081a10m30000000000Wu3W1", 2, 1742884805)
    lastBit("C0t2070VVVVVVOOOOOJ00yz000300x-0000000000000000000000000000000000Gc000000000000000000000000000000000000709WC00U00000000000y3W1", 2, 351007663)
    lastBit("C0t2070VVVVVVOOOOOJ00yz000300xz0440000000000000000000000000000000000000a900000000000000000000000000000000000m1G2830W700000000000_0O", 32, 351007663)
    previous(compact, 63, 2012, 642668232)
    previous(expanded, 148, 2072, 1708447034)
    for mask, item in ipairs(classic) do
        local code, owned = unpack(item)
        local record = ("linden1 %s %s 1 0\n0 6 0\n-\n30 Mika Sturm\n"):format(code, owned)
        local player = Game.spawn(mask, "Lokal")
        assert(Game.profile.restore(world, player, {}, record, Game.radius))
        assert(player.state.look == code and player.wardrobe == owned and Ownership.initial(code) == owned)
        local look = Look.decode(code)
        assert(look.mask == mask and look.wristL == mask and look.wristR == 5-mask and Look.encode(look) == code)
        for id = 5, Look.limits.mask do
            look.mask = id
            local added = Ownership.add(owned, look)
            assert(Ownership.valid(added) and Ownership.has(added, "mask", mask))
            for other = 5, Look.limits.mask do assert(Ownership.has(added, "mask", other) == (other == id)) end
            for _, key in ipairs({"wristL", "wristR", "headwear", "shoeCut", "coat", "coatClosure"}) do
                for cut = 1, Look.limits[key] do
                    assert(Ownership.has(owned, key, cut) == Ownership.has(added, key, cut), key)
                end
            end
        end
    end
end
