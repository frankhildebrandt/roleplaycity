local Buckets = require("engine.world.buckets")
local Stations = require("games.linden.island.stations")
local Terrain = require("games.linden.island.terrain")
local Parts = {mast = -9, clearance = 4.4}
local owners, obstacles = Buckets.new(48), Buckets.new(48)

-- Each visible fixture uses its collider's local centre and bottom edge.
local function part(kind, x, y, z, w, h, d)
    Parts[#Parts+1] = {kind = kind, x = x, y = y, z = z, w = w, h = h, d = d}
    return Parts[#Parts]
end

Parts.priceBoard = part("mast", Parts.mast, 0, 0, 3.28, 8.6, 3.1)
part("roof", 7.8, Parts.clearance, 0, 24, 1.8, 13.6)
part("workshop", 17.4, 0, 0, 4.8, 4.5, 12.4)
part("tyres", 14.72, 0, 3.85, 0.82, 1.54, 2.64)
for i, kind in ipairs(Stations.lanes) do
    local x = (i-1.5)*Stations.spacing
    part("island", x, 0, 0, 1.2, 0.16, 7.4)
    part(kind, x, 0.16, 0, 1.04, 2.36, 3.7)
    for sign = -1, 1, 2 do
        part("post", x, 0.16, sign*2.85, 0.48, Parts.clearance-0.16, 0.48)
    end
end

-- Mesh, lettering and lighting have one owner. Cross-boundary solids belong to both cells.
for _, site in ipairs(Stations.list) do
    site.y = Terrain.height(site.x, site.z)
    owners:add(site, site.x+24, site.z+24, site.x+24, site.z+24)
    for _, p in ipairs(Parts) do
        local x, z = Stations.point(site, p.x, p.z)
        local w, d = p.w, p.d
        if site.s == 1 then w, d = d, w end
        local box = {
            volume = true, station = site, kind = p.kind, x = x, z = z,
            y = site.y + p.y, w = w, h = p.h, d = d,
        }
        obstacles:add(box, x+24-w/2, z+24-d/2, x+24+w/2, z+24+d/2)
    end
end

function Parts.populate(cell)
    local list = owners:at(cell.x, cell.z)
    if list then cell.station = list[1] end
    local boxes = obstacles:at(cell.x, cell.z)
    if not boxes then return end
    for _, box in ipairs(boxes) do cell.solids[#cell.solids+1] = box end
end

return Parts
