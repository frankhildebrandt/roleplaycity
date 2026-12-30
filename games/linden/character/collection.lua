local Fabrics = require("games.linden.character.fabrics")
local Materials = require("games.linden.character.materials")
local Underwear = require("games.linden.character.underwear")
local Stockings = require("games.linden.character.stockings")
local Pieces = require("games.linden.character.separates")
local Collection = {room = 64, fields = {}, labels = {}, cuts = {}}

-- The wardrobe is saved in this order. Append fields and labels to keep the released ownership bits in place.
local function field(key, labels)
    assert(#labels <= 1024, key)
    Collection.fields[#Collection.fields + 1], Collection.labels[key] = key, labels
end

local function cut(key, names)
    field(key, names)
    Collection.cuts[key] = true
end

local function garment(key, names)
    cut(key, names)
    field(key .. "Color", Fabrics.colors)
    field(key .. "Print", Fabrics.prints)
end

garment("dress", require("games.linden.character.dresses").names)
garment("bra", Underwear.bras)
garment("briefs", Underwear.briefs)
garment("stockings", Stockings.names)
garment("top", require("games.linden.character.tops").names)
garment("bottom", require("games.linden.character.bottoms").names)
garment("coat", require("games.linden.character.coats").names)
garment("costume", require("games.linden.character.costumes").names)
garment("swim", Pieces.swimNames(require("games.linden.character.swimwear").names))
field("stockingsWeave", Stockings.weaves)
cut("shoeCut", require("games.linden.character.footwear").names)
field("shoeColor", Fabrics.colors)
field("shoeAccent", Fabrics.colors)
field("stockingsCuff", Stockings.cuffs)

garment("swimTop", Pieces.swimTop)
garment("swimBottom", Pieces.swimBottom)
field("jacketColor", Fabrics.colors)
for _, key in ipairs({"jacket", "shirt", "trousers", "lower", "socks", "gloves"}) do
    field(key .. "Print", Fabrics.prints)
end
field("shirtMotif", Fabrics.motifs)
field("topMotif", Fabrics.motifs)
garment("shorts", Pieces.shorts)
garment("vest", Pieces.vests)

Collection.released = #Collection.fields
garment("skirt", require("games.linden.character.skirts").names)
cut("headwear", require("games.linden.character.accessories.headwear").names)
field("hatColor", Fabrics.colors)
cut("eyewear", require("games.linden.character.accessories.eyewear").names)
field("frameColor", Fabrics.colors)
cut("belt", require("games.linden.character.belts").names)
field("beltColor", Fabrics.colors)
field("buckleColor", Fabrics.colors)
local Armwear = require("games.linden.character.armwear")
cut("armwear", Armwear.names)
field("armColor", Fabrics.colors)
field("armPrint", Fabrics.prints)
field("armSide", Armwear.sides)
field("armEnd", Armwear.ends)
local Costumes = require("games.linden.character.costumes")
cut("mascotHead", Costumes.heads)
local auto = Costumes.headColors
for _, slot in ipairs({"mascot", "shirt", "trousers", "lower", "socks", "gloves"}) do
    field(slot .. "Color", auto)
end

field("coatClosure", {"Offen", "Geschlossen"})

-- These short choices follow the last published ownership and profile blocks.
Collection.trims = {"shoePattern", "boxerPattern", "dressGraphic"}
field("shoePattern", {"Uni", "Blütenbatik", "Holzmaserung", "Holz & Batik"})
field("boxerPattern", {"Uni", "Kussmund", "Bananen", "Karos"})
field("dressGraphic", {"Ohne Aufdruck", "Off Duty"})

-- The look mirrors the cloth, sheerness and lining of each equipped piece.
Collection.alterations = Materials.fields

-- Layers worn over other garments follow every earlier block, both in the profile and in the wardrobe.
local Harness = require("games.linden.character.harness")
Collection.layers = {"harness", "harnessColor", "harnessMetal", "harnessFinish"}
Collection.labels.harness, Collection.cuts.harness = Harness.names, true
Collection.labels.harnessColor, Collection.labels.harnessMetal = Fabrics.colors, Fabrics.colors
Collection.labels.harnessFinish = Harness.finishes

-- Free fit adjustments follow the published trims and extended cut ranges.
Collection.fits = {"braLift", "braGather", "corsetFit"}
field("braLift", {"Standard", "Natürlich", "Abgeflacht", "Gestützt", "Angehoben", "Push-up", "Starkes Push-up",
                  "Extremes Push-up"})
field("braGather", {"Standard", "Locker", "Leicht", "Deutlich", "Stark", "Sehr eng", "Berührend"})
field("corsetFit", {"Standard", "Locker", "Gestützt", "Angehoben", "Stark geschnürt", "Extrem · Eng",
                    "Extrem · Berührend"})

function Collection.defaults(look)
    for _, key in ipairs(Collection.fields) do look[key] = 1 end
    for _, key in ipairs(Collection.alterations) do look[key] = 1 end
    for _, key in ipairs(Collection.layers) do look[key] = 1 end
end

return Collection
