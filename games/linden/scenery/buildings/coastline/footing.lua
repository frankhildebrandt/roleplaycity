local Store = require("games.linden.scenery.buildings.coastline.store")
local Materials = require("games.linden.scenery.materials")
local stone = Materials.concrete + 0x9b8b73

-- A short splayed stone throws water off the foot of the jamb. The back and
-- bottom are buried in the existing plinth and the sloping apron.
local function fillet(k, x, z, length)
    local a, b = math.min(x, x+length), math.max(x, x+length)
    local l, r, t = a+0.045, b-0.045, z+0.086
    k:tri(a,0.115,z, l,0.074,t, r,0.074,t, stone)
    k:tri(a,0.115,z, r,0.074,t, b,0.115,z, stone)
    k:tri(l,-0.08,t, r,-0.08,t, r,0.074,t, stone)
    k:tri(l,-0.08,t, r,0.074,t, l,0.074,t, stone)
    k:tri(a,-0.08,z, l,-0.08,t, l,0.074,t, stone)
    k:tri(a,-0.08,z, l,0.074,t, a,0.115,z, stone)
    k:tri(b,-0.08,z, b,0.115,z, r,0.074,t, stone)
    k:tri(b,-0.08,z, r,0.074,t, r,-0.08,t, stone)
end

-- One worn patch folds over the 147 mm tread and breaks into the riser.
local function nosing(k, x, z)
    local y = 0.152
    k:tri(x-0.179,y,z, x+0.166,y,z, x-0.095,y,z-0.093, 0xcbb99a)
    k:tri(x-0.095,y,z-0.093, x+0.166,y,z, x+0.036,y,z-0.063, 0xd7c8aa)
    k:tri(x-0.179,y,z, x-0.059,0.091,z, x+0.028,y,z, 0xb5a184)
    k:tri(x-0.059,0.091,z, x+0.053,0.121,z, x+0.028,y,z, 0xa49074)
    k:tri(x+0.028,y,z, x+0.053,0.121,z, x+0.166,y,z, 0xcbb99a)
end

return function(k, p, weathered)
    local seed, z = k.b.seed, p.d/2
    local x = p.floors and Store.entrance(k.b, p.w) or 0
    local side = math.floor(seed/4)%2 == 0 and 1 or -1
    local length = side*(0.67+seed%7*0.05)
    if p.floors then
        fillet(k, x+side*0.91, z+0.193, length)
    elseif p.form == "hip" or p.form == "cape" then
        fillet(k, side*0.74, z+0.06, length)
    end
    if weathered then nosing(k, x+side*(0.1+seed%7*0.044), z+0.453) end
end
