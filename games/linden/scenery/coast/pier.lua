local Materials = require("games.linden.scenery.materials")
local Pier = {}
local oak, tar, plank = Materials.bark + 0x724d37, 0x273440, 0xc49967

local function tyre(k, x, z)
    k:tube(x, 1.4, z, x, 0.96, z, 0.04, 0.04, 4, oak)
    local y, v = 0.38, 0
    for i = 1, 10 do
        local a = i * math.pi / 5
        local dy, dz = 0.38 * math.cos(a), 0.38 * math.sin(a)
        k:tube(x, 0.71 + y, z + v, x, 0.71 + dy, z + dz, 0.127, 0.127, 5, tar)
        y, v = dy, dz
    end
end

-- The shore end meets the bank 1.3 m above sea level. The closed gate marks the limit of travel.
function Pier.deck(k, site)
    k:box(0, 1.06, 0, 3.45, 0.34, 23, oak)
    if k.detail == 0 then
        for i = 1, 46 do
            k:box(0, 1.28, i * 0.5 - 11.75, 3.5, 0.11, 0.485, i % 3 == 1 and 0xb48a62 or plank)
        end
    else
        k:box(0, 1.28, 0, 3.5, 0.11, 23, plank)
    end
    for side = -1, 1, 2 do
        local x = side * 1.72
        for i = -3, 3 do
            local z = i * 3.75
            k:tube(x, -1.75, z, x, 2.34, z, 0.17, 0.15, 7, oak)
            k:tube(x, 2.24, z, x, 2.39, z, 0.17, 0.17, 7, k.cream)
        end
        k:box(x, 2.13, 0, 0.1, 0.11, 22.56, plank)
        k:box(x, 1.72, 0, 0.08, 0.09, 22.56, oak)
        if k.detail == 0 then
            for i = -2, 2 do tyre(k, side * 1.81, i * 3.75 + 1.6) end
        end
    end
    k:box(0, 1.92, 11.31, 3.45, 0.73, 0.16, site.color)
    k:box(0, 2.31, 11.31, 3.45, 0.1, 0.17, k.cream)
    if k.detail > 1 then return end
    for i = -2, 2 do k:box(i * 0.58, 1.91, 11.4, 0.28, 0.64, 0.045, k.cream) end
    k:lifeRing(0, 1.92, 11.52)
end

return Pier
