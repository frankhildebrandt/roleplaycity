local Garages = require("games.linden.island.gardens.garages")
local Sections = require("games.linden.island.streets.sections")
local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local pitch, depth = Garages.pitch, Garages.depth

-- Follow even a curved verge. At a lowered kerb the public footway already covers the last stretch.
local function edge(site, x)
    if site.row.kerb then return site.row.kerb - Sections.width end
    local length = 0
    for _ = 1, 4 do
        length = length + Lanes.nearest(site:point(x, length)) - 0.045
    end
    return length
end

-- Keep the beams level above the high end of the slab. The footings continue below the low end.
local function foundation(site, width, height)
    local level = site.y
    local nx, nz = math.ceil(width), math.ceil(depth)
    for i = 0, nx do
        for j = 0, nz do
            level = math.max(level, height(site:point(width*i/nx-pitch/2, -depth*j/nz)))
        end
    end
    return level
end

-- A constant height at all surrounding grid vertices makes every triangle in the apron level.
local function level(site, height)
    local p, step = site.plot, Terrain.step
    for i = math.floor((p.x-p.w/2)/step), math.ceil((p.x+p.w/2)/step) do
        for j = math.floor((p.z-p.d/2)/step), math.ceil((p.z+p.d/2)/step) do
            if math.abs(height(i*step, j*step)-site.y) > 0.001 then return false end
        end
    end
    return true
end

return function(plan)
    for _, row in ipairs(Garages.rows) do
        local site = plan:add("garage", row.x, row.z, row.angle)
        local width, mid = row.roofed*pitch, (row.roofed-1)*pitch/2
        local height = Terrain.sampler(true)
        site.doors = {}
        site.row, site.edge, site.y = row, edge, foundation(site, width, height)
        local reach = 0
        for i = 0, #row.bays*4 do reach = math.max(reach, edge(site, (i/4-0.5)*pitch)) end
        site.plot = site:bounds(row.half, (reach-depth)/2, #row.bays*pitch+0.52, depth+reach+0.46)
        site.flat = level(site, height)
        site:solid(mid, -depth+0.1, width+0.2, 0.2, 3.28, -0.55)
        site:solid(mid, -depth/2, width+0.46, depth+0.4, 0.22, 2.67)
        site:solid(mid, -0.09, width+0.2, 0.18, 0.28, 2.39)
        if row.style == "timber" then
            site:solid(mid, -depth/2, width*0.71, depth, 0.36, 2.89)
            site:solid(mid, -depth/2, width*0.32, depth, 0.52, 3.25)
        end
        for i = 0, row.roofed do
            site:solid((i-0.5)*pitch, -depth/2+0.1, 0.2, depth-0.2, 3.22, -0.55)
            if row.bays[i] == "shut" then
                site:solid((i-1)*pitch, -0.18, pitch-0.2, 0.1, 2.94, -0.55)
            elseif i > 0 then
                -- The door of a garage for rent only stands in the way while it is down.
                local id = row.doors and row.doors[i]
                if id then
                    site:solid((i-1)*pitch, -0.18, pitch-0.2, 0.1, 2.94, -0.55).id = id
                    local x, z = site:point((i-1)*pitch, 0)
                    site.doors[#site.doors+1] = {id = id, bay = i, x = x, z = z}
                end
                site:solid((i-1)*pitch, -1.47, pitch-0.34, 2.49, 0.13, 2.39)
            end
        end
    end
end
