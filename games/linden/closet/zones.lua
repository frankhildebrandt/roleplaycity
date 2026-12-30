local bit = require("bit")
local digits = require("games.linden.closet.zone_table")

-- Which cuts carry a trim, an accent, fittings or a replaceable applique.
local Zones = {}
local flags = {main = 1, trim = 2, accent = 4, metal = 8}

function Zones.has(slot, cut, part)
    local row = digits[slot]
    local digit = row and tonumber(row:sub(cut, cut), 16) or 0
    return flags[part] ~= nil and bit.band(digit, flags[part]) ~= 0
end

function Zones.allows(slot, cut, part, choice)
    return Zones.has(slot, cut, part)
end

return Zones
