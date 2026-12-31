local Store = require("games.linden.scenery.buildings.coastline.store")
local Materials = require("games.linden.scenery.materials")
local stone = Materials.concrete + 0x9b8b73
local worn = Materials.concrete + 0xcbb99a
local grit = Materials.concrete + 0xb5a184

-- A short splayed stone throws water off the foot of the jamb. Only the outer
-- end is exposed. The other end runs into the shop pier or the doorstep.
local function fillet(k, x, z, length)
    local a, b = math.min(x, x+length), math.max(x, x+length)
    local l, r, t = a+0.052, b-0.038, z+0.086
    k:tri(a,0.115,z, l,0.069,t, r,0.074,t, stone)
    k:tri(a,0.115,z, r,0.074,t, b,0.115,z, stone)
    k:tri(l,-0.08,t, r,-0.08,t, r,0.074,t, stone)
    k:tri(l,-0.08,t, r,0.074,t, l,0.069,t, stone)
    if length < 0 then
        k:tri(a,-0.08,z, l,-0.08,t, l,0.069,t, stone)
        k:tri(a,-0.08,z, l,0.069,t, a,0.115,z, stone)
    else
        k:tri(b,-0.08,z, b,0.115,z, r,0.074,t, stone)
        k:tri(b,-0.08,z, r,0.074,t, r,-0.08,t, stone)
    end
end

-- The chipped nosing tapers into the 147 mm tread and the riser along its entire perimeter.
local function nosing(k, x, z)
    local l, r, back = x-0.179, x+0.166, z-0.001
    local a, b, c, d = x-0.11, x+0.087, x-0.121, x+0.074
    k:tri(l,0.146,back, a,0.152,z-0.004, x-0.095,0.146,z-0.094, worn)
    k:tri(a,0.152,z-0.004, b,0.151,z-0.003, x-0.095,0.146,z-0.094, worn)
    k:tri(x-0.095,0.146,z-0.094, b,0.151,z-0.003, x+0.036,0.146,z-0.054, worn)
    k:tri(b,0.151,z-0.003, r,0.146,back, x+0.036,0.146,z-0.054, grit)
    k:tri(l,0.146,back, c,0.143,z+0.005, a,0.152,z-0.004, grit)
    k:tri(a,0.152,z-0.004, c,0.143,z+0.005, d,0.144,z+0.006, grit)
    k:tri(a,0.152,z-0.004, d,0.144,z+0.006, b,0.151,z-0.003, worn)
    k:tri(b,0.151,z-0.003, d,0.144,z+0.006, r,0.146,back, grit)
    k:tri(l,0.146,back, x-0.059,0.091,back, c,0.143,z+0.005, stone)
    k:tri(c,0.143,z+0.005, x-0.059,0.091,back, d,0.144,z+0.006, grit)
    k:tri(x-0.059,0.091,back, x+0.053,0.121,back, d,0.144,z+0.006, stone)
    k:tri(d,0.144,z+0.006, x+0.053,0.121,back, r,0.146,back, worn)
end

return function(k, p, weathered)
    local seed, z = k.b.seed, p.d/2
    local x = p.floors and Store.entrance(k.b, p.w) or 0
    local side = math.floor(seed/4)%2 == 0 and 1 or -1
    local length = side*(0.67+seed%7*0.05)
    if p.floors then
        fillet(k, x+side*0.91, z+0.193, length)
    elseif p.form == "hip" or p.form == "cape" then
        fillet(k, side*0.71, z+0.06, length)
    end
    if weathered then nosing(k, x+side*(0.1+seed%7*0.044), z+0.448) end
end
