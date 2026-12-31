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

-- Foot traffic bevels the 147 mm tread. Coarse aggregate shows through the riser.
local function nosing(k, x, z)
    local l, r = x-0.179, x+0.166
    k:tri(l,0.154,z-0.01, r,0.154,z-0.008, x-0.095,0.151,z-0.093, worn)
    k:tri(x-0.095,0.151,z-0.093, r,0.154,z-0.008, x+0.036,0.151,z-0.063, worn)
    k:tri(l,0.154,z-0.01, l,0.143,z, r,0.143,z, grit)
    k:tri(l,0.154,z-0.01, r,0.143,z, r,0.154,z-0.008, worn)
    k:tri(l,0.143,z, x-0.059,0.091,z, x+0.028,0.143,z, grit)
    k:tri(x-0.059,0.091,z, x+0.053,0.121,z, x+0.028,0.143,z, stone)
    k:tri(x+0.028,0.143,z, x+0.053,0.121,z, r,0.143,z, worn)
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
    if weathered then nosing(k, x+side*(0.1+seed%7*0.044), z+0.456) end
end
