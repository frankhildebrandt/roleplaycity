local buildings = require("games.linden.island.buildings")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Store = require("games.linden.scenery.buildings.coastline.store")
local block = require("games.linden.scenery.buildings.block.grid")

-- The early skyline models have a single entrance, except for the loading bays and market arches.
-- Each pair gives the wall depth as a fraction of the footprint and the width of the landing.
local fronts = {
    house = {0.4, 2.34}, chalet = {0.4, 2.34}, block = {0.435, 2.94}, barn = {0.46, 6.4},
    lighthouse = {0.474, 2.52}, mill = {0.4, 3.32}, clock = {0.43, 4.52}, terminal = {0.355, 3.68},
    hall = {0.45, 3.74, bays = 2, spacing = 0.97*0.194},
    depot = {0.455, 5.84, bays = 1, spacing = 0.96/3},
}

local function entrance(b, dx, dz, offset, inset, width, rear)
    return {
        x = b.x + dx*b.w/2 + dz*offset, z = b.z + dz*b.d/2 - dx*offset, dx = dx, dz = dz,
        inset = inset, width = width, rear = rear, building = b,
    }
end

-- Blocks of flats have a second door to the courtyard. At some of them that is the side of the main street, farther away
-- than the back lane of a terrace.
local function courtyard(b)
    local door = entrance(b, 0, -b.facing, block.rear*b.w, b.d*(1-block.depth)/2, 1.86, true)
    door.reach = 14
    return door
end

-- The centre of a shop window bay is not necessarily the centre of its entrance.
local function row(b, visit)
    local w, d = Frame.size(b)
    local dx, dz = b.yaw == 90 and b.facing or 0, b.yaw == 90 and 0 or b.facing
    local inset = ((b.yaw == 90 and b.w or b.d) - d) / 2
    local offset = b.name and Store.entrance(b, w) or 0
    local width = b.style == "warehouse" and w*0.56 + 0.54 or b.name and 2.18 or 1.98
    visit(entrance(b, dx, dz, offset, inset, width))
    visit(entrance(b, -dx, -dz, 0, inset, 1.86, true))
end

return function(visit)
    for _, b in ipairs(buildings) do
        local f = fronts[b.kind]
        if f then
            local n = f.bays or 0
            for i = -n, n do
                local offset = i*b.w*(f.spacing or 0)
                visit(entrance(b, 0, b.facing, offset, b.d*(0.5-f[1]), f[2]))
            end
            if b.kind == "block" then visit(courtyard(b)) end
        elseif b.kind == "captain" or b.kind == "frontage" or b.kind == "terrace" then
            row(b, visit)
        end
    end
end
