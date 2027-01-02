local M = require("games.linden.scenery.materials")
local Weather = require("games.linden.klint.civic.weather")
local iron, zinc = M.iron+0x293333, M.iron+0x777c75
local brick, stone = M.exterior(M.brick)+0x6b4d45, M.concrete+0x88816f
local soot,salt = M.exterior(M.brick)+0x3f2c28, M.exterior(M.brick)+0xa58d7c
local glass, lit = M.glass+0x384546, M.lit+0xa99670

-- The two middle windows of one floor can make room for a canopy or a door.
local function windows(k,n,closed)
    for i = 1,n do
        local x = 3*(i-(n+1)/2)
        for floor = 0,3 do
            if floor ~= closed or math.abs(x)>4 then
                local y = 2.07+3.4*floor
                k:box(x,y,0.07,1.93,2.1,0.16,(i+floor*3)%5==0 and lit or glass)
                k:box(x,y-1.08,0.16,2.21,0.16,0.34,stone)
                k:box(x,y,0.17,0.085,2.1,0.07,iron)
                k:box(x,y+0.38,0.17,1.99,0.08,0.07,iron)
                if k.detail<2 then
                    local n = i+floor
                    Weather.streak(k,x+n%3*0.5-0.5,y-1.16,0.012,0.5,0.5+(n+2*i)%4*0.2,n%3==0 and salt or soot,brick)
                end
            end
        end
    end
end

local function dispatch(k)
    k:box(0,7.47,0,18,13.46,12,brick)
    k:box(0,0.37,0,18.19,0.74,12.15,stone)
    k:box(0,14.29,0,18.66,0.39,12.54,stone)
    k:box(0,14.6,0,18.13,0.25,12.14,M.roof+0x323838)
    k:box(-3,16.62,0,6.21,4.2,6.49,brick)
    k:box(-3,18.79,0,6.5,0.27,6.88,stone)
    k:post(-3,18.93,0,0.12,6.7,iron,0.064)
    k:box(-3,25.69,0,0.17,0.18,0.17,0x18ed3920)
    if k.detail == 3 then return end
    windows(k:at(0,0,-6,180),6,1)
    windows(k:at(0,0,6),6)
    if k.detail<2 then
        for i=0,3 do
            local long = i%2==0
            Weather.wash(k:at(0,0,0,i*90),0,14.1,(long and 6 or 9)+0.011,long and 18 or 12,1.1,soot,brick)
        end
    end
    for s = -1,1,2 do
        windows(k:at(9*s,0,0,90*s),4,s==1 and 0 or nil)
        k:box(4,15.46,2.88*s,4.6,1.62,3.83,zinc)
        k:post(4,16.27,2.88*s,1.44,0.17,iron)
        k:box(-3,16.61,3.28*s,4.12,1.17,0.13,glass)
        if k.detail < 2 then
            k:post(s*8.83,0,6.21,0.11,14,iron)
            for i = -2,2 do k:box(4,15.46+i*0.25,4.81*s,4.25,0.12,0.09,iron) end
            for i = 1,4 do k:box(4,16.46,2.88*s,2.98,0.05,0.1,zinc,45*i) end
        end
    end
    k:box(9.21,1.52,0,0.24,3.05,2.57,iron)
    k:box(9.92,3.33,0,2.18,0.22,5.25,iron)
    k:box(10.21,3.19,0,0.42,0.12,2.01,0x18ffe7b0)
    for s = -1,1,2 do
        k:box(9.34,1.9,s*0.61,0.073,1.85,1.02,glass)
        k:box(9.42,1.3,s*0.17,0.11,0.59,0.08,zinc)
        k:rod(10.93,3.37,s*2.39,9.08,4.52,s*2.39,0.053,iron)
    end
end

local function gate(k)
    k:box(0,5.66,0,13.2,1.31,0.4,M.iron+0x1e333b)
    k:box(0,5,0,13.34,0.12,0.56,M.iron+0xbb8b44)
    for s = -1,1,2 do
        k:box(s*6.37,3.28,0,0.68,6.56,0.77,brick)
        k:box(s*6.37,6.62,0,0.91,0.21,1,stone)
        k:box(s*6.37,0.52,0,0.86,1.05,0.94,stone)
        k:box(s*3.1,4.89,0,1.36,0.1,0.32,0x18ffdd96)
        if k.detail < 2 then
            k:box(s*6.37,2.96,0,0.76,3.81,0.85,iron)
            for i = 1,6 do k:box(s*6.37,1+i*0.37,0,0.8,0.15,0.89,0xc48c35) end
        end
    end
end

return function(site)
    site.part(dispatch,1015,12088.9,0)
    site.solid(1015,12088.9,18.22,12.2,14.73)
    site.solid(1012,12088.9,6.5,6.88,4.2,14.73)
    site.solid(1024.92,12088.9,2.18,5.25,0.22,3.22)
    site.light(1025.21,3.09,12088.9,7,0xffdca9,1.35)
    site.part(gate,1032,12083,0)
    site.solid(1032,12083,13.34,0.56,1.42,4.94)
    site.sign("EASTBANK DEPOT",1032,5.64,12082.77,180,0.84,0xf5dfb2)
    for s = -1,1,2 do
        site.solid(1032+s*6.37,12083,0.86,0.94,6.72)
        site.light(1032+s*3.1,4.67,12083,8,0xffd09b,1.27)
    end
end
