local M = require("games.linden.scenery.materials")
local Bike = {}
local coal,steel,frame = M.wear+0x1b1c1e,M.iron+0xa9b0b3,M.iron+0x24272a

-- The axle of an upright wheel points along local Z.
local function wheel(k,x,y)
    for s=-1,1,2 do k:loop(x,y,s*0.026,0.285,0.285,0.05,coal,true,22) end
    k:loop(x,y,0,0.225,0.225,0.016,steel,true,22)
    for i=0,9 do
        local a = i*math.pi/5
        k:rod(x,y,i%2*0.05-0.025,x+0.22*math.cos(a),y+0.22*math.sin(a),0,0.005,steel,3)
    end
    k:rod(x,y,-0.06,x,y,0.06,0.04,steel,10)
end

local function flatWheel(k,x,y)
    for i=0,1 do k:loop(x,y+i*0.05,0,0.285,0.285,0.05,coal,false,22) end
    k:loop(x,y+0.03,0,0.225,0.225,0.016,steel,false,22)
    for i=0,4 do
        local a = i*math.pi/5
        local u,v = 0.22*math.cos(a),0.22*math.sin(a)
        k:rod(x-u,y+0.03,-v,x+u,y+0.03,v,0.005,steel,3)
    end
end

-- The V-twin points along local X. Its crankcase sits at 0.41 m.
function Bike.engine(k)
    k:bevel(0,0.41,0,0.36,0.24,0.26,steel,0.03)
    k:rod(-0.02,0.4,0.13,-0.02,0.4,0.17,0.1,frame,14)
    for s=-1,1,2 do
        local u = s*0.15
        k:rod(u*0.25,0.5,0,u,0.74,0,0.07,frame,10)
        for i=1,4 do
            local x,y = u*(0.25+i*0.15),0.5+i*0.048
            k:rod(x-s*0.006,y-0.008,0,x+s*0.006,y+0.008,0,0.1,steel,12)
        end
    end
end

local function chassis(k,paint)
    for s=-1,1,2 do
        k:cord(0.027,steel,{0.14*s,0.68,0.08, 0.22+0.1*s,0.5,0.17, 0.12,0.27,0.19, -0.9,0.3,0.19})
    end
    local function bar(x,y,u,v,z) k:rod(x,y,z or 0,u,v,z or 0,0.019,frame,6) end
    bar(0.44,0.84,-0.25,0.73) bar(0.44,0.84,0.27,0.27) bar(-0.22,0.27,-0.25,0.73)
    for s=-1,1,2 do
        local z = s*0.1
        bar(0.27,0.27,-0.22,0.27,z) bar(-0.22,0.34,-0.72,0.34,z) bar(-0.25,0.73,-0.86,0.76,z)
        k:rod(-0.62,0.37,z,-0.52,0.73,z,0.026,steel,8)
        k:rod(0.44,0.98,z,0.7,0.36,z,0.022,steel,8)
        k:rod(0.38,1.04,s*0.2,0.28,1.03,s*0.39,0.018,coal,6)
    end
    k:rod(0.42,1.01,-0.2,0.42,1.01,0.2,0.014,steel,6)
    k:rod(0.56,0.88,0,0.66,0.86,0,0.095,frame,14)
    k:rod(0.66,0.86,0,0.67,0.858,0,0.08,0xe9e4d2,14)
    k:oval(0.1,0.87,0,0.29,0.12,0.14,12,paint)
    k:bevel(-0.45,0.8,0,0.52,0.08,0.25,coal,0.03)
end

-- A bike without its front wheel stands on the lift. Local +X is its front, Y starts at the floor.
function Bike.draw(k,paint)
    k:box(0,0.37,0,2.3,0.06,0.72,M.iron+0x8a3226)
    k:box(0,0.03,0,1.7,0.06,0.6,frame)
    for s=-1,1,2 do
        for t=-1,1,2 do k:rod(-0.75*t,0.06,s*0.26,0.75*t,0.34,s*0.26,0.025,frame,6) end
    end
    local top = k:at(0,0.4,0)
    wheel(top,-0.72,0.335)
    flatWheel(top,0.8,0.05)
    top:box(0.02,0.13,0,0.34,0.26,0.3,M.planks+0x6d4a33)
    Bike.engine(top)
    chassis(top,paint)
end

return Bike
