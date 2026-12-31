local M = require("games.linden.scenery.materials")
local track = require("games.linden.vehicles.chassis").track
local rubber,reflector = M.asphalt+0x283335,M.lacquer+0xf2bc42
local half,foot,top,height = 0.785,0.095,0.034,0.122

-- Each insert replaces the rubber on the approach face and crown. The back stays dark.
local function band(k,a,b,color)
    k:tri(a,0,-foot,a,height,-top,b,height,-top,color)
    k:tri(a,0,-foot,b,height,-top,b,0,-foot,color)
    k:tri(a,height,-top,a,height,top,b,height,top,color)
    k:tri(a,height,-top,b,height,top,b,height,-top,color)
    k:tri(-half,0,foot,b,height,top,a,height,top,rubber)
end

-- Close the two trapezoidal ends, leaving the underside flush with the slab.
local function block(k)
    band(k,-half,-0.63,rubber)
    band(k,-0.63,-0.35,reflector)
    band(k,-0.35,0.35,rubber)
    band(k,0.35,0.63,reflector)
    band(k,0.63,half,rubber)
    k:tri(-half,0,foot,half,0,foot,half,height,top,rubber)
    for s=-1,1,2 do
        local x = s*half
        k:tri(x,0,-s*foot,x,height,-s*top,x,height,s*top,rubber)
        k:tri(x,0,-s*foot,x,height,s*top,x,0,s*foot,rubber)
    end
end

local function face(y)
    return -foot+(foot-top)*y/height-0.003
end

-- The tyre contact patch stops short of the block. The tread rubs its upper edge.
local function approach(k,distance,seed)
    local drift = (seed%7-3)*0.035
    local ink = M.wear+(distance<1 and 0x414341 or 0x4a4b48)
    local tip = -0.29
    for side=-1,1,2 do
        local u = side*track
        local tail = tip-0.8-0.036*((seed+side)%6)+distance*0.17
        k:tri(u+drift-0.04,0.005,tail,u-0.095,0.005,tip,u+0.095,0.005,tip,ink)
        k:tri(u+drift-0.04,0.005,tail,u+0.095,0.005,tip,u+drift+0.04,0.005,tail-0.07,ink)
        local x = side*0.71
        k:tri(x-0.046,0.077,face(0.077),x-0.035,0.115,face(0.115),x+0.055,0.119,face(0.119),M.wear+0x192022)
    end
end

return function(k,x,z,distance)
    local stop = k:at(x,0,z)
    block(stop)
    if distance<3 then approach(stop,distance,math.floor(x*19+k.y*7+k.yaw*13)) end
end
