local arrivals = require("games.linden.places.summer")
local areas = require("engine.world.buckets").new(48)
local Grounds = {}

-- Depth towards the sea and half the frontage along the coast, in metres.
local sizes = {
    trau = {18, 8}, kino = {22, 10}, surf = {14, 10}, segelbar = {14, 14}, putt = {20, 12},
}

for _, site in ipairs(arrivals) do
    local depth, side = unpack(sizes[site.id])
    local plot = {site = site, left = site.x-8, right = site.x+depth, side = side}
    areas:add(plot, plot.left-24, site.z-side-24, site.x+60, site.z+side+24)
end

-- Keep the existing road grades. Blend each terrace back into the dunes on all four sides.
function Grounds.grade(platform, height)
    for _, site in ipairs(arrivals) do
        local depth, side = unpack(sizes[site.id])
        local x = site.x + depth/2
        platform(x, site.z, depth+4, side*2+4, height(x, site.z), 16)
    end
end

-- Let irregular tongues of sand meet the natural beach beyond each terrace.
function Grounds.sand(x, z)
    local list = areas:at(x, z)
    if not list then return end
    for _, p in ipairs(list) do
        local u, v = (x-p.site.x-16)/34, (z-p.site.z)/(p.side+14)
        if u*u+v*v < 1 + 0.12*math.sin(z/4+x/9) + 0.08*math.sin(x/5-z/12) then return true end
    end
end

function Grounds.at(x, z, margin)
    local list = areas:at(x, z)
    if not list then return end
    for _, p in ipairs(list) do
        if x >= p.left-margin and x <= p.right+margin and math.abs(z-p.site.z) <= p.side+margin then
            return p.site
        end
    end
end

return Grounds
