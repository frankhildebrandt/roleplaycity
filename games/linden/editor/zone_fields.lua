local Cloths = require("games.linden.character.cloths")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")
local Motifs = require("games.linden.closet.motifs")

-- Read and change one choice of the tailor through an id such as "coat.trim.color" or "coat.back.motif".
-- Value 1 is the default: the main cloth, or the applique that belongs to the cut.
-- Older pieces keep woven cloths among their patterns. Here they always count as a material.
local Fields = {}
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
    if part == "cloth" then return choice and choice.cloth or zone == "main" and woven or 1 end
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
    if part == "cloth" then choice.cloth = value end
    if part == "print" then look[field] = value end
    choices[zone] = choice
    look[Finish.field[slot]] = Finish.encode(choices)
end

return Fields
