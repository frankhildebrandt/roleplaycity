local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Lost = require("games.linden.scenery.traces.models.lost")
local Bath = require("games.linden.places.docks.bath")
local Sauna = {distance = 8}
local timber, copper, charcoal = M.planks+0x9c5e37, M.iron+0x498477, M.planks+0x3a3b36

function Sauna.build(site)
    site:box(-1.75,1.58,-7.29, 11.7,3.16,0.22,timber)
    site:box(-7.49,1.58,-2.49, 0.22,3.16,9.38,timber)
    site:box(3.89,1.58,-4.1, 0.22,3.16,6.16,timber)
    site:box(3.89,1.58,1.63, 0.22,3.16,1.14,timber)
    site:box(3.89,2.85,0, 0.22,0.62,2.12,timber)
    for _, z in ipairs({-2,2.25}) do
        local color = z < 0 and C.wood or charcoal
        site:box(-4.31,1.58,z, 6.48,3.16,0.22,color)
        site:box(2.51,1.58,z, 2.98,3.16,0.22,color)
        site:box(0,2.87,z, 2.14,0.58,0.22,color)
    end
    site:box(-1.75,3.18,-2.39, 12.21,0.17,10.49,C.oak)
    site:box(-4.31,1.075,-1.581, 5.38,2.15,0.601)
    site:bench(-4.28,0,0.64,180)
    site:bench(-2.31,0,-6.63)
    site:bench(0.22,0,-6.63)
    site:bench(3.19,0,-4.67,-90)
    site:bench(5.09,0,3.88)
    site:label("GLUTKAJE",0,3.62,2.702, 0.635,C.cream)
    site:label("AUFGUSS",0,2.83,-1.847, 0.282,C.coal)
    site:label("UMKLEIDE",-4.28,2.56,-1.843, 0.32,C.coal)
    site:label("BAD",3.706,2.84,0, 0.265,C.cream,-90)
    for s = -1, 1, 2 do site:light(s*1.33,2.04,2.8, 5.2,0xffbd66,0.96,true) end
    site:light(-3.51,2.52,0.21, 5.41,0xffc475,1.03)
    site:light(1.57,2.31,-5.12, 5.86,0xffb05a,1.04)
    Bath.build(site)
end

-- A steep, off-centre copper gable above dark larch boards.
local function roof(k)
    k:box(-5.71,8.02,-5.43, 1.01,0.18,1.01,C.coal)
    k:box(-5.71,8.27,-5.43, 0.59,0.33,0.59,M.brick+0x873f28)
    for s = -1, 1, 2 do
        local x, z = -1.75+6.78*s, s == 1 and 2.4 or -7.41
        k:tri(-1.75,6.17,z, -1.75-6.39*s,3.19,z, -1.75+6.39*s,3.19,z,charcoal)
        local near, far = s*5.93-2.27,-s*5.93-2.27
        k:tri(-1.75,6.21,near, x,3.02,near, x,3.02,far,copper)
        k:tri(-1.75,6.21,near, x,3.02,far, -1.75,6.21,far,copper)
        k:rod(-1.75,6.197,3.66, x,3,3.66, 0.162,C.pine)
        if k.detail < 2 then
            k:tri(-1.75,6.15,near, x,2.96,far, x,2.96,near,C.wood)
            k:tri(-1.75,6.15,near, -1.75,6.15,far, x,2.96,far,C.wood)
            k:box(x,3,-2.27, 0.124,0.214,11.86,charcoal)
            for i = 0, 9 do
                local v = 3.5-i*1.272
                k:rod(-1.751,6.207,v, x,3.031,v, 0.044,0x33594e)
            end
        end
    end
    k:box(0,3.62,2.539, 4.63,0.86,0.244,copper)
    if k.detail == 2 then
        k:box(-4.89,1.647,2.416, 4.27,1.712,0.116,0x16a67744)
        k:box(2.16,1.647,2.416, 1.94,1.712,0.116,0x16a67744)
        Paint.sheet(k,8,0.06,-2, 4,8,0x55beb7)
    end
    if k.detail > 1 then return end
    for i = -1, 1 do
        local x = -1.75+i*0.355
        k:cord(0.063,0x18ffb958,{x,4.32,2.48, x-0.07,4.6,2.48, x+0.06,4.89,2.48, x,5.19,2.48})
    end
    for _, x in ipairs({-6.65,-5.51,-4.37,-3.23,1.59,2.72}) do
        k:box(x,1.647,2.416, 0.816,1.712,0.116,0x16a67744)
        for i = -1, 1 do k:box(x+i*0.251,1.647,2.51, 0.059,1.75,0.081,C.pine) end
    end
    for i = -1, 1, 2 do
        k:box(1.064*i,1.29,2.384, 0.151,2.581,0.18,C.pine)
        k:post(i*1.33,1.84,2.67, 0.111,0.42,0x18ffca70)
        k:box(i*1.33,2.31,2.543, 0.28,0.115,0.51,C.coal)
    end
