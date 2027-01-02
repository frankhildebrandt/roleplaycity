local Backstage = require("games.linden.character.backstage")
local Bridal = require("games.linden.character.bridal")
local Corvane = require("games.linden.character.corvane")
local Coats = require("games.linden.character.coats")
local Materials = require("games.linden.character.materials")
local Nightlife = require("games.linden.character.nightlife")
local Torso = require("games.linden.character.torso")
local Fabrics = require("games.linden.character.fabrics")
local Dresses = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Saved characters use these indices. Keep them in sync with the baked cuts.
Dresses.names = {
    "Kein Kleid", "A-Linie", "Etuikleid", "Wickelkleid", "Sommerträger", "Hemdblusenkleid",
    "Tennismini", "Stufenkleid", "Abendrobe", "Strickkleid", "Matrosenkleid", "Cocktailkleid",
    "Schürzenkleid", "Kaftan", "Ballkleid", "Polokleid",
    "Gothic-Schnürkleid", "Punk-Mini", "Trachtenkleid", "Fächerrobe",
    "Herzrobe", "Karree-Mini", "Raffkleid", "Reverskleid",
    [56] = "Steinofen · Latzschürze",
    [57] = "Laubspiel · Bühnenkleid", [58] = "Jawort · Sommerkleid",
    [119] = "Mandarine · Strickkleid", [120] = "Schlagzeile · Bandeau-Mini",
}
-- Shoulder fans, sculpted collars and wings only open without a jacket or vest above them.
local ornaments = {[20] = true, [35] = true, [48] = true, [49] = true, [50] = true,
                   [51] = true, [52] = true, [55] = true}
local street = {[119] = "Mandarin", [120] = "Bandeau"}

-- Metres from the shoulder down to the end of each low neckline.
Dresses.openings = {[21] = 0.109, [22] = 0.083, [23] = 0.107, [24] = 0.120, [67] = 0.109}
Dresses.openings[119], Dresses.openings[120] = 0.086, 0.076

for _, series in ipairs({Nightlife, Bridal}) do
    for cut, name in pairs(series.names) do
        assert(not Dresses.names[cut], cut)
        Dresses.names[cut], Dresses.openings[cut] = name, series.openings[cut]
    end
end

local packs = {[56] = "dresses-trade", [57] = "dresses-revier", [58] = "dresses-revier"}
packs[119], packs[120] = "street-mandarin", "street-bandeau"

-- Shoulder roll in radians leaves the fingertips outside the loose folds while standing.
Dresses.hemRoom = {
    [57] = 0.10, [58] = 0.05,
    [66] = 0.08, [88] = 0.09, [101] = 0.06, [102] = 0.11, [103] = 0.06,
    [104] = 0.08, [107] = 0.06, [111] = 0.10, [113] = 0.09, [118] = 0.12, [119] = 0.090,
}

-- Each Klint library holds six consecutive saved cuts and their matching exposed skin.
for _, item in ipairs(require("games.linden.character.klint.dresses")) do
    local cut = item[3].dress
    assert(cut >= 59 and cut < 119 and not Dresses.names[cut], cut)
    Dresses.names[cut] = item[1]
    packs[cut] = "dresses-klint-" .. (1 + math.floor((cut - 59) / 6))
end

Corvane.extend("dress", "name", Dresses.names)
Corvane.extend("dress", "pack", packs)
Corvane.extend("dress", "opening", Dresses.openings)
Corvane.extend("dress", "hemRoom", Dresses.hemRoom)

local function base(body, family)
    local key = (family or "dresses") .. "-" .. body
    rigs[key] = rigs[key] or Backstage.open("assets/characters/" .. key .. ".glb")
    return rigs[key]
end

local function skin(body, rig, name, shape, parts, targets, animated, lowerSkin)
    local key = Torso.key(body, name, shape, targets)
    local mesh = meshes[key] or rig:part(name, targets, animated)
    meshes[key] = mesh
    local part = {mesh = mesh, texture = lowerSkin(), kind = 1, color = parts[1].color, variant = 0, transparent = false}
    parts[#parts + 1] = part
    return part
end

-- All open hems share the fitted inner shorts and the same leg surface for tights and tattoos.
-- Open-weave skirts and dresses already carry their own mandatory lining or underwear, so skip the opaque shorts.
function Dresses.lower(look, add, parts, targets, animated, lowerSkin, color, trim)
    local body, shape = bodies[look.body], look.build .. look.fitness
    local rig = base(body)
    local slot = parts.worn.dress and "dress" or parts.worn.skirt and "skirt"
    if not (slot and Materials.seeThrough(look, slot)) then
        add("danceShorts", Fabrics.texture, 15, color, shape, rig).variant = 1
        -- Open cloth restores the whole torso and both arms with the selected lining.
        if trim then trim() end
    end
    return skin(body, rig, "dressLegs", shape, parts, targets, animated, lowerSkin)
end

function Dresses.fit(look, add, parts, targets, animated, lowerSkin)
    local body, cut = bodies[look.body], look.dress
    if cut == 1 or not Dresses.names[cut] then return end
    local rig = Bridal.rig(body, cut) or Nightlife.rig(body, cut) or base(body, packs[cut])
    local shape = look.build .. look.fitness
    targets.opening = Dresses.openings[cut]
    local name = street[cut] or cut
    targets.trousers = true
    local fabric = add("dress" .. name, Fabrics.texture, 15, Fabrics.palette[look.dressColor], shape, rig)
    targets.trousers = nil
    fabric.variant = look.dressPrint
    if cut == 119 or cut == 120 and look.dressGraphic == 2 then
        fabric.variant = Fabrics.style(look.dressPrint, cut == 119 and 41 or 42) + (look.body - 1) * 32768
    end
    parts.skirt, parts.worn.dress = #parts, fabric
    local legs = Dresses.lower(look, add, parts, targets, animated, lowerSkin, fabric.color, function()
        skin(body, rig, "dressTrim" .. name, shape, parts, targets, animated, lowerSkin)
    end)
    if ornaments[cut] and not Coats.sleeve(look) then
        add("dressOrnament" .. cut, Fabrics.texture, 15, fabric.color, shape, rig).variant = look.dressPrint
    end
    return legs
end

return Dresses
