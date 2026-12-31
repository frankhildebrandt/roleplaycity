local M = require("games.linden.scenery.materials")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Hull = require("games.linden.klint.airport.airfield.fleet.hull")
local Parts = require("games.linden.klint.airport.airfield.fleet.parts")
local Wheel = require("games.linden.klint.airport.airfield.fleet.wheel")
local frame = M.iron+0x2f3435
local Chassis = {rear=-3.39,front=-2.14}
local guards = Hull.arch(Chassis.rear,Chassis.front,0.72,Wheel.hub,0.57)

function Chassis.wheels(k)
    Wheel.axle(k,3.04,false)
    Wheel.axle(k,Chassis.front,true)
    Wheel.axle(k,Chassis.rear,true)
end

function Chassis.rails(k)
    if k.detail>1 then return k:box(0,0.93,-0.95,0.9,0.24,6.5,frame) end
    for side=-1,1,2 do k:box(side*0.41,0.93,-0.95,0.09,0.24,6.5,frame) end
    if k.detail>0 then return end
    for _,z in ipairs({-2.76,-0.6,1.2}) do k:box(0,0.93,z,0.74,0.13,0.12,frame) end
end

-- Rolled mudguards above the twin axles end in rubber flaps.
local function mudguard(k,side)
    local points = guards.points(k.detail==0 and 4 or 3)
    Hull.sweep(k,points,side,{{0.72,0.022},{1.28,0.022},{1.28,-0.012},{0.72,0}},Parts.rubber)
    k:box(side*0.99,0.42,-3.965,0.52,0.6,0.016,Parts.rubber)
    k:box(side*0.6,1.0,-2.765,0.3,0.05,0.05,frame)
end

-- The fuel tank hangs in two straps. Batteries sit behind a ribbed cover on the other side.
local function tank(k)
    if k.detail>0 then return k:box(0.95,0.78,0.86,0.56,0.54,1.24,Parts.zinc) end
    Surface.pad(k,0.95,0.78,0.86,0.56,0.54,1.24,Parts.zinc,0.14,0.05,{plain=true})
    for _,z in ipairs({0.5,1.22}) do
        k:box(0.95,0.78,z,0.578,0.558,0.05,Parts.iron)
        k:box(0.72,1.03,z,0.4,0.06,0.07,frame)
    end
    k:post(1.02,1.04,0.86,0.06,0.035,Parts.dark,0.055,10)
    Parts.worn(k,1,1.233,{{0.6,0.8,0.21,0.014,3},{0.92,0.94,0.05,0.03,-22}})
end

local function battery(k)
    Parts.block(k,-0.95,0.8,1.12,0.54,0.46,0.62,Parts.dark,0.035)
    k:rod(-1.02,0.76,0.02,-1.02,0.76,0.66,0.15,Parts.iron,k.detail==0 and 8 or 4)
    if k.detail>0 then return end
    for i=-1,1 do k:box(-1.224,0.8+i*0.12,1.12,0.012,0.03,0.52,Parts.iron) end
    for _,z in ipairs({0.93,1.31}) do k:box(-1.226,1.0,z,0.016,0.1,0.035,Parts.steel) end
end

-- Low rails keep people from falling under the flank.
local function rail(k,side)
    for _,y in ipairs({0.56,0.82}) do k:box(side*1.255,y,-0.77,0.03,0.09,1.42,Parts.zinc) end
    if k.detail>0 then return end
    for _,z in ipairs({-1.25,-0.3}) do k:box(side*1.225,0.79,z,0.035,0.62,0.05,frame) end
end

-- Lamp units, a bar at bumper height and the buffers that meet the loading platform.
function Chassis.tail(k,z)
    Parts.block(k,0,0.56,z+0.12,2.3,0.12,0.1,Parts.zinc,0.02)
    for side=-1,1,2 do
        k:box(side*1.0,0.84,z+0.09,0.42,0.15,0.06,Parts.dark)
        k:box(side*1.09,0.84,z+0.056,0.16,0.105,0.014,Parts.red)
        if k.detail==0 then
            k:box(side*0.55,0.74,z+0.14,0.07,0.36,0.07,frame)
            k:box(side*0.55,0.98,z+0.035,0.13,0.2,0.07,Parts.rubber)
            k:box(side*0.95,0.84,z+0.056,0.07,0.105,0.014,Parts.amber)
            k:box(side*0.87,0.84,z+0.056,0.06,0.105,0.014,Parts.clear)
        end
    end
end

function Chassis.lorry(k)
    Chassis.rails(k)
    for side=-1,1,2 do
        mudguard(k,side)
        rail(k,side)
    end
    tank(k)
    battery(k)
end

return Chassis
