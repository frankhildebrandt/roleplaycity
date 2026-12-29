local Buildings = require("games.linden.scenery.buildings")
local Plan = require("games.linden.island.streets.plan")
local Terrain = require("games.linden.island.terrain")
local owns = require("games.linden.scenery.owns")
local height = Terrain.sampler()

local covers = {}
for _, r in ipairs(Plan.roads) do
    if r.cover then
        local x, z = Plan.point(r, r.cover[1], r.cover[2])
        covers[#covers + 1] = {x = x, z = z}
    end
end

-- Everything on the loaded tiles that gives off smoke or steam. Six numbers for each: place, colour, power and the
-- width of the opening. Cells and venues can bring their own list. About every fourth chimney has a fire below it.
return function(tiles)
    local list = {}
    local function add(x, y, z, color, power, width)
        for _, value in ipairs({x, y, z, color, power, width}) do list[#list + 1] = value end
    end
    local function known(plumes)
        for _, p in ipairs(plumes or {}) do add(p.x, p.y, p.z, p.color, p.power, p.width) end
    end
    for _, tile in pairs(tiles) do
        local cell = tile.cell
        known(cell.plumes)
        for _, b in ipairs(cell.buildings or {}) do
            local x, y, z = Buildings.flue(b)
            if x and math.floor(b.seed / 5) % 4 == 0 then add(cell.x + x, y, cell.z + z, 0xc4c5c6, 0.34, 0.5) end
        end
        for _, cover in ipairs(covers) do
            if owns(cell, cover) then add(cover.x, height(cover.x, cover.z), cover.z, 0xf1f3f4, 0.32, 0.5) end
        end
        for _, site in ipairs(cell.venues or {}) do
            if owns(cell, site) then known(site.plumes) end
        end
    end
    return list
end
