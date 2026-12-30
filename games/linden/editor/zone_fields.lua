local Cloths = require("games.linden.character.cloths")
local Corvane = require("games.linden.character.corvane")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Materials = require("games.linden.character.materials")
local Motifs = require("games.linden.closet.motifs")

-- Read and change one choice of the tailor through an id such as "coat.trim.color" or "coat.back.motif".
-- Value 1 is the default: the main cloth, or the applique that belongs to the cut.
-- Older pieces keep woven cloths among their patterns. Here they always count as a material.
local Fields = {}

-- One picker offers the existing zone finishes and the new weaves. Only the picker uses these indices.
Fields.main = {unpack(Cloths.names)}
for i = 2, #Materials.names do
    local name = Materials.names[i]
    for j, classic in ipairs(Cloths.names) do
        if name == classic then Fields.main[j] = classic .. " · klassisch" end
    end
    Fields.main[#Fields.main + 1] = name
end

function Fields.material(value)
    if value > #Cloths.names then return value - #Cloths.names + 1, 1 end
    return 1, value
end

-- A new applique starts in ivory, or in black where the cloth is ivory already.
local ivory, black = 2, 3

function Fields.id(slot, zone, part)
    return slot .. "." .. zone .. "." .. part
end

function Fields.split(id)
    return id:match("^(%a+)%.(%a+)%.(%a+)$")
end

local function finish(look, slot)
    local code = look[Finish.field[slot]]
    return code and Finish.decode(code) or {}
end

local function pattern(look, slot)
    local field = Kinds.byField[slot][3]
    return field, Cloths.prints[look[field]]
end

function Fields.value(look, id)
    local slot, zone, part = Fields.split(id)
    local choice, field, woven = finish(look, slot)[zone], pattern(look, slot)
    if part == "motif" then return choice and choice.motif + 1 or 1 end
    if part == "color" then return choice and choice.color + 1 or 1 end
    if part == "cloth" then
        local material = look[slot .. "Cloth"] or 1
        if zone == "main" and material == 1 and not (choice and choice.cloth > 1) then
            material = Materials.original(slot, look[slot])
        end
        if zone == "main" and material > 1 then return #Cloths.names + material - 1 end
        return choice and choice.cloth or zone == "main" and woven or 1
    end
    return woven and 1 or look[field]
end

-- An empty place has neither a dye nor a cloth. Another motif keeps both.
local function sew(look, slot, choice, motif)
    if motif == 0 then return end
    if motif == Motifs.index.none then return {motif = motif, color = 0, cloth = 1} end
    if choice and choice.motif ~= Motifs.index.none then
        choice.motif = motif
        return choice
    end
    return {motif = motif, color = look[Kinds.byField[slot][2]] == ivory and black or ivory, cloth = 1}
end

-- A few shop designs still store their original weave as a print. Restore that exact piece on reset.
local function originalWeave(look, slot, field, value)
    if look[field] ~= 1 or (look[slot .. "Cloth"] or 1) ~= 1 then return value end
    local cuts = Corvane.cuts[slot]
    local row = cuts and cuts[look[slot]]
    local original = row and Cloths.prints[row.print]
    if original and (value == 1 or value == original) then
        look[field] = row.print
        return 1
    end
    return value
end

function Fields.set(look, id, value)
    local slot, zone, part = Fields.split(id)
    local choices, field, woven = finish(look, slot), pattern(look, slot)
    if part == "motif" then
        choices[zone] = sew(look, slot, choices[zone], value - 1)
        look[Finish.field[slot]] = Finish.encode(choices)
        return
    end
    local choice = choices[zone] or {color = 0, cloth = zone == "main" and woven or 1}
    if zone == "main" and woven then look[field] = 1 end
    if part == "color" then choice.color = value - 1 end
    if part == "cloth" then
        choice.cloth = zone == "main" and originalWeave(look, slot, field, value) or value
    end
    if part == "print" then look[field] = value end
    choices[zone] = choice
    look[Finish.field[slot]] = Finish.encode(choices)
end

return Fields
