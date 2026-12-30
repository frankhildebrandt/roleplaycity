local Stockings = require("games.linden.character.stockings")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Dressing = require("games.linden.editor.dressing")
local Preview = require("games.linden.editor.preview")
local Sheet = require("games.linden.editor.sheet")
local symbols = require("games.linden.symbols")

-- A later sock must not move either neighbour or grant its low-bit counterpart.
local function socks()
    local old = {
        {"C002070VVVVVVOOOOOJ00F0000000", "810101018111010109090909010101010101010101010101010101"},
        {"C002070VVVVVVOOOOOJ00O0000000", "8101010181110101090a0501010101010101010101010101010101"},
        {"C002070VVVVVVOOOOOJ00b0000000", "8101010181110101090c0303010101010101010101010101010101"},
        {"C002070VVVVVVOOOOOJ00o0000000", "810101018111010109080105010101010101010101010101010101"},
    }
    for pair, fixture in ipairs(old) do
        local code, owned = unpack(fixture)
        local look = Look.decode(code)
        assert(look.socks == pair and Look.encode(look) == code and Ownership.initial(code) == owned)
        for id = 5, 8 do assert(not Ownership.has(owned, "socks", id)) end
        for neck = 1, 4 do
            for hat = 1, 4 do
                look.socks, look.neck, look.hat = pair, neck, hat
                local base = Look.encode(look)
                assert(#base == 29)
                look.socks = pair + 4
                local extended = Look.encode(look)
                assert(extended:sub(1, #base) == base)
                local copy = Look.decode(extended)
                assert(copy.socks == pair + 4 and copy.neck == neck and copy.hat == hat)
                local plain = Ownership.initial(extended)
                assert(Ownership.has(plain, "socks", pair) == (pair == 4))
                assert(Ownership.has(plain, "socks", pair + 4))
                assert(Ownership.valid(plain) and #plain == #owned)
            end
        end
    end
end

-- Fixtures produced by release 2026.12.4, before either stocking picker existed.
local function legacy(code, owned)
    local look = Look.decode(code)
    assert(Look.encode(look) == code and look.stockings == 1 and look.stockingsCuff == 1)
    assert(Ownership.valid(owned) and Ownership.initial(code) == owned)
    assert(Ownership.has(owned, "stockingsCuff", 1) and not Ownership.has(owned, "stockingsCuff", 7))
    look.stockings, look.stockingsCuff = 21, 14
    local nextItems = Ownership.add(owned, look)
    assert(Ownership.valid(nextItems) and Ownership.has(nextItems, "shoes", look.shoes))
    assert(Ownership.has(nextItems, "stockings", 21) and Ownership.has(nextItems, "stockingsCuff", 14))
end

-- Swapping a hem must leave the height, weave, dyes, print, footwear and body untouched.
local function combinations(body, shape)
    local look = Look.neutral()
    look.body = body
    if shape > 0 then look.chest = 7 end
    if shape > 1 then look.neckline = 4 end
    if shape > 2 then look.bustR = 5 end
    if body == 2 then look.hair = Look.limits.hair end
    look.stockingsColor, look.stockingsPrint, look.stockingsWeave = 15, 16, 6
    for _, pair in ipairs({1, 31}) do
        look.shoeCut = pair
        for i, cut in ipairs(Stockings.order) do
            local finish = look.stockingsCuff
            Dressing.set(look, "stockingLength", i)
            assert(look.stockings == cut and Dressing.value(look, "stockingLength") == i)
            assert(look.stockingsCuff == finish and Dressing.lengths[i] == Stockings.names[cut])
            for cuff = 1, #Stockings.cuffs do
                Dressing.set(look, "stockingsCuff", cuff)
                local code = Look.encode(look)
                local copy = Look.decode(code)
                assert(copy.stockings == cut and copy.stockingsCuff == cuff and copy.shoeCut == pair)
                assert(copy.stockingsColor == 15 and copy.stockingsPrint == 16 and copy.stockingsWeave == 6)
                assert(copy.body == body and copy.hair == look.hair and copy.bustR == look.bustR)
                assert(Look.encode(copy) == code)
                if cuff == 16 then
                    local prefix = code:sub(1, -2)
                    assert(not Look.valid(prefix .. symbols[16]))
                end
            end
        end
    end
end

-- Cycling in the inventory may combine separately collected items but may not grant a matching cuff.
local function inventory()
    local look = Look.neutral()
    look.stockings, look.stockingsCuff = 11, 1
    local owned = Ownership.initial(Look.encode(look))
    assert(Ownership.valid(owned) and not Ownership.has(owned, "stockingsCuff", 7))
    local nextLook = Look.decode(Look.encode(look))
    nextLook.stockingsCuff = 15
    assert(not Ownership.accept(owned, look, nextLook, false, false))
    assert(Ownership.accept(owned, look, nextLook, false, true))
    nextLook.stockings = 2
    local profile = {owned = Ownership.add(owned, nextLook)}
    local preview = setmetatable({player = {}}, Preview)
    local sheet = Sheet.new({draft = look, remember = {}, profile = profile, preview = preview})
    sheet:locate("stockingLength")
    assert(preview.view == "hosiery")
    sheet:locate("stockingsCuff")
    sheet:change(1)
    assert(look.stockings == 11 and look.stockingsCuff == 15)
    sheet:locate("stockingLength")
    sheet:change(-1)
    assert(look.stockings == 2 and look.stockingsCuff == 15)
    sheet:change()
    assert(look.stockings == 1 and look.stockingsCuff == 15)
    sheet:change()
    assert(look.stockings == 2 and look.stockingsCuff == 15)
    local before = Look.encode(look)
    local close = Look.decode(preview:selection(look, false))
    assert(close.stockingsCuff == 15 and close.briefs == 6 and close.shoes == 4)
    assert(Look.encode(look) == before)
    look.stockings, look.socks = 1, 2
    close = Look.decode(preview:selection(look, false))
    assert(close.socks == 4 and close.stockings == 1 and look.socks == 2)
end

legacy("C052070VVVVVVOOOOOJA000000000", "810101018411010109090101010101010101010101010101010101")
legacy("d0t2070VVVVVVOOOOOJF100000000p", "81010101881101010a090101010101010101010101010101010101")
socks()
inventory()
require("tests.shifts_wardrobe")
for body = 1, 2 do
    for shape = 0, 3 do combinations(body, shape) end
end
local count = 2 * 4 * 2 * #Stockings.order * #Stockings.cuffs
print("PASS stockings wardrobe | " .. count .. " saved combinations, live profiles, shop and owned pieces")
