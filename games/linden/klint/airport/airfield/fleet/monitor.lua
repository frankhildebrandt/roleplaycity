local M = require("games.linden.scenery.materials")
local Parts = require("games.linden.klint.airport.airfield.fleet.parts")
local red = M.iron+0x9e3024

-- The roof monitor turns on a flanged base. Its barrel rests in a rubber cradle above the cab.
return function(k)
    local far = k.detail>1
    local sides = k.detail==0 and 10 or far and 3 or 5
    k:post(0,3.03,0.98,0.17,0.36,Parts.iron,0.13,sides)
    k:tube(0,3.4,0.8,0,3.5,2.6,0.095,0.08,sides,red)
    k:tube(0,3.5,2.58,0,3.52,2.98,0.075,0.115,sides,Parts.iron)
    if far then return end
    k:rod(-0.15,3.4,0.98,0.15,3.4,0.98,0.12,Parts.iron,sides)
    k:box(0,3.27,2.3,0.09,0.28,0.09,Parts.iron)
    Parts.block(k,0,3.4,2.3,0.26,0.07,0.13,Parts.rubber,0.02)
    if k.detail>0 then return end
    k:post(0,3.04,0.98,0.25,0.05,Parts.zinc,0.25,sides)
    k:rod(0,3.4,1.42,0,3.436,1.47,0.108,Parts.steel,10)
    k:rod(-0.2,3.47,0.72,0.2,3.47,0.72,0.016,Parts.steel,5)
    k:rod(0,3.518,2.975,0,3.5205,2.988,0.09,Parts.seal,8)
end
