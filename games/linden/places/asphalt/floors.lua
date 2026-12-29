local Plan = require("games.linden.places.asphalt.plan")
local pads = require("engine.world.buckets").new(32)
local abs, min, max = math.abs, math.min, math.max
local Floors = {}
local pitX, pitZ
local epsilon = 1e-6

-- A world-to-local round trip can land just short of the leading edge of a tread.
local function steps(distance, count, run, rise)
    return min(count, max(0, math.floor((distance+epsilon)/run)+1)) * rise
end

function Floors.gleishaken(x, d)
    if abs(x) <= 3.6 and d >= 6.4-epsilon and d <= 13.6+epsilon then return .68 end
    if abs(x) <= .9 and d < 6.4 then return steps(d-5.44, 3, .32, .17) end
    return 0
end

function Floors.betonbucht(x, d)
    local u = abs(x)
    if u <= 8 and d >= 16 and d <= 22 then
        local row = min(2, math.floor((d-16)/2))
        return row*.32 + steps(d-16-row*2, 2, .36, .16)
    end
    if u >= 10 and u <= 15.7 and abs(d-9.5) <= 3.8 then
        return 2.1 * min(1, (u-10)/4.2)^2
    end
    if u < 5 and abs(d-9.5) <= 1.5 then return .78 * min(1, (5-u)/2.6) end
    return 0
end

function Floors.tiefgang(x, d)
    if abs(x-10) < .72 and d >= 10 and d < 19 then return -steps(d-10, 8, .32, .18) end
    return 0
end

function Floors.spruehwerft(x, d)
    if abs(x-10) <= 1 and d <= 17 then return steps(d-4.4, 10, .36, .18) end
    return 0
end

function Floors.reststrom(x, d)
    if abs(x) <= 3.6 and d >= 8.6-epsilon and d <= 12.6+epsilon then return .51 end
    if abs(x) <= 1 and d < 8.6 then return steps(d-7.92, 2, .34, .17) end
    return 0
end

for _, site in ipairs(Plan) do
    pads:add(site, site.cx-site.rx, site.cz-site.rz, site.cx+site.rx, site.cz+site.rz)
    if site.target.id == "tiefgang" then pitX, pitZ = Plan.point(site, 10, 14) end
end

function Floors.rise(x, z)
    local list = pads:at(x, z)
    if not list then return 0 end
    for _, site in ipairs(list) do
        if abs(x-site.cx) <= site.rx and abs(z-site.cz) <= site.rz then
            local u, v = x-site.x, z-site.z
            return Floors[site.target.id](site.c*u+site.s*v, site.s*u-site.c*v)
        end
    end
    return 0
end

-- Lower only the buried terrain mesh under the slotted forecourt slab.
function Floors.excavation(x, z)
    if abs(x-pitX) <= 2 and abs(z-pitZ) <= 6 then return -1.6 end
    return 0
end

return Floors
