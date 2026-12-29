local arrivals = require("games.linden.places.asphalt")
local Plan = {}
local sizes = {
    gleishaken = {w = 24, d = 22, setback = 8, road = 10},
    betonbucht = {w = 36, d = 24, setback = 8, road = 15},
    tiefgang = {w = 36, d = 26, setback = 6, road = 12, drive = 11},
    spruehwerft = {w = 26, d = 20, setback = 12, road = 17},
    reststrom = {w = 18, d = 18, setback = 10, road = 16},
}

-- Local X points right along the frontage. Depth grows away from the road.
function Plan.point(site, x, depth)
    return site.x + site.c*x + site.s*depth, site.z + site.s*x - site.c*depth
end

for i, target in ipairs(arrivals) do
    local site = sizes[target.id]
    site.target = target
    site.c, site.s = math.floor(math.cos(target.yaw)+.5), math.floor(math.sin(target.yaw)+.5)
    site.x, site.z = target.x + site.s*site.setback, target.z - site.c*site.setback
    site.yaw = -math.deg(target.yaw)
    site.cx, site.cz = Plan.point(site, 0, site.d/2)
    site.rx = (math.abs(site.c)*site.w + math.abs(site.s)*site.d)/2
    site.rz = (math.abs(site.s)*site.w + math.abs(site.c)*site.d)/2
    Plan[i] = site
end

-- The two-metre grid needs a margin around the level decks and the painted approaches.
function Plan.pave(pave)
    for _, site in ipairs(Plan) do
        local x, z = site.cx, site.cz
        pave(x-site.rx-2, z-site.rz-2, x+site.rx+2, z+site.rz+2)
        local u, v = Plan.point(site, 0, -site.setback-site.road)
        local half = site.drive or 4
        local w, d = math.abs(site.c)*half, math.abs(site.s)*half
        pave(math.min(site.x,u)-w, math.min(site.z,v)-d, math.max(site.x,u)+w, math.max(site.z,v)+d)
    end
end

function Plan.level(platform, natural)
    for _, site in ipairs(Plan) do
        platform(site.cx, site.cz, site.rx*2+4, site.rz*2+4, natural(site.cx, site.cz), 12)
    end
end

return Plan
