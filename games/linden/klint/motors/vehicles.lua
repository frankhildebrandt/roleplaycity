local Models = require("games.linden.vehicles.catalog")
local Wheels = require("games.linden.vehicles.wheels")
local M = require("games.linden.scenery.materials")
local iron,steel = M.iron+0x293133,M.iron+0xb8bec0
local Vehicles = {}

-- Vehicle meshes supply radians and may tilt the part around either horizontal axis.
local function box(k,x,y,z,w,h,d,color,yaw,pitch,roll)
    k.g:box(k.x+k.c*x+k.s*z,k.y+y,k.z-k.s*x+k.c*z,w,h,d,color,k.yaw+(yaw or 0),pitch,roll)
end

-- Show the spokes on cars presented on a lift, on the rollers or in front of the tuner.
local function rims(k,spec)
    for s=-1,1,2 do
        local x = s*(spec.track+spec.radius*0.32+0.013)
        for t=-1,1,2 do
            local y,z = spec.radius,t*spec.axle
            k:tube(x,y,z,x+s*0.009,y,z,y*0.54,y*0.51,16,iron)
            for i=0,4 do k:box(x+s*0.011,y,z,0.015,y*1.07,0.03,steel,0,i*math.pi/5) end
            k:tube(x,y,z,x+s*0.024,y,z,0.067,0.059,10,iron)
        end
    end
end

-- Hand a frame to a vehicle builder that expects the methods of a bare geometry.
local function builder(k)
    k.triangle,k.box = k.tri,box
    return k
end

-- Cycles come in parts, so wheels and handlebar take their places on the frame.
local function cycle(k,spec,paint,show)
    local level = k.detail==0 and (show and 0 or 1) or 2
    spec.build(builder(k),level,paint,spec.accent)
    for s=-1,1,2 do spec.wheel(builder(k:at(0,spec.radius,s*spec.axle)),level,s<0) end
    local bar = builder(k:at(0,spec.handleY,spec.handleZ))
    spec.handlebar(bar,level,paint,spec.accent)
    spec.headlight(bar)
end

local function model(k,spec,paint,show)
    if spec.cycle then return cycle(k,spec,M.lacquer+paint,show) end
    builder(k)
    spec.build(k,k.detail==0 and (show and 0 or 1) or 2,M.lacquer+paint,0x26373e)
    Wheels.fixed(k,k.detail>0,spec)
    if k.detail==0 and show then rims(k,spec) end
end

local function display(k,x,z,yaw,spec,color,y,tuned)
    if k.detail==3 then return end
    local body = k:at(x,y,z,yaw)
    model(body,spec,color,tuned or y>0.1)
    if tuned and k.detail<2 then
        for s=-1,1,2 do
            body:box(s*0.68,1.161,2.1,0.082,0.53,0.25,iron)
            body:box(s*0.93,0.235,0,0.109,0.085,1.88,0x0152ead2)
        end
        body:box(0,1.436,2.13,2.045,0.061,0.303,iron)
        body:box(0,0.219,-2.36,1.95,0.047,0.287,iron)
    end
end

-- Draw a parked machine inside another building. That building supplies its own collider.
function Vehicles.show(k,x,z,turn,kind,paint)
    display(k,x,z,turn,Models[kind],paint,0.008)
end

function Vehicles.park(b,x,z,turn,kind,paint,y,tuned)
    local spec = Models[kind]
    y = y or 0.008
    b:part(display,x,z,turn,spec,paint,y,tuned)
    b:solid(x,y+spec.height/2,z,spec.halfWidth*2,spec.height,spec.halfLength*2,turn)
end

-- Stripped shells rest on steel beams. Leave the axles bare for the salvage stacks.
local function shells(k,x,z,turn,color)
    if k.detail>2 then return end
    for level=0,1 do
        local a = k:at(x,0.026+level*1.67,z,turn+level*176)
        a.triangle,a.box = a.tri,box
        Models[2+level].build(a,2,level==0 and M.iron+0x814933 or M.iron+color,0x44332e)
        for s=-1,1,2 do
            a:box(0,0.085,s*1.12,2.24,0.17,0.25,iron)
            for t=-1,1,2 do a:box(s*1.12,0.82,t*1.12,0.13,1.65,0.15,M.iron+0x55403a) end
            if k.detail<2 then
                a:box(s*1.19,0.58,0,0.039,0.109,2.32,0x926642)
                a:box(s*1.19,1.32,0,0.039,0.117,2.32,0x75513a)
            end
        end
    end
end

function Vehicles.stack(b,x,z,turn,color)
    b:part(shells,x,z,turn,color)
    b:solid(x,1.64,z,2.47,3.28,4.76,turn)
end

-- The sling, cable drum and amber lights are mounted in the pickup bed.
local function wrecker(k,x,z,angle)
    if k.detail>2 then return end
    local a = k:at(x,0.008,z,angle)
    a:box(0,1.967,-0.1,1.46,0.085,0.26,iron)
    a:box(0,2.073,-0.1,1.32,0.131,0.236,0x01ff9e1b)
    a:box(0,1.036,1.5,1.57,0.53,1.51,iron)
    a:tube(-0.49,1.54,1.43,0.49,1.54,1.43,0.258,0.258,10,steel)
    for s=-1,1,2 do
        a:rod(s*0.72,1.08,0.85,s*0.27,2.72,2.79,0.139,0xe5a239)
        a:rod(s*0.72,1.13,2.29,s*0.27,2.72,2.79,0.108,iron)
        a:rod(s*0.27,2.72,2.79,s*0.65,0.73,3.54,0.031,steel)
        a:box(s*0.669,0.71,3.54,0.145,0.15,0.94,0xeba324)
    end
    a:box(0,0.7,3.26,1.48,0.162,0.176,iron)
    a:rod(-0.33,2.72,2.79,0.33,2.72,2.79,0.165,steel,8)
    a:rod(0,1.65,1.45,0,2.88,2.79,0.034,iron)
end

function Vehicles.tow(b,x,z,paint)
    Vehicles.park(b,x,z,180,6,paint)
    b:part(wrecker,x,z,180)
    b:solid(x,1.76,z-2.37,1.65,2.52,3.29)
end

return Vehicles
