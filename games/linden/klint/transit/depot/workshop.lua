local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Garage = require("games.linden.scenery.traces.models.garage")
local Spill = require("games.linden.scenery.traces.models.spills")
local Order = require("games.linden.klint.civic.order")
local Weather = require("games.linden.klint.civic.weather")
local iron, zinc = M.iron+0x323837, M.iron+0x777e79
local brick, stone = M.exterior(M.brick)+0x6f5047, M.concrete+0x706d63
local coping = M.exterior(M.concrete)+0xb3a994
local glass, ochre = M.glass+0x37484a, M.iron+0xc28b2f
local bollard = 3.83

local function cone(k,x,z)
    k:box(x,0.07,z,0.43,0.08,0.43,iron)
    k:post(x,0.11,z,0.18,0.64,0xd55926,0.041)
    k:post(x,0.36,z,0.13,0.14,0xe9e0ca,0.1)
end

-- The bench is set against the back wall. A reel feeds the inspection area.
local function bench(k,bay)
    k:box(0,0.52,-10.39,4.3,1,1.08,M.iron+0x733125)
    k:box(0,1.08,-10.39,4.43,0.12,1.14,zinc)
    k:box(0,1.91,-10.97,4.36,1.46,0.12,iron)
    if k.detail > 1 then return end
    for i = -1,1 do
        for j = 1,4 do k:box(i*1.41,0.22*j,-9.82,1.22,0.05,0.08,zinc) end
    end
    k:box(0,2.69,-10.69,3.98,0.1,0.46,0x18fff1ce)
    k:rod(2.92,1.56,-11,2.92,1.56,-10.49,0.37,ochre,10)
    if k.detail > 0 then return end
    k:loop(2.92,1.56,-10.44,0.33,0.33,0.066,iron,true,12)
    k:cord(0.038,iron,{3.24,1.56,-10.43, 3.18,0.27,-10.06, 2.98,0.09,-9.71,
        2.23,0.09,-9.32, 1.73,0.09,-8.4, 1.97,0.09,-7.77, 2.58,0.09,-7.59})
    Garage.oelkanister(k:at(-1.7,1.14,-10.16,19))
    Garage.fettlappen(k:at(0.73,1.14,-10.23,75))
    if bay%2 == 0 then
        Garage.batterie(k:at(-0.88,1.14,-10.37,5))
        Garage.federbein(k:at(0,1.14,-10.24,17))
        Garage.auffangwanne(k:at(-2.39,0.05,5.97,-17))
    else
        Garage.schweissschirm(k:at(-0.86,1.14,-10.22,-31))
        Garage.schmierpresse(k:at(0.25,1.14,-10.09,12))
        Garage.kabeltrommel(k:at(2.86,0.05,5.54,33))
    end
end

local function floor(k,bay)
    Paint.sheet(k,0,0.045,0,12,22.94,stone)
    if k.detail > 1 then return end
    for s = -1,1,2 do
        Paint.sheet(k,2.21*s,0.056,1,0.14,20,M.chalk+0xe2af4a)
        Paint.sheet(k,0.94*s,0.055,3,0.32,15,M.wear+0x484742)
        k:box(bollard*s,0.55,11.38,0.22,1.1,0.22,ochre)
        k:box(bollard*s,0.77,11.38,0.23,0.16,0.23,iron)
    end
    Paint.sheet(k,0,0.057,8.6,4.5,0.14,M.chalk+0xe2af4a)
    if bay == 2 or bay == 3 then
        cone(k,-2.14,7.8)
        cone(k,-2.84,8.22)
    end
    if k.detail > 0 then return end
    Spill.oelhaut(k:at(0.41,0.055,6.42,bay*57))
    Spill.tropfspur(k:at(0.61,0.055,7.36,82))
    if bay == 2 then
        Garage.heber(k:at(-2.39,0.046,4.73))
        Garage.altreifen(k:at(-2.22,0.046,3.63))
        Garage.felge(k:at(-2.21,0.232,3.67))
    end
end

-- Each steel roof spans one stall. Both faces are visible from the open workshop.
local function roof(k)
    for s = -1,1,2 do
        local x,z = 6*s,11.91*s
        local steel = M.roof+0x3b4141
        k:tri(0,10,z,-x,7.8,z,x,7.8,z,brick)
        k:tri(0,10,-z,0,10,z,x,7.8,z,steel)
        k:tri(0,10,-z,x,7.8,z,x,7.8,-z,steel)
        k:tri(0,10,-z,x,7.8,z,0,10,z,iron)
        k:tri(0,10,-z,x,7.8,-z,x,7.8,z,iron)
        k:box(0,7.77,z,12,0.32,0.28,iron)
        if k.detail < 2 then
            k:rod(0,10,z,x,7.8,z,0.11,zinc)
            for i = -1,1 do
                k:rod(0,9.95,8*i,x,7.75,8*i,0.1,iron)
                k:rod(0,7.34,8*i,x/2,8.88,8*i,0.07,iron)
            end
        end
    end
    k:box(0,10.05,0,0.39,0.21,23.89,zinc)
    k:box(0,10.37,0,2.56,1.74,16,glass)
    k:box(0,11.29,0,2.99,0.23,16.59,iron)
