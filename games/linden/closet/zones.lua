local bit = require("bit")
local digits = require("games.linden.closet.zone_table")
local Motifs = require("games.linden.closet.motifs")
local Ornaments = require("games.linden.closet.ornaments")
local places = require("games.linden.closet.place_table")

-- Which cuts carry a trim, an accent, fittings or a replaceable applique.
local Zones = {}
local flags = {main = 1, trim = 2, accent = 4, metal = 8}
local spots = {chestL = 1, chestR = 2, front = 4, back = 8}

local function marked(row, cut, flag)
    local digit = row and tonumber(row:sub(cut, cut), 16) or 0
    return bit.band(digit, flag) ~= 0
end

function Zones.has(slot, cut, part)
    if flags[part] then return marked(digits[slot], cut, flags[part]) end
    return Ornaments.area(part, slot, cut) ~= nil or marked(places[slot], cut, spots[part])
end

-- Report whether a place takes this motif. Only an applique that is there can be left off.
function Zones.takes(slot, cut, place, motif)
    if motif == Motifs.index.none then return Ornaments.area(place, slot, cut) ~= nil end
    return Motifs.fits(motif, place) and marked(places[slot], cut, spots[place])
end

function Zones.allows(slot, cut, part, choice)
    if flags[part] then return Zones.has(slot, cut, part) end
    return Zones.takes(slot, cut, part, choice.motif)
end

return Zones
