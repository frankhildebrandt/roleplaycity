-- The fountain of Ravenmere Park: two bronze bowls on a turned stem above a pool with a rim to sit on.
local M = require("games.linden.scenery.materials")
local Water = require("games.linden.scenery.fountains.water")
local Fountain = {radius = 5.6, plates = {
    {radius = 17.5, sides = 48, top = 0.034, h = 0.084, color = M.pavers+0x62584d},
    {radius = 16.4, sides = 48, top = 0.041, h = 0.008, color = M.flags+0x928879},
}}
local pi, sin, cos = math.pi, math.sin, math.cos
local limestone, joint = M.concrete + 0xb3a995, 0x4d4a43
local granite = M.concrete + 0x6f6c68
local bronze, patina, brass = M.iron + 0x4d4334, M.iron + 0x4c6a5e, M.iron + 0x7a6a48
local pool, lower, upper = 0.47, 2.50, 3.685
local water = 0x033d6665

-- Outlines from the ground up as pairs of radius and height. The surface lies to the right of the way.
local rim = {5.62,-0.02, 5.62,0.10, 5.50,0.15, 5.44,0.20, 5.42,0.34, 5.46,0.40, 5.56,0.42, 5.62,0.46, 5.63,0.51,
             5.60,0.555, 5.52,0.58, 5.02,0.585, 4.94,0.565, 4.90,0.53, 4.90,0.30}
local plinth = {1.62,0.30, 1.62,0.62, 1.58,0.66, 1.30,0.69, 1.26,0.74, 1.22,0.86, 1.10,0.90, 0.92,0.92}
local stem = {0.92,0.92, 0.94,0.99, 0.90,1.05, 0.74,1.12, 0.60,1.26, 0.55,1.44, 0.60,1.58, 0.70,1.64, 0.71,1.70, 0.62,1.76,
              0.52,1.82, 0.55,1.90}
local bowl = {0.55,1.90, 0.95,1.96, 1.42,2.08, 1.82,2.25, 2.05,2.40, 2.13,2.45, 2.17,2.50, 2.15,2.535, 2.09,2.53, 2.04,2.48}
local neck = {0.46,2.44, 0.44,2.56, 0.30,2.70, 0.22,2.92, 0.24,3.06, 0.33,3.13, 0.34,3.18, 0.25,3.24, 0.24,3.31}
local cup = {0.24,3.31, 0.52,3.36, 0.80,3.47, 0.98,3.61, 1.04,3.655, 1.05,3.69, 1.03,3.715, 0.98,3.70, 0.95,3.66}
local finial = {0.20,3.62, 0.19,3.80, 0.10,3.90, 0.10,3.96, 0.17,4.04, 0.21,4.14, 0.18,4.26, 0.08,4.36, 0.05,4.40, 0.05,4.44, 0,4.44}

-- Turn an outline around the axis. Neighbouring facets share their light, edges above fifty degrees stay sharp.
-- The horizon keeps its facets, because its mesh is part of the ground.
local function turned(k, outline, color, sides)
    local first = k.g:triangles()
    for i = 1, sides do
        local a, b = 2*pi*(i-1)/sides, 2*pi*i/sides
        local s, c, u, v = sin(a), cos(a), sin(b), cos(b)
        for p = 1, #outline-3, 2 do
            local r, y, t, h = outline[p], outline[p+1], outline[p+2], outline[p+3]
            k:tri(r*s,y,r*c, r*u,y,r*v, t*u,h,t*v, color)
            if t > 0 then k:tri(r*s,y,r*c, t*u,h,t*v, t*s,h,t*c, color) end
        end
    end
    if k.detail < 3 then k.g:smooth(50,first) end
end

local function level(k, y, radius, sides)
    turned(k,{radius,y,0,y},water,sides)
end

-- Narrow joints between the coping stones and fluted leaves below the bowl.
local function ornament(k)
    for i = 1, 24 do
        local stone = k:at(0,0,0,i*15)
        stone:box(0,0.5825,5.27, 0.012,0.008,0.50,joint)
        stone:box(0,0.505,5.625, 0.012,0.085,0.014,joint)
        local leaf = k:at(0,0,0,i*15+7.5)
        leaf:cord(0.028,patina,{0,1.93,0.80, 0,2.06,1.42, 0,2.24,1.86, 0,2.39,2.07})
    end
    for i = 1, 12 do
        k:at(0,0,0,i*30):cord(0.018,patina,{0,3.335,0.42, 0,3.45,0.80, 0,3.60,1.0})
        local nozzle = k:at(0,0,0,i*30+15)
        nozzle:post(0,0.30,4.36, 0.06,0.20,bronze,0.042,10)
        nozzle:rod(0,0.48,4.36, 0,0.59,4.33, 0.024,brass,10)
    end
end

function Fountain.draw(k)
    local sides = ({[0] = 64, 40, 24})[k.detail] or 10
    for _, p in ipairs(Fountain.plates) do k:post(0,p.top-p.h,0, p.radius,p.h,p.color,p.radius,p.sides) end
    turned(k,rim,limestone,sides)
    level(k,pool,4.92,sides)
    turned(k,bowl,patina,sides)
    turned(k,cup,patina,sides)
    if k.detail > 2 then return k:post(0,0.3,0, 0.8,3.8,bronze,0.2,5) end
    turned(k,plinth,granite,sides)
    turned(k,stem,bronze,sides)
    level(k,lower,2.07,sides)
    turned(k,neck,bronze,sides)
    level(k,upper,0.97,sides)
    turned(k,finial,brass,sides)
    if k.detail < 2 then ornament(k) end
end

-- Bowls run over at the lip in many thin threads that tear on the way down.
local function overflow(w, radius, from, to, threads)
    for i = 1, threads do
        local a = 2*pi*(i + 0.5*w:chance())/threads
        local s, c = sin(a), cos(a)
        local x, z = w:jet(radius*s,from,radius*c, 0.32*s,0,0.32*c, to,{count = 34, width = 0.0085, spread = 0.07, cover = 0.75})
        if i % 2 == 0 then w:splash(x,to,z,0.35,0.42) end
    end
end

-- Four lamps below the water light the bowls and the falling drops after dusk.
function Fountain.lights(renderer, x, z, power)
    for i = 0, 3 do
        local a = i*pi/2 + pi/4
        renderer:light(x+3.6*sin(a),0.62,z+3.6*cos(a), 6,0xffe3b4,0.75*power,true)
    end
end

-- Twelve jets arch from the rim to the foot. A single one plays above the upper bowl.
function Fountain.water(x, z)
    local w = Water.new(x,z)
    for i = 1, 12 do
        local a = (i*30+15)*pi/180
        local s, c = sin(a), cos(a)
        local u, v = w:jet(4.32*s,0.60,4.32*c, -1.32*s,4.9,-1.32*c, pool,{count = 300, width = 0.013, spread = 0.016, cover = 0.9})
        w:splash(u,pool,v,1.3,0.9)
    end
    w:jet(0,4.44,0, 0,2.9,0, upper,{count = 160, width = 0.010, spread = 0.07, cover = 0.8})
    w:splash(0.35,upper,0.2,0.4,0.4)
    w:splash(-0.3,upper,-0.3,0.4,0.4)
    overflow(w,1.05,3.70,lower,26)
    overflow(w,2.17,2.52,pool,44)
    return w:finish()
end

return Fountain
