local Clothes = require("games.linden.character.materials")
local Collection = require("games.linden.character.collection")
local Dressing = require("games.linden.editor.dressing")
local Look = require("games.linden.character.look")
local Closet = require("games.linden.closet")
local Commission = require("games.linden.closet.commission")
local Kinds = require("games.linden.closet.kinds")
local Piece = require("games.linden.closet.piece")
local Sheer = require("games.linden.character.sheer")

local function cloth(name)
    for i, label in ipairs(Clothes.names) do
        if label == name then return i end
    end
    error("Unknown cloth " .. name)
end
local net, leather = cloth("Netz · mittel"), cloth("Leder")

-- Every material field belongs to its finished garment and survives a save.
local look = Look.neutral()
for _, field in ipairs(Clothes.fields) do
    local limit = Clothes.limit(field)
    assert(Look.limits[field] == limit, field)
    look[field] = limit
    assert(Kinds.byField[field] and Kinds.garment(field) and not Kinds.worn[field], field)
end
local restored = Look.decode(Look.encode(look))
for _, field in ipairs(Clothes.fields) do assert(restored[field] == look[field], field) end
assert(#Collection.alterations == #Clothes.fields)

-- The slider starts at the usual step of a cloth and moves freely from there. A new cloth starts over.
look = Look.neutral()
look.top = 5
assert(Clothes.stage(look, "top") == 1)
local top = Kinds.byField.top
local plain = Piece.encode(top, look)
local owned = Closet.from(Look.encode(look))
local original = Look.decode(Look.encode(look))
Dressing.set(look, "topSheer", 2)
assert(Commission.price(Piece.encode(top, look)) == Commission.price(plain) + 1500)
Dressing.set(look, "topSheer", 1)
assert(Piece.encode(top, look) == plain)
Dressing.set(look, "topCloth", net)
assert(not Dressing.available(look, "topChestCover"))
look.topChestCover = 2
assert(not Commission.price(Piece.encode(top, look)))
look.topChestCover = 1
assert(not Closet.accepts(owned, original, look) and not Closet.accepts(owned, original, look, true))
assert(Clothes.open(look, "top") and Dressing.value(look, "topSheer") == #Clothes.stages)
for stage = 1, #Clothes.stages do
    Dressing.set(look, "topSheer", stage)
    assert(Dressing.value(look, "topSheer") == stage)
    assert(Commission.price(Piece.encode(top, look)) == Commission.price(plain) + 1500)
end
Dressing.set(look, "topCloth", leather)
assert(look.topSheer == 1 and Dressing.locked(look, "topSheer"))
assert(look.topChestCover == 1)
Dressing.set(look, "topSheer", 3)
assert(look.topSheer == 1)
Dressing.set(look, "topCloth", 1)
assert(Piece.encode(top, look) == plain)
Dressing.set(look, "topCloth", leather)
look.topSheer = 7
assert(Clothes.stage(look, "top") == 1, "Leather lets light through")
look.coat, look.coatCloth = 54, net
assert(Clothes.stage(look, "coat") == 1, "Outerwear lets light through")

-- Open pieces blend over skin. Closed sheer pieces share the underlying map.
look = Look.neutral()
look.bra, look.braCloth, look.braSheer = 5, net, 4
local cup, seat, bridge = {}, {}, {}
cup.rest = {seat, bridge}
Clothes.dress(look, {bra = cup}, function() error("Open cloth must use the tattooed skin") end)
for _, piece in ipairs({cup, seat, bridge}) do
    assert(piece.cloth == net - 1 + 32 * 2 and piece.transparent and not piece.texture)
end
look.braCloth = 2
cup, seat, bridge = {}, {}, {}
cup.rest = {seat, bridge}
Clothes.dress(look, {bra = cup}, function(slot)
    assert(slot == "bra")
    return "map"
end)
for _, piece in ipairs({cup, seat, bridge}) do
    assert(piece.cloth == 1 + 32 * 2 and piece.texture == "map")
end

-- Some cuts are sewn from an open or a solid cloth. A chosen cloth replaces it.
look = Look.neutral()
look.top = 278
assert(Clothes.open(look, "top") and Clothes.altered(look, "top") and not Dressing.locked(look, "topSheer"))
Dressing.set(look, "topCloth", leather)
assert(not Clothes.open(look, "top"))
look.top, look.topCloth = 279, 1
assert(Dressing.locked(look, "topSheer"))

-- The lining can only be chosen where it shows. Male figures have none on the chest.
look = Look.neutral()
look.body, look.bra, look.briefs, look.lower, look.dress = 2, 1, 1, Kinds.empty("lower"), 5
assert(not Sheer.lined(look, "dressChestCover") and not Sheer.lined(look, "dressHipCover"))
look.dressCloth = net
assert(not Sheer.lined(look, "dressChestCover") and not Sheer.lined(look, "dressHipCover"))
look.bra, look.braCloth, look.briefs, look.briefsCloth = 5, net, 5, net
assert(Sheer.lined(look, "braChestCover") and Sheer.lined(look, "briefsHipCover"))
assert(not Sheer.lined(look, "braHipCover"))
look.body = 1
assert(not Sheer.lined(look, "braChestCover") and Sheer.lined(look, "briefsHipCover"))
print("PASS cloth choice | " .. #Clothes.fields .. " saved fields, slider, one-pieces and linings")
