local Cloths = require("games.linden.character.cloths")
local Finish = require("games.linden.closet.finish")
local Kinds = require("games.linden.closet.kinds")

-- Read and change one choice of the tailor through an id such as "coat.trim.color". Value 1 is the default.
-- Older pieces keep woven cloths among their patterns. Here they always count as a material.
local Fields = {}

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
    if part == "color" then return choice and choice.color + 1 or 1 end
    if part == "cloth" then return choice and choice.cloth or zone == "main" and woven or 1 end
    return woven and 1 or look[field]
end

function Fields.set(look, id, value)
    local slot, zone, part = Fields.split(id)
    local choices, field, woven = finish(look, slot), pattern(look, slot)
    local choice = choices[zone] or {color = 0, cloth = zone == "main" and woven or 1}
    if zone == "main" and woven then look[field] = 1 end
    if part == "color" then choice.color = value - 1 end
    if part == "cloth" then choice.cloth = value end
    if part == "print" then look[field] = value end
    choices[zone] = choice
    look[Finish.field[slot]] = Finish.encode(choices)
end

return Fields
