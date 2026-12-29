local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local Props = require("games.linden.scenery.corners.props")
local Posters = require("games.linden.scenery.traces.models.posters")
local Lost = require("games.linden.scenery.traces.models.lost")
local Wagon = {}
local iron, paint, rust = M.iron+0x323837, M.planks+0x974737, M.iron+0x843622

-- Two loaded ends hide the bogies. Only the far sliding door opens onto the bank.
function Wagon.build(site)
    site:box(4,2.4,-4.45, 15.6,3.16,0.15,paint)
    site:box(4,4.03,-6, 16,0.16,3.55,iron)
    for s = -1, 1, 2 do
        site:box(4+4.57*s,2.4,-7.55, 6.46,3.16,0.15,paint)
        site:box(4+5.9*s,1.98,-6, 3.8,3.96,2.95)
        site:box(4+1.58*s,0.87,-9, 0.13,1.74,2.06)
        site:bench(4+2.42*s,0.82,-5.06,180)
    end
    site:box(4,3.74,-7.55, 2.68,0.42,0.15,iron,1)
    site:box(4,1.105,-5.12, 0.96,0.57,0.67)
    site:label("NL  08  463",9.1,2.52,-7.662, 0.29,C.cream,180)
    site:light(4,2.86,-5.17, 4.65,0xffbc68,1.16)
end

-- The steel plate follows the same two terrain vertices as the walkable bank.
local function ramp(k)
    k:tri(-4,0.039,-4, -4,0.859,-2, 4,0.859,-2, iron)
    k:tri(-4,0.039,-4, 4,0.859,-2, 4,0.039,-4, iron)
    k:box(0,0.845,-1.84, 7.98,0.055,0.43,iron)
    for s = -1, 1, 2 do
        local x = 1.58*s
        k:rod(x,0.903,-4, x,1.723,-2, 0.061,C.ochre)
        for i = 0, 1 do k:post(x,0.82*i,-4+2*i, 0.063,0.91,C.rust) end
        if k.detail == 0 then
            k:rod(x,0.492,-4, x,1.312,-2, 0.051,C.rust)
            k:rod(1.38*s,0.076,-4, 1.38*s,0.896,-2, 0.048,C.yellow)
        end
    end
    if k.detail > 0 then return end
    for i = 0, 9 do
        k:box(0,0.09+0.082*i,-3.9+0.2*i, 2.56,0.028,0.056,C.zinc)
    end
end

local function bogie(k)
    for i = -1, 1, 2 do
        local x = 0.56*i
        k:rod(x,0.413,-1.27, x,0.413,1.27, 0.123,C.coal,6)
        for s = -1, 1, 2 do
            k:rod(x,0.413,s*0.634, x,0.413,s*0.826, 0.385,C.coal,10)
            k:rod(x,0.413,s*0.831, x,0.413,s*0.854, 0.264,C.rust,8)
            k:box(x,0.43,s*1.25, 0.31,0.314,0.165,C.iron)
        end
        k:box(0,0.595,i*1.215, 1.84,0.219,0.145,iron)
    end
end

local function hideout(k)
    k:box(0,3.46,0.83, 0.048,1.01,0.048,C.coal)
    k:post(0,2.69,0.83, 0.124,0.37,0x18ffbf68,0.124,7)
    k:post(0,3.06,0.83, 0.236,0.149,C.iron,0.061,7)
    for s = -1, 1, 2 do
        k:box(s*4.05,2.36,0, 0.13,3.13,2.98,C.oak)
        for i = 0, 2 do k:box(s*3.956,1.23+i*0.975,0, 0.083,0.125,2.95,C.wood) end
    end
    if k.detail > 0 then return k:box(0,1.105,0.88, 0.96,0.57,0.67,C.wood) end
    Cargo.frachtplombe(k:at(0,0.852,0.88))
    Coffee.thermoskanne(k:at(-0.299,1.42,1.02))
    Coffee.skatblatt(k:at(-0.055,1.42,0.825,13))
    Props.cup(k,0.28,1.422,0.935,C.teal)
    local wall = k:at(0,0,1.45,180)
    wall:box(0,2.52,0.007, 2.08,1.37,0.059,C.oak)
    Paint.face(wall,0,2.52,0.041, 1.97,1.26,0x806347)
    Posters.fahrplanrest(wall:at(-0.664,2.31,0.052))
    Posters.kinobogen(wall:at(0.081,2.041,0.052))
    Posters.notizzettel(wall:at(-0.53,2.01,0.052))
    Posters.flohmarkt(wall:at(0.661,2.441,0.052))
    Posters.klebezettel(wall:at(0.641,2.04,0.052))
    wall:box(2.42,2.93,0.09, 1.89,0.099,0.373,C.wood)
    Lost.pausenradio(wall:at(2.52,2.98,0.214,7))
    Lost.kopfhoerer(wall:at(2.071,2.98,0.102))
    wall:box(-2.51,2.893,0.08, 1.88,0.09,0.33,C.wood)
    Lost.pudelmuetze(wall:at(-2.08,2.938,0.104))
    for i = 0, 3 do
        wall:box(-2.87,2.974+i*0.069,0.1, 0.49,0.065,0.27,i%2 == 0 and C.navy or C.ochre,6*i)
    end
end

function Wagon.draw(k)
    k:box(0,0.748,0, 15.86,0.209,3.24,iron)
    k:box(0,4.166,0, 15.91,0.153,2.88,iron)
    for s = -1, 1, 2 do
        k:box(s*7.72,2.4,0, 0.16,3.16,3.09,rust)
        if k.detail >= 2 then k:box(6.37*s,0.414,0, 1.87,0.788,2.41,C.coal) end
        if k.detail < 2 then
            bogie(k:at(s*6.37,0,0))
            for i = -1, 1, 2 do
                k:rod(s*7.77,0.85,i, s*8.46,0.85,i, 0.144,C.coal,6)
                k:rod(s*8.41,0.85,i, s*8.49,0.85,i, 0.261,iron,7)
            end
        end
    end
    if k.detail > 2 then return end
    for s = -1, 1, 2 do
        local f = k:at(0,0,1.65*s,s == 1 and 0 or 180)
        for i = -4, 4 do
            if i ~= 0 then f:box(1.906*i,2.41,0, 0.123,3.15,0.115,iron) end
        end
        local door = s == 1 and 0 or 3.03
        f:box(door,2.21,0.151, 2.88,2.78,0.136,rust)
        f:box(door,3.72,0.176, 3.28,0.127,0.157,iron)
        f:rod(door-1.34,0.93,0.233, door+1.34,3.52,0.233, 0.069,C.coal)
        if k.detail == 0 then
            f:box(door+1.19,2.17,0.237, 0.064,0.52,0.08,C.tin)
            Props.stains(f,door,3.56,0.223,2.66,11,0x602713)
            Paint.face(f,6.12,2.1,0.01, 0.51,0.51,C.ochre,45)
            Paint.face(f,6.12,2.1,0.016, 0.31,0.31,C.coal,45)
        end
    end
    if k.detail < 2 then
        ramp(k)
        hideout(k)
    end
end

return Wagon
