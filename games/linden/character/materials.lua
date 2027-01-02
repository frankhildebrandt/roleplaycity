local Corvane = require("games.linden.character.corvane")
local Finish = require("games.linden.closet.finish")

-- Every sewn garment can be cut from another cloth and be made thinner. Saved indices, append only.
-- An open cloth has holes. Its slider changes what the holes show, from a lining to the layer below.
local cloths = {
    {"Wie genäht"},
    {"Fein · Batist", stage = 3},
    {"Jersey", cling = true},
    {"Polyester"},
    {"Grob · Leinen", stage = 2},
    {"Denim", solid = true},
    {"Samt", solid = true},
    {"Satin"},
    {"Seide", cling = true, stage = 2},
    {"Feinstrick"},
    {"Strick", solid = true},
    {"Grobstrick", solid = true},
    {"Häkel", stage = 6, open = true},
    {"Netz · fein", stage = 6, open = true},
    {"Netz · mittel", stage = 6, open = true},
    {"Netz · grob", stage = 6, open = true},
    {"Spitze · Blüten", stage = 6, open = true},
    {"Spitze · Ranken", stage = 6, open = true},
    {"Spitze · Tupfen", stage = 6, open = true},
    {"Spitze · Rauten", stage = 6, open = true},
    {"Leder", solid = true},
    {"Lack", solid = true},
    {"Latex", cling = true, solid = true},
    {"Kettengeflecht", stage = 6, open = true},
}

local Materials = {
    slots = {"top", "bottom", "skirt", "dress", "shorts", "vest", "shirt", "trousers",
             "bra", "briefs", "swim", "swimTop", "swimBottom", "lower"},
    -- Outerwear is lined, so it has a cloth but no sheerness.
    outerwear = {"coat", "jacket"},
    names = {},
    stages = {"Blickdicht", "Kaum", "Dezent", "Dünn", "Sehr dünn", "Hauchdünn"},
    -- The saved sheerness has one more choice than the slider. The first one follows the cloth.
    room = 7,
    fields = {},
}

-- Only underwear and swimwear own a cover. Missing halves use the smallest opaque patch.
Materials.foundation = {bra = true, briefs = true, swim = true, swimTop = true, swimBottom = true, lower = true}
Materials.minimum = {ChestCover = 7, HipCover = 7}

-- The cuts belong to the bikinis in separates.lua. Shorts use the plain trunks of the figure.
-- Saved indices, append only.
Materials.linings = {
    ChestCover = {
        {"Knappes Triangel", cut = 19, front = true},
        {"Triangel", cut = 5, front = true},
        {"Streifen", cut = 20, front = true, edge = true},
        {"Volle Brust", cut = 9, front = true},
        {"Top", cut = 15},
        {"Halb", cut = 9, front = true, shape = "half"},
        {"Nur Brustwarze", cut = 9, front = true, shape = "nipple"},
    },
    HipCover = {
        {"Knapper Slip", cut = 19},
        {"Slip", cut = 5},
        {"Breiter Slip", cut = 10},
        {"Shorts"},
        {"Tanga", cut = 19, shape = "tanga"},
        {"Streifen", cut = 19, shape = "strip"},
        {"Nur Schritt", cut = 19, shape = "crotch"},
    },
}
Materials.covers = {}
for half, shapes in pairs(Materials.linings) do
    Materials.covers[half] = {}
    for i, shape in ipairs(shapes) do Materials.covers[half][i] = shape[1] end
end

