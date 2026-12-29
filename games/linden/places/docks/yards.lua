local Buckets = require("engine.world.buckets")
local Seats = require("games.linden.seats")
local Site = require("games.linden.places.docks.site")
local Ground = require("games.linden.places.docks.ground")
local Yards = {sites = {}, venues = {}}
local centres, solids, seats = Buckets.new(48), Buckets.new(48), Buckets.new(48)

-- The centre owns the mesh at every detail level. Shared walls must collide from either tile.
for _, target in ipairs(require("games.linden.places.docks")) do
    local model = require("games.linden.places.docks." .. target.id)
    local site = Site.new(target, model)
    model.build(site)
    Yards.sites[target.id] = site
    Yards.venues[#Yards.venues + 1] = Ground.venue(target)
    centres:add(site, site.x+24, site.z+24, site.x+24, site.z+24)
    for _, b in ipairs(site.boxes) do
        solids:add(b, b.x+24-b.w/2, b.z+24-b.d/2, b.x+24+b.w/2, b.z+24+b.d/2)
    end
    for _, s in ipairs(site.seats) do seats:add(s, s.x+24, s.z+24, s.x+24, s.z+24) end
end

function Yards.populate(cell)
    local x, z = cell.x, cell.z
    local list = centres:at(x,z)
    if list then cell.dock = list[1] end
    local boxes = solids:at(x,z)
    if boxes then
        for _, b in ipairs(boxes) do cell.solids[#cell.solids+1] = b end
    end
    local positions = seats:at(x,z)
    if positions then
        for _, s in ipairs(positions) do Seats.add(cell, s.x-x, s.z-z, s.yaw) end
    end
end

return Yards
