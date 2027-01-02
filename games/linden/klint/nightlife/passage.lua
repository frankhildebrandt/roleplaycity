local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Posters = require("games.linden.scenery.traces.models.posters")
local Patina = require("games.linden.scenery.traces.models.patina")
local steel,iron = M.iron+0x5c5752,M.iron+0x2a292b
local red = 0x18e3312c

-- A walk-up booth behind Ruby Rooms, set back from the mouth of the passage.
local function booths(k,v)
    k:box(0,1.73,0.12,6.91,3.46,0.32,M.iron+v.paint)
    k:box(0,2.95,0.46,6.35,0.84,0.58,v.paint)
    k:box(0,2.55,0.76,6.34,0.042,0.037,red)
    k:box(0,1.25,0.29,1.56,2.5,0.12,0x211d20)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        local x = 1.99*s
        k:box(s*0.84,1.28,0.33,0.065,2.48,0.067,red)
        k:box(x,1.49,0.28,1.87,1.59,0.11,iron)
        k:cord(0.026,red,{x-0.64,1.47,0.36, x-0.31,1.71,0.36, x,1.79,0.36,
            x+0.31,1.71,0.36, x+0.64,1.47,0.36, x+0.31,1.23,0.36,
            x,1.15,0.36, x-0.31,1.23,0.36, x-0.64,1.47,0.36})
        k:loop(x,1.47,0.38,0.19,0.19,0.037,0x18000000+v.ink,true,12)
    end
    k:box(0,1.64,0.36,0.53,0.14,0.029,0x18000000+v.ink)
    k:box(0.54,1.19,0.38,0.05,0.49,0.073,steel)
end

local function backdoor(k)
    k:box(0,1.29,0,1.7,2.58,0.17,iron)
    k:box(0,1.19,0.086,1.46,2.38,0.071,steel)
    k:box(0,2.68,0.18,1.73,0.14,0.61,iron)
    k:box(0,2.59,0.28,0.69,0.069,0.11,red)
    k:box(0,1.61,0.13,0.56,0.17,0.036,iron)
    k:box(-0.49,1.09,0.15,0.26,0.049,0.036,iron)
    if k.detail > 0 then return end
    Posters.druckreste(k:at(1.43,1.16,-0.09))
    Posters.abrisszettel(k:at(1.83,1.37,-0.08))
    Patina.rostfahne(k:at(-1.5,2.07,-0.094))
end

return function(k,site)
    local extent = site.rear-11832
    k:box(0,-0.055,extent/2,17.92,0.153,extent+0.08,M.asphalt+0x39383a)
    if site.booths then booths(k,site.booths)
    elseif k.detail < 2 then backdoor(k) end
    if k.detail > 1 then return end
    k:box(0,3.61,0.05,17.84,0.14,0.16,steel)
    for s = -1,1,2 do
        k:box(s*8.74,1.84,0.05,0.12,3.64,0.16,steel)
        k:box(s*8.74,2.29,0.06,0.35,0.49,0.24,iron)
    end
    local d = extent+12
    k:cord(0.034,iron,{-2.8,5.2,0, -2.72,4.14,d*0.29, -2.63,3.88,d*0.52,
                       -2.48,4.21,d*0.78, -2.3,5.29,d})
    if k.detail > 0 then return end
    Paint.spot(k,0,0.026,extent*0.67+0.04,1.38,0.69,0x282728,{1,0.85,1.22,0.51,0.64,1.16,0.59})
    for i = -4,4 do
        Paint.sheet(k,i*0.109,0.028,extent*0.57,0.058,0.37,iron)
    end
end
