local Buckets = require("engine.world.buckets")
local cover = Buckets.new(48)
local Grounds = {sites = {}}
local abs, min, max = math.abs, math.min, math.max

-- Local +Z leads back to the road. Only the entrance strip and working yards are paved.
local plots = {
    saege  = {half = 18, back = 34, path = 20, yard = 15, depth = 30},
    rast   = {half = 11, back = 16, path = 14, yard = 8,  depth = 12},
    wabe   = {half = 14, back = 22, path = 34, yard = 5,  depth = 18},
    farn   = {half = 18, back = 32, path = 10, yard = 2,  depth = 24},
    quelle = {half = 22, back = 32, path = 10, yard = 5,  depth = 27},
}

local function patch(target, width, back, front, ground, right)
    local s, c = math.sin(target.yaw), math.cos(target.yaw)
    local offset, half = (front-back)/2, (front+back)/2
    local x = target.x - s*offset + c*(right or 0)
    local z = target.z + c*offset + s*(right or 0)
    local rx, rz = abs(c)*width + abs(s)*half, abs(s)*width + abs(c)*half
    local site = {target = target, x = x, z = z, rx = rx, rz = rz, ground = ground}
    cover:add(site, x-rx, z-rz, x+rx, z+rz)
    return site
end

for _, target in ipairs(require("games.linden.places.woodland")) do
    local p = plots[target.id]
    p.target = target
    patch(target, target.id == "saege" and 4 or 2, p.depth, p.path, "town")
    if p.yard > 2 then patch(target, p.yard, p.depth, -4, "town") end
    if target.id == "quelle" then patch(target, 5.5, 11, -4, "town", 9) end
    Grounds.sites[#Grounds.sites+1] = patch(target, p.half, p.back, 4, "garden")
end

function Grounds.surface(x, z)
    local list = cover:at(x, z)
    if list then
        for _, p in ipairs(list) do
            if abs(x-p.x) <= p.rx and abs(z-p.z) <= p.rz then return p.ground end
        end
    end
end

function Grounds.grade(platform, natural)
    for _, site in ipairs(Grounds.sites) do
        platform(site.x, site.z, site.rx*2, site.rz*2, natural(site.x, site.z), 32)
    end
end

-- Keep the stage level. The spectators and their feet follow the same gently rising bowl.
local theatre = plots.farn.target
function Grounds.ranks(x, z, y)
    local u, v = x-theatre.x, theatre.z+20-z
    if abs(u) > 18 or v < 0 or v > 18 then return y end
    local r = math.sqrt(u*u + v*v)
    return y + .105 * max(0, min(r-5, 8, (18-r)*1.6, v*1.6))
end

function Grounds.paths(add)
    local kiosk, clinic, stage = plots.rast.target, plots.quelle.target, plots.farn.target
    local stop = kiosk.x + plots.rast.path
    add("trail", "Alter Kurweg", {
        -1560,-1506, -1550,-1590, -1490,-1690, -1510,-1820, stop,-1910, stop,-2030,
        -1510,-2110, -1430,-2140, -1420,-2240, -1260,-2340, -1190,-2490,
        -1120,-2560, clinic.x,-2680, clinic.x,clinic.z+plots.quelle.path,
    })
    add("trail", "Farnstieg", {
        -1740,-440, -1730,-330, -1660,-218, -1710,-62, -1650,64, -1640,190,
        -1740,295, -1770,366, stage.x,490, stage.x,stage.z-plots.farn.path,
    })
end

return Grounds