-- Retain the original field order for saved outfits. Outer cuts only identify which skin to restore.
local covering = {
    {"ChestCover", "top", "vest", "shirt", "dress", "bra", "swim", "swimTop"},
    {"HipCover", "bottom", "skirt", "shorts", "trousers", "dress", "briefs", "swim", "swimBottom", "lower", "bra"},
}
for i, cloth in ipairs(cloths) do Materials.names[i] = cloth[1] end
-- Five bits of the dye's fourth byte name the cloth in shaders/garment_cloth.glsl.
assert(#cloths <= 32)

-- Light shirts and blouses are thin from the start. All other cuts stay opaque until their owner changes them.
local thin = {}
for _, cut in ipairs({10, 11, 20, 21, 22, 23, 25, 31, 32, 33}) do thin[cut] = true end

-- These cuts already use the second texture for a print of their own.
local printed = {top = {[226] = true}, dress = {[120] = true}}

for _, slot in ipairs(Materials.slots) do
    Materials.fields[#Materials.fields + 1] = slot .. "Cloth"
    Materials.fields[#Materials.fields + 1] = slot .. "Sheer"
end
local lined = {}
for _, slot in ipairs(Materials.outerwear) do
    lined[slot] = true
    Materials.fields[#Materials.fields + 1] = slot .. "Cloth"
end

-- Map each lining field to its garment and its half.
Materials.lined = {}
for _, row in ipairs(covering) do
    for i = 2, #row do
        local key = row[i] .. row[1]
        Materials.fields[#Materials.fields + 1] = key
        Materials.lined[key] = {slot = row[i], half = row[1]}
    end
end

-- Return how many choices a saved alteration has.
function Materials.limit(key)
    if Materials.lined[key] then return #Materials.covers[Materials.lined[key].half] end
    return key:find("Cloth$") and #Materials.names or Materials.room
end

-- The tailor and the shop use one code for the same fabric.
function Materials.original(slot, cut)
    local row = Corvane.cuts[slot] and Corvane.cuts[slot][cut]
    return row and row.cloth or 1
end

-- A classic main cloth replaces a factory weave. Trim and colour never replace it.
local function woven(look, slot)
    local saved = look[slot .. "Cloth"] or 1
    if saved > 1 then return saved end
    local original = Materials.original(slot, look[slot])
    local finish = original > 1 and look[Finish.field[slot]]
    if finish then
        local main = Finish.decode(finish).main
        if main and main.cloth > 1 then return 1 end
    end
    return original
end

local function chosen(look, slot) return cloths[woven(look, slot)] end

-- A soft knit follows cup edges more closely than a stiff weave.
function Materials.conformity(look, slot)
    local cloth = chosen(look, slot)
    if cloth.cling or cloth.open then return 1 end
    if cloth.solid then return 0 end
    return 0.5
end

-- Photographed or drawn cloth has one fixed weave. A chosen cloth or a thinner one needs the plain shader.
function Materials.altered(look, slot)
    return woven(look, slot) > 1 or (look[slot .. "Sheer"] or 1) > 1
end

-- An open cloth has holes, even at its most opaque step.
function Materials.open(look, slot)
    return chosen(look, slot).open == true
end

-- Hide, pile, heavy yarn, rubber and linings never let light through.
function Materials.opaque(look, slot)
    return lined[slot] or chosen(look, slot).solid or printed[slot] ~= nil and printed[slot][look[slot]] == true
end

-- Return the visible step of the slider, including the usual one of an untouched garment.
function Materials.stage(look, slot)
    if Materials.opaque(look, slot) then return 1 end
    local saved = look[slot .. "Sheer"] or 1
    if saved > 1 then return saved - 1 end
    local cloth = chosen(look, slot)
    return cloth == cloths[1] and slot == "top" and thin[look.top] and 3 or cloth.stage or 1
end

-- Open stitches reveal the animated skin unless the slider closes the backing.
function Materials.seeThrough(look, slot)
    return Materials.open(look, slot) and Materials.stage(look, slot) > 1
end

-- A female Studiocover (bra 14) set to "Nur Brustwarze" (7) renders directly on bare skin.
function Materials.studioCover(look)
    return look.body == 2 and look.bra == 14 and look.braChestCover == Materials.minimum.ChestCover
end

-- One byte carries the cloth and its opacity. The seventh stage clips the studio patches.
function Materials.dress(look, worn, below)
    for slot, part in pairs(worn) do
        local cover = slot == "bra" and Materials.studioCover(look)
        local stage = cover and 7 or Materials.stage(look, slot)
        part.cloth = woven(look, slot) - 1 + 32 * (stage - 1)
        if cover or stage > 1 and not Materials.open(look, slot) then
            part.texture = below(slot)
        elseif stage > 1 then
            part.transparent = true
        end
        for _, piece in ipairs(part.rest or {}) do
            piece.cloth = part.cloth
            if part.transparent then piece.transparent = true
            elseif stage > 1 then piece.texture = part.texture end
        end
    end
end

return Materials
