local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Floors = require("games.linden.placements.polizei.etagen")

-- A bathroom wall covers the foot of the rear twin. Enter that bed from the aisle.
return function(world, bed)
    local floor = math.floor((bed.item.y - world:height(bed.x, bed.z)) / Floors.pitch + 0.5)
    local layer = Levels.view(world, floor)
    local fx, fz = bed:point(0, bed.halfLength + 0.45)
    local beside = layer:blocked(fx, fz, Game.radius)
    local function edge(offset)
        if beside then return bed.halfWidth + 0.45, offset end
        return offset, bed.halfLength + 0.45
    end
    return floor, edge, beside
end
