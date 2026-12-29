local stops = require("games.linden.places.cape")
local Plan = {sites = {}}

-- Each entrance faces local +Z, fourteen metres from the tile centre to the arrival.
-- Start each trail at the verge so that its gravel leaves the road surface intact.
local plans = {
    stern = {
        trail = "Sternstieg", route = {-1056,-4728.45}, rise = -0.5,
        width = 18, depth = 22, blend = 18, yard = {-6, -6, 6, 6},
    },
    seefunk = {
        trail = "Peilweg", route = {-980.5,-6268.4, -894,-6237, -778,-6257, -686,-6225, -549,-6236, -528,-6251},
        width = 28, depth = 20, blend = 14, yard = {-6, -4, 6, 6},
    },
    bergwacht = {
        trail = "Rettungsweg", route = {-2016,-5119.4}, rise = 0.72,
        width = 34, depth = 24, offset = 6, blend = 24, yard = {-6, -8, 20, 8},
    },
    kapelle = {
        trail = "Witwenpfad", route = {-1375,-5824, -1439,-5796, -1531,-5821, -1626,-5792, -1632,-5820},
        width = 26, depth = 24, blend = 24, yard = {-4, -6, 4, 6},
    },
    schiefer = {
        trail = "Alter Bremsberg", route = {-2496,-4787.9}, rise = 0.85,
        width = 34, depth = 28, blend = 26, yard = {-14, -8, 14, 10}, ledge = 10.36,
    },
}

for _, target in ipairs(stops) do
    local site = plans[target.id]
    site.target, site.facing = target, math.cos(target.yaw)
    site.x, site.z = target.x, target.z - 14*site.facing
    site.cx = site.x + (site.offset or 0)*site.facing
    Plan.sites[#Plan.sites + 1] = site
end

function Plan.trails(add)
    for _, site in ipairs(Plan.sites) do
        local points = {unpack(site.route)}
        points[#points+1], points[#points+2] = site.x, site.z + 10*site.facing
        add("trail", site.trail, points)
    end
end

-- Cut the three hillside yards into the slope after fixing the road profiles.
function Plan.grade(platform, natural, lanes)
    for _, site in ipairs(Plan.sites) do
        local level = natural(site.target.x, site.target.z)
        if site.rise then
            local _, line, t = lanes.nearest(site.route[1], site.route[2], true)
            level = line.road.grade(line.start+t) + site.rise
            platform(site.x, (site.z+site.route[2])/2, 8, math.abs(site.z-site.route[2]), level, 12)
        end
        platform(site.cx, site.z, site.width, site.depth, level, site.blend)
        if site.ledge then
            platform(site.cx, site.z-23*site.facing, 23, 21, level+site.ledge, 5)
        end
    end
end

function Plan.pave(pave)
    for _, site in ipairs(Plan.sites) do
        local x, z, s = site.x, site.z, site.facing
        local left, back, right, front = unpack(site.yard)
        if s < 0 then left, back, right, front = -right, -front, -left, -back end
        pave(x+left, z+back, x+right, z+front)
        pave(x-2, z+math.min(0, 12*s), x+2, z+math.max(0, 12*s))
    end
end

return Plan
