local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Shape = require("games.linden.klint.airport.airfield.tug.shape")
local dark,plastic,vinyl,metal = 0x1f2223,0x34393a,0x2b2c2d,0x8e908a
local cloth = M.wear+0x59666a
local driver = 0.31

-- The door and side panels need an inner face, because the open glass shows the whole cabin.
local function lining(k,side)
    local _,stations = Shape.stations(k.detail)
    local rows = {}
    for i,x in ipairs(stations) do
        rows[i] = {{x,math.max(Shape.low(x),Shape.floor-0.02),side*0.65},{x,Shape.waist,side*0.665}}
    end
    Surface.skin(k,rows,plastic,side<0)
end

local function seat(k,z)
    k:box(-0.1,0.545,z,0.4,0.21,0.36,dark)
    Surface.pad(k,-0.13,0.705,z,0.5,0.13,0.47,vinyl,0.07,0.045,{plain=true})
    Surface.pad(k,0.125,1.02,z,0.12,0.56,0.46,vinyl,0.05,0.045,{lean=0.16})
    Surface.pad(k,0.182,1.4,z,0.085,0.17,0.27,vinyl,0.035,0.028,{lean=0.1,plain=true})
    if k.detail>0 then return end
    k:bevel(-0.15,0.772,z,0.36,0.014,0.31,cloth,0.006)
    for s=-1,1,2 do k:rod(0.163,1.28,z+s*0.06,0.176,1.34,z+s*0.06,0.008,metal,4) end
end

-- The wheel stands across the column, tilted towards the driver.
local function steering(k)
    local x,y,z,radius = -0.575,1.03,driver,0.175
    local c,s = math.cos(math.rad(32)),math.sin(math.rad(32))
    local points,steps = {},k.detail==0 and 16 or 8
    for i=0,steps do
        local a = 2*math.pi*i/steps
        local u = radius*math.cos(a)
        for _,v in ipairs({x+u*c,y-u*s,z+radius*math.sin(a)}) do points[#points+1] = v end
    end
    k:cord(0.0135,dark,points)
    k:rod(x,y-0.005,z,x-0.13,y-0.21,z,0.027,plastic,8)
    k:rod(x+0.012*s,y+0.012*c,z,x-0.03*s,y-0.03*c,z,0.042,dark,8)
    for i=0,2 do
        local a = i*2*math.pi/3
        local u,v = radius*math.cos(a),radius*math.sin(a)
        k:rod(x,y,z,x+u*c,y-u*s,z+v,0.009,metal,4)
    end
end

local function dashboard(k)
    Surface.pad(k,-0.83,0.89,0,0.25,0.18,1.28,plastic,0.05,0.045,{plain=true})
    k:box(-0.955,0.63,0,0.02,0.4,0.99,dark)
    Surface.pad(k,-0.79,1.005,driver,0.13,0.085,0.27,dark,0.03,0.025,{plain=true})
    if k.detail>0 then return end
    local face = k:at(-0.7235,0,0,90)
    Paint.face(face,-driver,1.006,0,0.19,0.046,M.backlit+0x5f9488)
    for i=0,3 do k:box(-0.702,0.92,-0.12-i*0.07,0.012,0.022,0.034,i==1 and 0xb7372c or metal) end
    k:rod(-0.72,0.93,0.06,-0.63,1.03,0.06,0.007,metal,4)
    k:ball(-0.63,1.035,0.06,0.02,dark)
    for i=0,1 do k:box(-0.78+i*0.012,0.53,driver-0.07+i*0.15,0.02,0.085,0.075,dark) end
end

-- A safety vest hangs over the spare seat.
local function vest(k)
    local z = -driver
    Surface.pad(k,0.135,1.135,z,0.17,0.37,0.49,M.wear+0xc9682a,0.06,0.05,{lean=0.16,plain=true})
    for s=-1,1,2 do Surface.beam(k,0.028,1.01,z+s*0.12,0.068,1.26,z+s*0.12,0.012,0.045,0xc9c8b6) end
end

return function(k)
    k:box(-0.355,0.43,0,1.23,0.025,0.99,dark)
    for side=-1,1,2 do
        k:box(-0.12,0.43,side*0.57,0.68,0.025,0.16,dark)
        lining(k,side)
        seat(k,side*driver)
    end
    dashboard(k)
    steering(k)
    if k.detail==0 then vest(k) end
end
