local Atlas = require("games.linden.island.atlas")
local Terrain = require("games.linden.island.terrain")
local Buckets = require("engine.world.buckets")
local Seats = require("games.linden.seats")
local Corners = {sites = require("games.linden.island.corners.plan")}
local approaches = Buckets.new(48)
local abs, min, max = math.abs, math.min, math.max

-- Each yard fits one tile, including the overhangs. Only the footpath extends beyond it.
for _, site in ipairs(Corners.sites) do
    local start = Atlas.targets[site.from]
    local dx, dz = start.x - site.x, start.z - site.z - 5
    site.path = {dx = dx, dz = dz, length2 = dx*dx + dz*dz}
    approaches:add(site, min(site.x, start.x) - 16, min(site.z, start.z) - 16,
                         max(site.x, start.x) + 16, max(site.z, start.z) + 16)
    site.y, site.solids = Terrain.height(site.x, site.z), {}
    for _, part in ipairs(site.parts) do
        local x, z = site.x + part.x, site.z + part.z
        local foot = part.y == 0 and 0.12 or 0
        if part.kind == "bench" then
            site.bench = part
            part.y = Terrain.height(x, z) - site.y
        end
        site.solids[#site.solids + 1] = {
            x = x, z = z, y = site.y + part.y - foot,
            w = part.w, h = part.h + foot, d = part.d, volume = true,
        }
    end
end

-- Fan out towards the travel stop so the outer arrival slots have a clear approach too.
function Corners.clear(x, z, radius)
    local nearby = approaches:at(x, z)
    if not nearby then return true end
    for _, site in ipairs(nearby) do
        local u, v, path = x - site.x, z - site.z, site.path
        if abs(u) < 7.5 + radius and abs(v) < 5.5 + radius then return false end
        v = v - 5
        local t = max(0, min(1, (u*path.dx + v*path.dz) / path.length2))
        if (u - t*path.dx)^2 + (v - t*path.dz)^2 < (1.75 + 5.5*t + radius)^2 then return false end
    end
    return true
end

function Corners.populate(cell)
    for _, site in ipairs(Corners.sites) do
        local x, z = site.x - cell.x, site.z - cell.z
        if abs(x) < 24 and abs(z) < 24 then
            cell.corner = site
            for _, solid in ipairs(site.solids) do cell.solids[#cell.solids + 1] = solid end
            for side = -1, 1, 2 do
                Seats.add(cell, x + site.bench.x + side*0.56, z + site.bench.z + 0.04, math.pi)
            end
        end
    end
end

return Corners