end

-- The orange work coats still carry their silver reflective bands.
local function hooks(k)
    k:box(0,2.02,0, 5.36,0.16,0.087,C.pine)
    for i = -3, 3 do
        local x = i*0.762
        k:rod(x,2.03,0, x,2.13,0.2, 0.032,C.iron)
        if i == 2 or i == -1 then
            k:box(x,1.55,0.13, 0.44,0.86,0.186,C.coral)
            k:box(x,1.28,0.13, 0.451,0.082,0.214,C.tin)
            for s = -1, 1, 2 do
                k:rod(x+s*0.152,1.932,0.15, x+s*0.293,1.369,0.136, 0.082,C.coral)
            end
        elseif i%2 == 1 then
            k:box(x,1.65,0.119, 0.42,0.84,0.085,C.cream)
            for j = 0, 1 do k:box(x,1.32+0.052*j,0.166, 0.42,0.027,0.017,C.teal) end
        end
    end
end

local function lockers(k)
    for i = 0, 7 do
        local x = -6.65+i*0.67
        k:box(x,1.075,-1.581, 0.659,2.15,0.601,i%3 == 1 and copper or 0x446366)
        k:box(x+0.205,1.025,-1.23, 0.063,0.285,0.076,C.ochre)
        if k.detail == 0 then
            for j = 0, 2 do Paint.face(k,x,1.791+j*0.074,-1.272, 0.38,0.033,C.coal) end
            Paint.face(k,x,1.452,-1.271, 0.202,0.116,C.tin)
        end
    end
    k:box(-3.53,2.912,0.21, 2.72,0.16,0.236,0x18ffd899)
    k:box(1,1.462,-7.092, 4.64,0.136,0.125,0x18ffb456)
    if k.detail > 0 then return end
    Lost.rucksack(k:at(-6.48,0.039,0.8,130))
    Lost.pudelmuetze(k:at(-3.06,2.15,-1.55))
    Lost.handschuh(k:at(-3.28,2.15,-1.49,-24))
    hooks(k:at(-4.3,0,2.104,180))
    for i = 0, 3 do
        k:box(-1.057,0.682+i*0.164,-7.084, 5.184,0.126,0.123,C.pine)
        k:box(3.683,0.682+i*0.164,-4.67, 0.122,0.126,2.488,C.pine)
    end
end

function Sauna.draw(k)
    roof(k)
    if k.detail > 1 then return end
    Paint.sheet(k,-1.79,0.027,-2.45, 11.28,9.5,C.pine)
    Paint.sheet(k,1.78,0.028,3.743, 7.61,2.82,C.wood)
    lockers(k)
    Bath.heater(k:at(-5.71,0,-5.43))
    Bath.pool(k:at(8,0,-2))
end

return Sauna
