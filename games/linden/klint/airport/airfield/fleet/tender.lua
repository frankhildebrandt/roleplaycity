local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Hull = require("games.linden.klint.airport.airfield.fleet.hull")
local Parts = require("games.linden.klint.airport.airfield.fleet.parts")
local Wheel = require("games.linden.klint.airport.airfield.fleet.wheel")
local Chassis = require("games.linden.klint.airport.airfield.fleet.chassis")
local hose = require("games.linden.klint.airport.airfield.fleet.hose")
local monitor = require("games.linden.klint.airport.airfield.fleet.monitor")
local red,yellow = M.iron+0x9e3024,M.iron+0xd7ad48
local back,front,half = -4.22,1.72,1.27
local sill,head = 1.42,2.84
-- Middle and width of the lockers. The first one holds the hose reel and has no shutter.
local lockers = {{1.03,1.12},{-0.27,1.32},{-1.72,1.42},{-3.29,1.6}}
local posts = {0.42,-0.97,-2.465}
local arch = Hull.arch(Chassis.rear,Chassis.front,0.8,Wheel.hub,0.6)

-- The skirt with its bright band, and the curved edge of the roof.
local function shell(k)
    local near = k.detail==0
    local steps = near and 4 or 2
    local plan = Hull.plan(2*half,back,front,0.07,near and 2 or 1,arch.stations(steps),true)
    Hull.wrap(k,plan,function(p)
        local low = math.abs(p.nx)==1 and arch.low(p.z) or 0.8
        return {{-0.05,low},{0,low+0.015},{0,1.23},{0,1.33},{0,1.4},{-0.02,sill},{-0.12,sill}}
    end,{Parts.dark,red,yellow,red,red,Parts.zinc})
    plan = Hull.plan(2*half,back,front,0.07,near and 2 or 1,{},true)
    Hull.wrap(k,plan,{{-0.12,head},{0,head},{0,2.98},{-0.025,3.045},{-0.08,3.07},{-0.08,3.03}},{red,red,red,red,red})
    for side=-1,1,2 do
        Hull.sweep(k,arch.points(steps),side,{{1.26,0.07},{1.29,0.055},{1.29,0},{0.66,0}},Parts.rubber)
    end
    Paint.sheet(k,0,3.035,(front+back)/2,2*half-0.14,front-back-0.14,Parts.iron)
end

-- Dark shelving stands behind the shutters. It steps back beside the hose reels.
local function lockersides(k)
    k:box(0,2.2,(0.42+back)/2+0.03,2.3,1.64,0.42-back-0.06,Parts.dark)
    k:box(0,2.13,1.07,1.1,1.5,1.24,Parts.dark)
    k:box(0,2.94,1.05,2.4,0.16,1.28,Parts.dark)
    k:box(0,2.13,front-0.03,2.4,1.46,0.05,red)
    for side=-1,1,2 do
        for _,z in ipairs({back+0.084,front-0.064}) do
            Parts.block(k,side*1.196,2.13,z,0.14,head-sill+0.12,z<0 and 0.16 or 0.12,red,0.04)
        end
        for _,z in ipairs(posts) do k:box(side*1.21,2.13,z,0.12,head-sill+0.02,0.1,red) end
        for i=2,#lockers do
            local p = lockers[i]
            Parts.shutter(k,side,1.2,p[1],sill+0.01,p[2],head-sill-0.02,Parts.zinc)
            if k.detail==0 then
                Parts.worn(k,side,half+0.002,{{1.385,p[1]+0.12*side,0.26,0.012,2},{1.365,p[1]-0.3,0.07,0.024,-14}})
            end
        end
    end
end

local function rear(k)
    k:box(0,2.13,back+0.05,0.9,1.4,0.05,Parts.dark)
    for side=-1,1,2 do k:box(side*0.79,2.13,back+0.035,0.7,1.42,0.05,red) end
    Parts.shutter(k:at(0,0,back+0.02,90),1,0,0,sill+0.01,0.88,head-sill-0.02,Parts.zinc)
    Parts.block(k,0,0.62,back+0.04,2.36,0.16,0.18,Parts.dark,0.03)
    for side=-1,1,2 do
        k:box(side*0.9,0.77,back+0.13,0.09,0.2,0.09,Parts.iron)
        k:box(side*1.06,1.98,back-0.022,0.095,0.17,0.012,Parts.red)
    end
    if k.detail>0 then return end
    for side=-1,1,2 do
        k:box(side*1.06,1.84,back,0.13,0.5,0.03,Parts.dark)
        k:box(side*1.06,1.78,back-0.022,0.095,0.12,0.012,Parts.amber)
        k:box(side*1.06,1.67,back-0.022,0.095,0.07,0.012,Parts.clear)
    end
    -- Fixed ladder to the walkway on the roof.
    for _,x in ipairs({0.6,0.86}) do
        Parts.rail(k,0.017,Parts.steel,{x,1.0,back+0.01, x,1.02,back-0.08, x,3.02,back-0.08, x,3.24,back+0.04, x,3.24,back+0.3, x,3.03,back+0.34})
    end
    for i=0,6 do k:rod(0.6,1.14+i*0.28,back-0.08,0.86,1.14+i*0.28,back-0.08,0.015,Parts.steel,3) end
end

local function roof(k)
    local r = 0.02
    for side=-1,1,2 do
        Parts.rail(k,r,Parts.steel,{side*1.1,3.04,0.9, side*1.1,3.2,0.84, side*1.1,3.2,-3.9, side*1.1,3.04,-3.96})
        k:box(side*1.292,2.93,-0.27,0.012,0.065,0.2,Parts.clear)
    end
    -- A scaling ladder rests in two brackets beside the walkway.
    for _,x in ipairs({-0.9,-0.56}) do k:box(x,3.14,-2.05,0.035,0.07,3.3,Parts.zinc) end
    if k.detail>0 then return end
    for _,z in ipairs({-3.3,-0.8}) do k:box(-0.73,3.07,z,0.46,0.08,0.06,Parts.iron) end
    for i=-5,5 do k:rod(-0.88,3.14,-2.05+i*0.29,-0.58,3.14,-2.05+i*0.29,0.015,Parts.zinc,3) end
end

-- The light bar spans the cab in a low, rounded housing.
local function lights(k)
    k:box(0,3.17,3.55,1.5,0.05,0.24,Parts.dark)
    for side=-1,1,2 do Parts.block(k,side*0.5,3.235,3.55,0.46,0.1,0.22,Parts.red,0.04) end
    k:box(0,3.23,3.55,0.44,0.08,0.18,Parts.iron)
end

return {
    paint=red, trim=M.iron+0xb8b3a6,
    draw=function(k)
        Chassis.rails(k)
        shell(k)
        lockersides(k)
        rear(k)
        roof(k)
        lights(k)
        monitor(k)
        for side=-1,1,2 do hose(k,side,lockers[1][1]) end
    end,
    distant=function(k)
        k:box(0,2.08,(front+back)/2,2.52,1.94,front-back,red)
        k:box(0,2.13,-1.72,2.55,1.4,4.3,Parts.zinc)
        k:box(0,1.28,(front+back)/2,2.55,0.1,front-back+0.02,yellow)
        k:box(0,3.2,3.55,1.5,0.12,0.24,Parts.red)
        k:box(0,0.96,0.14,2.52,0.32,3.16,red)
        monitor(k)
    end,
}
