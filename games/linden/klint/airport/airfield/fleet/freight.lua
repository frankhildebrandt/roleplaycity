local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Hull = require("games.linden.klint.airport.airfield.fleet.hull")
local Parts = require("games.linden.klint.airport.airfield.fleet.parts")
local Chassis = require("games.linden.klint.airport.airfield.fleet.chassis")
local ivory,yellow,cloth = M.iron+0xbdb9a9,M.iron+0xd7ad48,M.wear+0x455b62
local back,front,half = -4.22,1.76,1.29
local low,high = 1.13,3.88

-- Aluminium rails frame the walls. The corners are round and the roof falls away at its edge.
local function shell(k,wall)
    local plan = Hull.plan(2*half,back,front,0.06,k.detail==0 and 2 or 1,{},true)
    Hull.wrap(k,plan,{{-0.05,low},{0,low+0.02},{0,1.27},{-0.018,1.285},{-0.018,3.74},{0,3.755},{0,3.84},{-0.05,high}},
        {Parts.zinc,Parts.zinc,Parts.zinc,wall,Parts.zinc,Parts.zinc,Parts.zinc})
    Paint.sheet(k,0,high,(front+back)/2,2*half-0.1,front-back-0.1,Parts.zinc)
    k:box(0,low+0.005,(front+back)/2,2*half-0.12,0.02,front-back-0.12,Parts.iron)
    for side=-1,1,2 do Parts.mark(k,side,half+0.0015,1.2,(front+back)/2,front-back-0.3,0.045,yellow) end
end

-- Tarpaulin hangs in shallow folds. Straps pull it down to the rail.
local function curtain(k,side)
    local count,z0,z1 = k.detail==0 and 20 or 1,back+0.16,front-0.12
    local rows = {}
    for i=0,count do
        local z = z0+(z1-z0)*i/count
        local fold = k.detail==0 and 0.012*math.sin(i*2.1)+0.007*math.sin(i*0.9) or 0
        rows[i+1] = {{side*(half-0.012),1.25,z},{side*(half+0.006+fold*0.6),1.35,z},{side*(half+0.006+fold),2.4,z},{side*(half-0.012),3.72,z}}
    end
    Surface.smooth(k,60,function() Surface.skin(k,rows,cloth,side<0) end)
    local x = side*(half+0.026)
    for i=1,6 do
        local z = z0+(z1-z0)*(i-0.5)/6
        Parts.mark(k,side,half+0.028,1.47,z,0.045,0.5,Parts.seal)
        if k.detail==0 then
            k:box(x,1.41,z,0.03,0.11,0.07,Parts.steel)
            k:box(side*(half+0.006),1.19,z,0.02,0.11,0.05,Parts.steel)
        end
    end
end

-- The insulated walls are joined from panels and protected by a rubbing strip.
local function insulated(k,side)
    for i=1,4 do
        Parts.mark(k,side,half-0.0165,2.51,back+(front-back)*i/5,0.012,2.44,Parts.seal)
    end
    k:box(side*(half-0.006),1.52,(front+back)/2,0.03,0.09,front-back-0.36,Parts.rubber)
end

-- The refrigeration unit hangs on the front wall and reaches over the cab.
local function cooler(k)
    k:bevel(0,3.5,front+0.27,1.86,0.62,0.56,ivory,0.09)
    k:box(0,3.5,front+0.55,1.36,0.4,0.025,Parts.dark)
    Parts.slats(k,0,3.32,front+0.564,1.3,0.36,0.018,k.detail==0 and 6 or 2,Parts.iron)
    if k.detail>0 then return end
    for side=-1,1,2 do Parts.mark(k,side,0.932,3.5,front+0.27,0.34,0.36,Parts.iron) end
    k:cord(0.028,Parts.rubber,{0.7,3.2,front+0.2, 0.7,2.2,front+0.09, 0.7,1.1,front+0.06})
end

-- Two doors in a rubber seal. Four locking bars turn in brackets and end in cams above and below.
local function doors(k,paint)
    k:box(0,2.515,back-0.012,2.42,2.45,0.03,Parts.seal)
    for side=-1,1,2 do
        Parts.block(k,side*0.603,2.515,back-0.034,1.17,2.39,0.04,paint,0.012)
        for _,x in ipairs({0.2,0.86}) do
            k:rod(side*x,1.22,back-0.078,side*x,3.8,back-0.078,0.017,Parts.steel,k.detail==0 and 5 or 3)
            if k.detail==0 then
                for _,y in ipairs({1.25,1.72,3.76}) do k:box(side*x,y,back-0.068,0.1,0.06,0.036,Parts.zinc) end
                k:rod(side*x,1.78,back-0.1,side*(x+0.3),1.75,back-0.1,0.014,Parts.steel,5)
                k:box(side*(x+0.3),1.75,back-0.082,0.05,0.09,0.03,Parts.iron)
            end
        end
        if k.detail==0 then
            for i=0,3 do k:box(side*1.2,1.5+i*0.64,back-0.05,0.1,0.075,0.05,Parts.zinc) end
            local f = k:at(0,0,back-0.0555,180)
            for _,m in ipairs({{0.42,1.68,0.2,0.014,5},{0.56,1.66,0.05,0.03,-20},{0.34,1.86,0.07,0.011,24},{0.7,1.32,0.24,0.012,-3}}) do
                Paint.face(f,side*m[1],m[2],0,m[3],m[4],Parts.bare,side*m[5])
            end
        end
    end
end

local function beacons(k)
    for side=-1,1,2 do Parts.beacon(k,side*0.8,3.13,3.8,0xb2661a) end
end

return function(cold)
    local paint = cold and ivory or M.iron+0x455b62
    return {
        paint=ivory, trim=Parts.iron,
        draw=function(k)
            Chassis.lorry(k)
            shell(k,paint)
            for side=-1,1,2 do (cold and insulated or curtain)(k,side) end
            if cold then cooler(k) end
            doors(k,paint)
            Chassis.tail(k,back-0.06)
            beacons(k)
        end,
        distant=function(k)
            k:box(0,2.495,(front+back)/2,2*half,2.77,front-back,paint)
            k:box(0,1.2,(front+back)/2,2*half+0.02,0.14,front-back+0.02,Parts.zinc)
            Chassis.rails(k)
            if cold then k:box(0,3.5,front+0.27,1.86,0.62,0.56,ivory) end
        end,
    }
end
