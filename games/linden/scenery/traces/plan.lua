local Terrain = require("games.linden.island.terrain")
local buildings = require("games.linden.island.buildings")
local catalog = require("games.linden.scenery.traces.catalog")
local Plan = {}
Plan.__index = Plan

function Plan.new()
    return setmetatable({}, Plan)
end

-- Metres and degrees, like a placement group. Resolve heights and rotations once at map load.
function Plan:group(name, x, z, angle, level, host)
    local yaw = math.rad(angle or 0)
    local c, s = math.cos(yaw), math.sin(yaw)
    return function(id, dx, dz, turn, lift)
        local u, v = x + dx*c + dz*s, z + dz*c - dx*s
        local y = level or Terrain.height(u, v)
        local item = {
            name = name, id = id, host = host, x = u, y = y + (lift or 0), z = v,
            yaw = yaw + math.rad(turn or 0), draw = assert(catalog[id], "Unknown trace " .. id).draw,
        }
        self[#self+1] = item
        return item
    end
end

local function building(x, z)
    for _, b in ipairs(buildings) do
        if b.x == x and b.z == z then return b end
    end
    error(("No building at %.2f / %.2f"):format(x,z))
end

-- Distance from the centre to the cladding. The solid extends beyond it on every side.
local depths = {house = 0.4, chalet = 0.4, block = 0.435, depot = 0.455, barn = 0.46, clock = 0.43}

function Plan:wall(name, x, z, back)
    local b = building(x, z)
    local s = back and -b.facing or b.facing
    local depth = b.d * assert(depths[b.kind])
    return self:group(name, x, z + s*depth, s == 1 and 0 or 180, b.y, b)
end

-- Homes.block centres each slab on the window and raises its walking surface by half its thickness.
function Plan:balcony(name, x, z, side, floor)
    local b = building(x, z)
    assert(b.kind == "block")
    local rise = b.h - (b.seed%3 == 0 and 1.6 or 3.2) - 3.8
    local floors = math.floor(rise/3 + 0.5)
    assert((side == 1 or side == -1) and floor%1 == 0 and floor >= 1 and floor <= floors, "No such balcony")
    local step = rise / floors
    local column = side * (b.seed%2 + 1) * b.w * 0.92 * 0.189
    local y = b.y + 3.8 + (floor-0.5)*step - 1.05 + 0.095
    return self:group(name, x + b.facing*column, z + b.facing*b.d*0.435, b.facing == 1 and 0 or 180, y, b)
end

return Plan