end

-- Factory glass in a wall, with its bars, a sill and a lintel on both faces.
local function strip(k,x,z,w)
    k:box(x,5.78,z,w,2.3,0.58,glass)
    k:box(x,4.56,z,w+0.32,0.17,0.78,stone)
    k:box(x,7.02,z,w+0.32,0.22,0.68,stone)
    if k.detail==3 then return end
    for i=-1,1 do k:box(x+i*w/4,5.78,z,0.07,2.3,0.64,iron) end
    k:box(x,6.1,z,w,0.07,0.64,iron)
end

-- The wall to the avenue. Strips of factory glass above the benches light every stall between two piers.
local function rear(k)
    k:box(0,3.89,-11.25,12,7.82,0.5,brick)
    k:box(0,0.46,-11.5,12,0.92,0.14,stone)
    for s = -1,1,2 do
        k:box(s*5.72,3.9,-11.25,0.56,7.8,0.84,brick)
        strip(k,s*2.72,-11.25,4.52)
    end
    k:box(0,3.9,-11.25,0.5,7.8,0.76,brick)
end

local function stall(k,bay)
    roof(k)
    floor(k,bay)
    rear(k)
    k:box(0,6.56,11.25,12,2.54,0.5,brick)
    Order.rake(k,-6,7.98,0,10.18,11.7,12.1,0.36,coping)
    Order.rake(k,0,10.18,6,7.98,11.7,12.1,0.36,coping)
    k:box(0,6.57,11.51,9.91,1.48,0.18,glass)
    for s = -1,1,2 do
        k:box(5.18*s,2.64,11.25,1.64,5.31,0.5,brick)
        k:box(5.18*s,0.62,11.25,1.65,1.24,0.61,stone)
        k:box(4.32*s,2.75,11.3,0.27,5.47,0.72,iron)
    end
    local raised = bay == 1 and 0 or 4.86
    k:box(0,(5.5+raised)/2,11.33,8.48,5.5-raised,0.19,zinc)
    k:box(0,5.54,11.63,9.21,0.3,0.33,iron)
    if k.detail == 3 then return end
    bench(k,bay)
    if k.detail<2 then
        k:rod(0,8.72,11.9,0,8.72,12.02,0.62,coping,20)
        k:rod(0,8.72,12,0,8.72,12.06,0.42,iron,20)
        for s=-1,1,2 do Weather.wash(k,s*5.5,1.3,11.512,1,-2.6-(bay+s)%3*0.5,M.exterior(M.brick)+0x2e2422,brick) end
        Weather.wash(k,0,5.28,11.512,12,-0.55,M.exterior(M.brick)+0x2e2422,brick)
        Weather.runs(k,0,7.8,11.514,12,7,1.1,bay*3,M.exterior(M.brick)+0xa58d7c,brick)
    end
    for i = -1,1 do
        k:box(0,7.34,8*i,12,0.27,0.24,iron)
        k:box(0,6.86,8*i,4.37,0.09,0.31,0x18e8f4eb)
        for s = -1,1,2 do k:box(s*1.72,7.12,8*i,0.06,0.43,0.06,zinc) end
    end
    k:box(0,5.21,11.76,1.52,0.79,0.14,M.iron+0x252928)
    if k.detail > 1 then return end
    for i = -4,4 do k:box(i*1.07,6.57,11.61,0.07,1.56,0.09,iron) end
    for i = 1,17 do
        if i*0.3 > raised then k:box(0,i*0.3,11.44,8.46,0.044,0.05,iron) end
    end
    for i = -3,3 do k:box(0,10.5,i*2.35,2.72,1.54,0.11,iron) end
end

local function endwall(k)
    k:box(0,3.9,0,23,7.8,0.5,brick)
    k:box(0,0.46,0,23.06,0.92,0.62,stone)
    for i = -2,2 do k:box(i*4.85,3.9,0,0.49,7.8,0.84,brick) end
    for i = -1.5,1.5 do strip(k,i*4.85,0,3.94) end
end

return function(site)
    for i = 1,4 do
        local z = 12090+12*i
        site.part(stall,1007,z,90,i)
        site.solid(996.61,z,1.08,4.3,1.14)
        for s=-1,1,2 do
            site.solid(1018.38,z+s*bollard,0.22,0.22,1.1)
            site.solid(1018.25,z+s*5.1,0.72,1.8,5.31)
        end
        site.solid(1018.29,z,0.62,8.51,5.5-(i==1 and 0 or 4.86),i==1 and 0 or 4.86)
        site.sign("0"..i,1018.88,5.2,z,90,0.5,0xffd686)
        site.light(1014.8,6.43,z,12,0xd7e9f1,1.49,true)
        site.light(997.35,2.47,z,6,0xffdea6,1.08,true)
    end
    for _,z in ipairs({12096.245,12143.755}) do
        site.part(endwall,1007,z,0)
        site.solid(1007,z,23,0.6,7.8)
    end
    site.solid(995.75,12120,0.84,48,7.8)
    site.solid(1018.25,12120,0.55,48,2.55,5.28)
    site.solid(1007,12120,23,48,4.11,7.2)
end
