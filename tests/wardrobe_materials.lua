local Dressing = require("games.linden.editor.dressing")
local Finish = require("games.linden.closet.finish")
local Look = require("games.linden.character.look")
local Underwear = require("games.linden.character.underwear")

-- Inspect the parts handed to the renderer, including decoupled material flags and the shared atlas.
return function(wardrobe)
    local function parts(look)
        local _, worn = wardrobe.fit(look)
        local result = {}
        for _, piece in ipairs(worn) do result[piece.mesh.name] = piece end
        return result
    end

    local set = Dressing.set
    for body = 1, 2 do
        local look = Look.neutral()
        look.body = body
        set(look, "shirt", 3)
        set(look, "trousers", 2)
        set(look, "jacket", 3)
        look.shirtPrint, look.shirtMotif, look.trousersPrint = 64, 25, 35
        look.gloves, look.glovesPrint, look.socks, look.socksPrint = 2, 47, 2, 55
        local worn = parts(look)
        assert(worn.upper4.variant == 3136 + 32768 * (body - 1))
        assert(worn.trousers2.variant == 8192 + 35 and worn.gloves.variant == 8192 + 47)
        assert(worn.anklesSock.variant == 8192 + 55)
        local atlas = worn.upper4.texture
        assert(worn.trousers2.texture == atlas and worn.jacket3.texture == atlas)
        set(look, "trousers", 8)
        look.lowerPrint = 15
        assert(parts(look).shorts.variant == 8192 + 15)
        set(look, "swimTop", 2)
        set(look, "swimBottom", 14)
        set(look, "top", 7)
        look.topPrint, look.topMotif = 64, 25
        set(look, "vest", 3)
        look.vestPrint = 61
        worn = parts(look)
        assert(worn.top7.variant == 68672 + 32768 * (body - 1))
        assert(worn.vest3.variant == 16384 + 61 and worn.vest3.mesh.tuck == 1 and not worn.vestTrim3)
        assert(worn.swimTop5 and worn.swimBottom20 and not worn.swimTopTrim5)
        set(look, "top", 1)
        set(look, "vest", 4)
        worn = parts(look)
        assert(worn.vest4.variant == 24576 + 61 and worn.vest4.mesh.tuck == 0 and worn.vestTrim4)
        assert(worn.swimTop5.mesh.tuck == 1 and not worn.top7)
        set(look, "vest", 1)
        assert(parts(look).swimTopTrim5)
        for cut = 2, 4 do
            set(look, "suit", cut)
            worn = parts(look)
            assert(worn["swim" .. cut] and worn["swimTrim" .. cut] and not worn.swimTop5)
            set(look, "top", 7)
            worn = parts(look)
            assert(worn["swimLayer" .. cut] and worn.top7 and not worn["swimTrim" .. cut])
            set(look, "trousers", 2)
            worn = parts(look)
            assert(worn["swimTop" .. cut] and worn.trousers2 and not worn["swimLegs" .. cut])
            set(look, "trousers", 8)
            set(look, "suit", 1)
            set(look, "top", 1)
            assert(parts(look).swimTop5 and parts(look).swimBottom20)
        end
        look.stockingsPrint = 64
        for cut = 22, 23 do
            set(look, "stockingLength", cut)
            worn = parts(look)
            local legs, waist = worn["tightsLegs" .. cut], worn["tights" .. cut]
            assert(waist.kind == 15 and not waist.transparent and not worn.swimBottom20)
            assert(legs.kind == 16 and legs.texture.atlas == atlas and worn.anklesSock.kind == 15)
            set(look, "socks", 4)
            assert(parts(look).ankles.kind == 16)
            set(look, "socks", 2)
        end
        set(look, "stockingLength", 1)
        assert(parts(look).swimBottom20 and look.socks == 2)

        -- A bodysuit keeps its own cloth over hidden briefs and at the waistband of trousers.
        local suit = Look.neutral()
        suit.body, suit.outfit, suit.trousers, suit.lower, suit.bra, suit.briefs = body, 8, 8, 5, 288, 295
        suit.briefsFinish = Finish.encode({main = {cloth = 2}})
        assert(not parts(suit).briefs288.zones)
        suit.braFinish = Finish.encode({main = {cloth = 15}})
        worn = parts(suit)
        assert(worn.bra288.zones[1][3] == 15 and worn.briefs288.zones[1][3] == 15)
        suit.trousers = 2
        assert(parts(suit)["body" .. Underwear.waist(suit)].zones[1][3] == 15)
    end
end
