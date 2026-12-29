local Armwear = require("games.linden.character.armwear")
local Hair = require("games.linden.character.hair_motion")
local Headwear = require("games.linden.character.accessories.headwear")
local Figure = require("tests.animation_figure")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Preview = require("games.linden.editor.preview")
local choose = require("tests.jewellery_trial")

-- Undo a shop trial, then admit exactly one new model to the owner's wardrobe.
local function fitting(look, field, brand, first, count)
    local source = Look.encode(look)
    local owned = Ownership.initial(source)
    for id = first, first+count-1 do
        local shop = assert(choose(look, field, id))
        local group = shop.groups[shop.group]
        assert(group.name == "Revier" and group.brand == brand and #group.ids == count)
        assert(not choose(look, field, id, owned))
        local trial = Look.encode(shop.draft)
        assert(shop:chosen() == id and Look.decode(trial)[field] == id)
        if field == "armwear" then assert(shop.draft.armEnd == 3) end
        assert(not Ownership.accept(owned, look, shop.draft, false, false))
        local items = Ownership.add(owned, shop.draft)
        assert(Ownership.valid(items) and Ownership.accept(items, look, shop.draft, false, false))
        local closet = assert(choose(shop.draft, field, id, items))
        assert(#closet.ids == 1 and closet:chosen() == id and closet.ids[1] == id)
        shop.history:step(shop, true)
        assert(shop:chosen() ~= id)
        shop.history:step(shop, false)
        assert(Look.encode(shop.draft) == trial and Look.encode(look) == source)
    end
end

-- The full outfit keeps all saved items, even if a costume hides the entire head.
local function occlusion(look)
    local preview = setmetatable({zoom = 1}, Preview)
    look.headwear, look.hatColor, look.eyewear, look.hair = 36, 30, 32, 8
    for _, mask in ipairs({19, 20, 21}) do
        look.mask = mask
        assert(Headwear.worn(look) == (mask == 21))
        assert(Headwear.tucksHair(look) == (mask ~= 20))
        assert((Hair.flex(look) > 0) == (mask == 20))
        for _, costume in ipairs({1, 12, 17}) do
            look.costume = costume
            local saved = Look.encode(look)
            preview.view = "head"
            local hat = Look.decode(preview:selection(look))
            assert(Headwear.worn(hat) and hat.headwear == 36 and hat.hatColor == 30)
            preview.view = "portrait"
            local face = Look.decode(preview:selection(look))
            assert(face.eyewear == 32 and face.mask == (mask == 20 and 1 or mask))
            preview.view = "mask"
            local detail = Look.decode(preview:selection(look))
            assert(detail.costume == 1 and detail.mask == mask and detail.headwear == 36)
            preview.view = "full"
            assert(preview:selection(look) == saved and Look.encode(look) == saved)
        end
        look.costume = 1
    end
    look.mask = 1
    assert(Headwear.worn(look) and Hair.flex(look) == 0)
    look.headwear = 1
    assert(Hair.flex(look) > 0)
end

-- Leave the unused glove in place, even when changing from the tablet to a call mid-motion.
local function handover(body)
    local look = Look.neutral()
    look.body, look.armwear, look.armEnd = body, 34, 3
    for side = 1, 3 do
        look.armSide = side
        local figure = Figure.new(body, {}, nil, 5, nil, look)
        local state, arms = figure.player.state, figure.motion.arms
        local function check(device, carry, left, right)
            state.device, state.carry = device, carry
            figure:run(0.85)
            assert(arms.left.padded == (side ~= 3 and left))
            assert(arms.right.padded == (side ~= 2 and right))
        end
        check(nil, nil, true, true)
        check(1, nil, true, false)
        check(2, nil, false, false)
        check(3, nil, true, false)
        check(nil, nil, true, true)
        check(nil, 7, false, false)
        check(nil, nil, true, true)
    end
end

for body = 1, 2 do
    handover(body)
    local look = Look.neutral()
    look.body = body
    fitting(look, "headwear", "Flutwarte", 33, 5)
    fitting(look, "mask", "Hainfalter", 19, 3)
    fitting(look, "armwear", "Faustwerk", 33, 2)
    fitting(look, "belt", "Hakenort", 29, 2)
    occlusion(look)
    look.armwear, look.armEnd, look.armSide = 34, 3, 2
    assert(Armwear.boxing(look, -1) and not Armwear.boxing(look, 1))
    look.costume, look.mascotHead = 17, 2
    assert(not Armwear.boxing(look, -1))
end
print("PASS Revierwechsel | 24 fittings on both rigs, undo, ownership, costume and hair layers")
