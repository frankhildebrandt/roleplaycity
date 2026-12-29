local M = require("games.linden.scenery.materials")
local Fixtures = require("games.linden.places.cape.fixtures")
local Slate = require("games.linden.places.cape.slate")
local Headframe = require("games.linden.places.cape.headframe")
local Props = require("games.linden.scenery.corners.props")
local oak, steel, rust = M.planks+0x735139, M.iron+0x413f3c, M.iron+0xaa5c32

local function wagon(k)
    local x = 4.55
    for s = -1, 1, 2 do k:box(x+0.546*s,0.083,1.488, 0.077,0.087,13.97,steel) end
    if k.detail == 0 then
        for i = -6, 9 do
            k:box(x,0.027,0.24+i*0.891, 1.556,0.061,0.196,oak)
        end
        for i = -1, 1 do Props.spill(k,x,2.21+i*3.5,1.41,2.89,M.gravel+0x65594f) end
    end
    k:box(x,0.484,1.29, 1.45,0.215,2.134,steel)
    k:box(x,0.943,1.29, 1.158,0.748,1.908,rust)
    for s = -1, 1, 2 do
        k:box(x+s*0.652,0.963,1.29, 0.169,0.826,2.043,rust,-s*0.23)
        k:box(x+s*0.724,1.367,1.29, 0.153,0.112,2.179,steel)
        if k.detail < 2 then
            for t = -1, 1, 2 do
                k:tube(x+0.447*s,0.322,1.29+t*0.761, x+0.644*s,0.322,1.29+t*0.761, 0.213,0.213,8,steel)
            end
        end
    end
    if k.detail > 1 then return end
    for i = 1, 7 do
        k:box(x+0.229*math.cos(i*2.91),1.389,0.571+0.181*i, 0.679,0.243,0.403,
              M.rock+(i%2 == 1 and 0x48515d or 0x677686),0.28*math.sin(i),0.199*i)
    end
end

local function shelter(k)
    k:box(-7.317,2.981,3.973, 6.278,0.221,3.726,M.roof+0x704738,0,-0.085)
    if k.detail == 3 then
        k:box(-7.317,1.289,2.487, 5.84,2.998,0.233,oak)
        return
    end
    k:box(-7.317,2.691,2.487, 5.84,0.21,0.224,oak)
    k:box(-7.317,2.942,5.533, 5.84,0.21,0.224,oak)
    if k.detail >= 2 then return end
    Fixtures.board(k,-7.317,2.604,5.664, 5.51,0.72,0x344452,0xb68850)
    Fixtures.board(k,-7.317,1.81,2.642, 3.117,0.617,0x40362f,oak)
    Fixtures.lantern(k,-4.593,2.14,5.865,0xffc267)
    k:box(-7.317,1.89,2.398, 4.4,1.64,0.17,oak)
    if k.detail == 0 then
        Props.stains(k,-7.35,2.893,5.755,4.87,12,0x715235)
        k:box(-5.291,0.397,3.33, 0.917,0.784,0.861,oak)
        k:box(-5.291,0.796,3.33, 0.96,0.083,0.905,steel)
        Props.cup(k,-5.128,0.839,3.507,0x937253)
        k:box(-5.459,0.855,3.341, 0.398,0.046,0.53,0xbba687)
    end
end

local function draw(k)
    Slate.draw(k)
    Headframe.draw(k)
    shelter(k)
    if k.detail == 3 then return end
    k:box(0,-0.135,1.82, 27.1,0.292,15.92,M.gravel+0x868887)
    wagon(k)
    if k.detail < 2 then
        for s = -1, 1, 2 do k:box(4.54+0.986*s,0.63,8.729, 0.145,1.45,0.173,oak) end
        Fixtures.board(k,4.54,1.27,8.885, 2.67,0.674,0xc4934d,steel)
        Fixtures.lantern(k,5.529,1.816,8.864,0xff942e)
        for i = -1, 1 do k:box(4.54+0.727*i,0.466,8.946, 0.143,0.529,0.063,0xd09544,0.466) end
        k:box(4.55,0.483,8.86, 2.664,0.552,0.094,steel)
    end
end

return function(site)
    Slate.install(site)
    Headframe.install(site)
    site:box(4.55,0.796,1.29, 1.529,1.593,2.144)
    site:box(4.55,0.81,8.86, 2.67,1.64,0.178)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            site:box(-7.317+s*2.736,1.382,4.018+t*1.474, 0.231,3.169,0.238,oak)
        end
    end
    site:box(-7.317,2.981,3.973, 6.278,0.436,3.726)
    site:box(-7.317,1.89,2.398, 4.4,1.64,0.17)
    site:box(-5.291,0.41,3.33, 0.915,0.845,0.871)
    site:bench(-7.317,3.34,1,M.planks+0x996c49,steel)
    site:bench(-2.581,6.33,-1,M.planks+0x886045,steel)
    site:sign("SCHIEFERBRUCH  BLAUE KANTE",-7.317,2.604,5.78,0.312,0xffdda2)
    site:sign("LETZTE SCHICHT   17. XI.",-7.317,1.81,2.764,0.194,0xe7d2ab,"body")
    site:sign("STILLGELEGT",4.54,1.27,9.003,0.304,0x302a23)
    site:light(-4.302,2.174,5.981, 6.37,0xffad59,1.05,true)
    site:light(5.529,1.875,9.221, 3.975,0xff9a32,0.69,true)
    return draw
end
