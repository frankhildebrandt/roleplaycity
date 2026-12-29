local M = require("games.linden.scenery.materials")
local teak, iron, brass = M.planks+0x906242, M.lacquer+0x1f303a, M.lacquer+0xb79254
local glow, slate = 0x01ffdda1, M.concrete+0x56595a

local function planter(b,x,z)
    b:wall(x,0.32,z,1.08,0.64,1.14,slate)
    b:box(x,0.625,z,1.12,0.055,1.18,brass)
    b:box(x,0.652,z,1.02,0.018,1.08,M.soil+0x43332a)
    b:prop("krankenhaus_gruenpflanze",x,z,0,0.66)
end

local function seating(b,s)
    local x = 10.64*s
    for t=-1,1,2 do
        local u = x+t*1.35
        b:wall(u,0.208,43,0.71,0.416,2.64,iron)
        b:box(u,0.46,43,0.78,0.14,2.7,0x405862)
        b:box(u+t*0.36,0.67,43,0.128,0.68,2.7,teak)
        b:box(u+t*0.287,0.76,43,0.046,0.45,2.59,0x405862)
        b:box(u-t*0.36,0.32,43,0.02,0.026,2.59,glow)
    end
    b:wall(x,0.309,43,0.56,0.61,1.02,iron)
    b:box(x,0.632,43,0.96,0.092,1.81,teak)
    b:prop("polizei_becher",x+0.25,42.42,0,0.678)
    b:prop("krankenhaus_blumen",x,43,0,0.678)
    b:light(x,1.69,43,4.2,0xffdbad,0.78)
end

-- A continuous passage connects both suites without crossing the helipad.
return function(b,edge)
    b:box(0,0.009,43,27.8,0.014,5.88,teak)
    edge(b,0,45.83,27.66,0.082)
    for s=-1,1,2 do
        edge(b,s*13.83,43,0.082,5.75)
        for _,z in ipairs({40.96,45.11}) do planter(b,13.07*s,z) end
        planter(b,4.43*s,45.02)
        seating(b,s)
        b:box(7*s,2.65,40.44,2.9,0.131,0.93,iron)
        b:box(7*s,2.581,40.62,2.64,0.018,0.14,glow)
        b:light(7*s,2.44,40.74,5.87,0xffe6c6,0.98)
        b:wall(2.07*s,0.25,45.21,3.48,0.5,0.69,iron)
        b:box(2.07*s,0.519,45.21,3.55,0.07,0.73,teak)
        b:box(2.07*s,0.41,44.856,3.38,0.038,0.025,glow)
    end
end
