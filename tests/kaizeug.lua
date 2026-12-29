local Armwear = require("games.linden.character.armwear")
local Hair = require("games.linden.character.hair_motion")
local Headwear = require("games.linden.character.accessories.headwear")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Preview = require("games.linden.editor.preview")
local choose = require("tests.jewellery_trial")

local lines = {
    {"headwear", 38, 41, "Samtbug", "Gesellschaft"},
    {"headwear", 42, 45, "Kantenlärm", "Straße"},
    {"headwear", 46, 49, "Bordstich", "Am Kai"},
    {"mask", 22, 27, "Kipplicht", "Kaizeug"},
    {"armwear", 35, 40, "Griffbogen", "Kaizeug"},
    {"belt", 31, 32, "Faltmaß", "Kaizeug"},
}

-- Trial, undo and buy each cut in isolation. Owning a colour must never unlock its neighbours.
local function fitting(look, key, first, last, brand, category)
    local saved = Look.encode(look)
    local owned = Ownership.initial(saved)
    for id = first, last do
        assert(not choose(look, key, id, owned))
        local shop = assert(choose(look, key, id))
        local group = shop.groups[shop.group]
        assert(group.name == category and group.brand == brand and #group.ids == last-first+1)
        local code = Look.encode(shop.draft)
        assert(Look.decode(code)[key] == id)
        if key == "armwear" then
            assert(Armwear.gloves[id].pack == "kaizeug" and shop.draft.armEnd == 3)
            assert(not Armwear.boxing(shop.draft, -1) and not Armwear.boxing(shop.draft, 1))
        end
        assert(not Ownership.accept(owned, look, shop.draft, false, false))
        local items = Ownership.add(owned, shop.draft)
        assert(Ownership.valid(items) and Ownership.accept(items, look, shop.draft, false, false))
        local closet = assert(choose(shop.draft, key, id, items))
        assert(#closet.ids == 1 and closet:chosen() == id)
        shop.history:step(shop, true)
        assert(shop:chosen() ~= id)
        shop.history:step(shop, false)
        assert(Look.encode(shop.draft) == code and Look.encode(look) == saved)
    end
end

-- Preserve every saved choice when entering a close-up, even with a closed costume over the mask.
local function layers(look)
    local mirror = setmetatable({zoom = 1}, Preview)
    look.hair, look.eyewear, look.hatColor = 8, 32, 48
    for id = 22, 27 do
        local harness = id == 24 or id == 25 or id == 27
        local frames = id == 23 or id == 26
        look.mask, look.headwear, look.costume = id, 1, 1
        assert((Hair.flex(look) > 0) == not harness)
        for hat = 38, 49 do
            look.headwear, look.costume = hat, 1
            assert(Headwear.worn(look) == not harness and Hair.flex(look) == 0)
            for _, costume in ipairs({1, 12, 17}) do
                look.costume = costume
                local saved = Look.encode(look)
                mirror.view = "head"
                local head = Look.decode(mirror:selection(look))
                assert(head.headwear == hat and Headwear.worn(head) and head.mask == (harness and 1 or id))
                mirror.view = "portrait"
                local face = Look.decode(mirror:selection(look))
                assert(face.eyewear == 32 and face.mask == (frames and id or 1))
                mirror.view = "mask"
                local mask = Look.decode(mirror:selection(look))
                assert(mask.costume == 1 and mask.mask == id and mask.headwear == hat)
                mirror.view = "full"
                assert(mirror:selection(look) == saved and Look.encode(look) == saved)
            end
        end
    end
end

for body = 1, 2 do
    local look = Look.neutral()
    look.body = body
    for _, line in ipairs(lines) do fitting(look, unpack(line)) end
    layers(look)
end
print("PASS Kaizeug | 26 cuts on both rigs, isolated ownership, undo and 432 layered fittings")
