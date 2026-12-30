local Clothes = require("games.linden.character.materials")
local Collection = require("games.linden.character.collection")
local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Sheer = require("games.linden.character.sheer")

local function cloth(name)
    for i, label in ipairs(Clothes.names) do
        if label == name then return i end
    end
    error("Unknown cloth " .. name)
end
local net, leather = cloth("Netz · mittel"), cloth("Leder")

-- Every choice survives a save, is free and disappears when a garment is bought or reset.
local look = Look.neutral()
for _, field in ipairs(Clothes.fields) do
    local limit = Clothes.limit(field)
    assert(Look.limits[field] == limit, field)
    look[field] = limit
    assert(Ownership.has({}, field, limit) and not Ownership.has({}, field, limit + 1), field)
end
local restored = Look.decode(Look.encode(look))
for _, field in ipairs(Clothes.fields) do assert(restored[field] == look[field], field) end
assert(#Collection.alterations == #Clothes.fields)

-- The slider starts at the usual step of a cloth and moves freely from there. A new cloth starts over.
look = Look.neutral()
look.top = 5
assert(Clothes.stage(look, "top") == 1)
Dressing.set(look, "topCloth", net)
assert(Clothes.open(look, "top") and Dressing.value(look, "topSheer") == #Clothes.stages)
for stage = 1, #Clothes.stages do
    Dressing.set(look, "topSheer", stage)
    assert(Dressing.value(look, "topSheer") == stage)
end
Dressing.set(look, "topCloth", leather)
assert(look.topSheer == 1 and Dressing.locked(look, "topSheer"))
look.topSheer = 7
assert(Clothes.stage(look, "top") == 1, "Leather lets light through")
look.coat, look.coatCloth = 54, net
assert(Clothes.stage(look, "coat") == 1, "Outerwear lets light through")

-- One byte names the cloth and the step. All pieces of a one-piece share it with their map.
look = Look.neutral()
look.bra, look.braCloth, look.braSheer = 5, net, 4
local cup, seat, bridge = {}, {}, {}
cup.rest = {seat, bridge}
Clothes.dress(look, {bra = cup}, function(slot, open)
    assert(slot == "bra" and open)
    return "map"
end)
for _, piece in ipairs({cup, seat, bridge}) do
    assert(piece.cloth == net - 1 + 32 * 2 and piece.texture == "map")
end

-- Some cuts are sewn from an open or a solid cloth. A chosen cloth replaces it.
look = Look.neutral()
look.top = 258
assert(Clothes.open(look, "top") and Clothes.altered(look, "top") and not Dressing.locked(look, "topSheer"))
Dressing.set(look, "topCloth", leather)
assert(not Clothes.open(look, "top"))
look.top, look.topCloth = 259, 1
assert(Dressing.locked(look, "topSheer"))

-- The lining can only be chosen where it shows. Male figures have none on the chest.
look = Look.neutral()
look.body, look.bra, look.briefs, look.lower, look.dress = 2, 1, 1, Ownership.empty("lower"), 5
assert(not Sheer.lined(look, "dressChestCover") and not Sheer.lined(look, "dressHipCover"))
look.dressCloth = net
assert(Sheer.lined(look, "dressChestCover") and Sheer.lined(look, "dressHipCover"))
look.bra = 5
assert(not Sheer.lined(look, "dressChestCover") and Sheer.lined(look, "dressHipCover"))
look.bra, look.body = 1, 1
assert(not Sheer.lined(look, "dressChestCover") and Sheer.lined(look, "dressHipCover"))
print("PASS cloth choice | " .. #Clothes.fields .. " saved fields, slider, one-pieces and linings")
