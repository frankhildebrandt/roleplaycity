local M = require("games.linden.scenery.materials")
local Fixtures = require("games.linden.places.cape.fixtures")
local Props = require("games.linden.scenery.corners.props")
local dark, steel, orange, white = 0x243849, 0x859097, 0xe87724, 0xe8e8d2
local wood = M.planks+0xb98851

-- Ready coils and two ice axes on a rack above the stretcher.
local function equipment(k)
    k:box(5.245,2.411,-0.46, 0.145,0.255,4.76,wood)
    for i, color in ipairs({orange,white,0x457c80}) do
        local z = -3.27+i*0.925
        k:box(5.107,2.416,z, 0.217,0.083,0.093,dark)
        local y, v = 2.45, z
        for j = 1, 10 do
            local a = j*math.pi/5
            local h, w = 1.94+0.51*math.cos(a), z+0.293*math.sin(a)
            k:tube(5.094,y,v, 5.094,h,w, 0.073,0.073,4,color)
            y, v = h, w
        end
        k:box(5.055,2.331,z, 0.106,0.266,0.134,dark)
    end
    for _, z in ipairs({0.697,1.56}) do
        k:box(5.123,1.973,z, 0.085,1.084,0.079,orange)
        k:box(5.123,1.528,z, 0.1,0.32,0.094,dark)
        k:box(5.114,2.494,z, 0.115,0.123,0.576,steel,0,0.14)
    end
end

-- A basket stretcher sits on a folding wheeled stand ready to roll through the open bay.
local function litter(k)
    k:box(3.34,0.82,0.52, 0.844,0.226,2.319,orange)
    k:box(3.34,0.951,0.52, 0.737,0.116,2.202,dark)
    k:box(3.34,1.064,-0.32, 0.638,0.171,0.454,white)
    for s = -1, 1, 2 do
        local x = 3.34+s*0.394
        k:box(x,1.048,0.52, 0.083,0.113,2.492,orange)
        k:box(3.34,1.022,0.684+s*0.45, 0.711,0.035,0.128,orange)
        for t = -1, 1, 2 do
            k:tube(x,0.18,0.52+t*0.86, x,0.77,0.52-t*0.86, 0.04,0.04,4,steel)
            if k.detail == 0 then
                k:tube(x-0.047,0.164,0.52+t*0.86, x+0.047,0.164,0.52+t*0.86, 0.143,0.143,8,dark)
                k:box(x,0.926,0.52+t*0.91, 0.062,0.24,0.053,steel)
            end
        end
    end
end

local function chart(k)
    Fixtures.board(k,-4.24,1.926,-5.074, 4.09,2.133,0xd4c798,wood)
    k:box(-4.22,2.687,-4.98, 3.7,0.36,0.044,dark)
    if k.detail > 0 then return end
    for i = 1, 5 do
        local x, y = -5.81, 1.2+0.19*i
        for j = 1, 8 do
            local u, v = -5.81+j*0.387, y+0.11*math.sin(j*1.48+i*0.48)
            k:tube(x,y,-4.978, u,v,-4.978, 0.013,0.013,3,0x84824d)
            x, y = u, v
        end
    end
    local x, y = -5.76, 1.17
    for _, point in ipairs({{-4.93,2.103}, {-4.44,1.59}, {-3.29,1.397}, {-2.92,2.301}}) do
        local u, v = unpack(point)
        k:tube(x,y,-4.953, u,v,-4.953, 0.026,0.026,4,0xa53226)
        k:tube(u,v,-4.99, u,v,-4.861, 0.066,0.066,6,0xc34029)
        x, y = u, v
    end
end

local function tableTop(k)
    k:box(-4.57,0.759,0, 2.56,0.143,1.057,wood)
    for side = -1, 1, 2 do k:box(-4.57+side*0.935,0.385,0, 0.182,0.746,0.92,dark) end
    if k.detail > 0 then return end
    k:box(-4.526,0.842,0, 1.116,0.019,0.779,white)
    k:box(-4.388,0.859,0, 0.686,0.019,0.631,0x8a9e80)
    for s = -1, 1, 2 do Props.cup(k,-4.57+s*0.879,0.832,-s*0.26,0xb6492b) end
end

return function(k)
    litter(k)
    if k.detail == 0 then equipment(k) end
    chart(k)
    tableTop(k)
    for i = 0, 4 do
        local x = 0.52+i*0.851
        k:box(x,1.179,-4.58, 0.821,2.38,0.925,i == 2 and orange or 0x3e5a69)
        k:box(x,1.943,-4.108, 0.379,0.204,0.054,white)
        if k.detail == 0 then
            k:box(x+0.225,1.24,-4.076, 0.051,0.218,0.055,dark)
            for j = 1, 3 do k:box(x,0.26+0.072*j,-4.105, 0.46,0.031,0.035,dark) end
        end
    end
end
