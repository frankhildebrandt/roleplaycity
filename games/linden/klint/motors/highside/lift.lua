local P = require("games.linden.klint.motors.highside.palette")
local Paint = require("games.linden.scenery.traces.paint")
local half,wide,pin,arm = 1.16,0.37,0.11,1.72

-- The ram pushes one arm up. Its barrel stays as long as it is, the chrome rod slides out.
local function ram(k,y,z)
    local foot,toe,barrel = 0.13,0.5,0.5
    local t = barrel/math.sqrt((y-foot)^2+(z-toe)^2)
    local u,v = foot+(y-foot)*t,toe+(z-toe)*t
    k:rod(0,foot,toe,0,u,v,0.048,P.iron,10)
    k:rod(0,u,v,0,y,z,0.027,P.chrome,10)
    k:rod(-0.28,y,z,0.28,y,z,0.024,P.steel,8)
end

-- Two crossed arms on each side keep their length. Their pins roll apart in the frame and the deck as it sinks.
local function scissors(k,top)
    local span = math.sqrt(arm^2-(top-pin)^2)/2
    for s=-1,1,2 do
        k:tube(s*0.28,pin,-span,s*0.28,top,span,0.042,0.042,4,P.orange)
        k:tube(s*0.21,pin,span,s*0.21,top,-span,0.042,0.042,4,P.orange)
        for t=-1,1,2 do
            k:rod(s*0.18,pin,t*span,s*0.33,pin,t*span,0.034,P.steel,10)
            k:rod(s*0.18,top,t*span,s*0.33,top,t*span,0.034,P.steel,10)
        end
    end
    k:rod(-0.33,(top+pin)/2,0,0.33,(top+pin)/2,0,0.028,P.steel,10)
    ram(k,pin+(top-pin)*0.68,-0.36*span)
end

local function base(k)
    for s=-1,1,2 do
        k:box(s*0.29,0.055,0,0.09,0.07,1.9,P.iron)
        k:box(0,0.055,s*0.93,0.67,0.07,0.09,P.iron)
        for t=-1,1,2 do k:post(s*0.29,0.09,t*0.93,0.018,0.012,P.chrome) end
    end
end

-- Raised lozenges turn a plain sheet into tread plate.
local function tread(k,y)
    for i=-10,10 do
        for j=-2,2 do
            Paint.sheet(k,j*0.13+(i%2)*0.05-0.025,y,i*0.108,0.052,0.014,0xaeb6b6,(i+j)%2==0 and 45 or -45)
        end
    end
end

-- Two jaws hold the front tyre, a screw with a cross handle closes them.
local function clamp(k)
    k:box(0,0.035,-0.94,0.5,0.07,0.1,P.iron)
    for s=-1,1,2 do
        k:box(s*0.1,0.17,-0.8,0.026,0.3,0.34,P.orange)
        k:box(s*0.085,0.17,-0.8,0.01,0.24,0.28,P.rubber)
        k:rod(s*0.11,0.16,-0.8,s*0.24,0.16,-0.8,0.015,P.chrome,8)
    end
    k:rod(0.25,0.09,-0.8,0.25,0.23,-0.8,0.012,P.chrome,6)
end

-- A post with one button for each way, its cable runs to the frame.
local function control(k,x,z)
    k:box(x,0.01,z,0.24,0.02,0.24,P.iron)
    k:box(x,0.5,z,0.07,0.96,0.07,P.iron)
    k:bevel(x,1.03,z,0.17,0.26,0.13,P.orange,0.02)
    for s=-1,1,2 do
        k:box(x+0.088,1.03,z,0.008,0.2,0.1,P.black)
        k:rod(x+0.088,1.03+s*0.05,z,x+0.108,1.03+s*0.05,z,0.026,s>0 and 0x3f8f5a or P.black,12)
    end
    k:cord(0.013,P.black,{x-0.03,0.05,z,x-0.14,0.02,z-0.1,0.46,0.02,0.24,0.34,0.05,0.3})
end

-- The ramp swings on its hinge. It lies on the floor below a sunken deck and hangs down from a raised one.
local function ramp(k,h)
    local y,z = h-0.04,half+0.02
    local drop = math.min(0.5,y-0.03)
    local run = math.sqrt(0.55^2-drop^2)
    for s=-1,1,2 do k:tube(s*0.19,y,z,s*0.19,y-drop,z+run,0.024,0.024,4,P.orange) end
    for i=0,6 do
        local t = (i+0.5)/7
        k:rod(-0.18,y-drop*t,z+run*t,0.18,y-drop*t,z+run*t,0.014,P.iron,6)
    end
end

-- A hydraulic bike lift. The machine faces local -Z and rolls up over the ramp at +Z.
local Lift = {}

-- What never moves: the frame on the floor and the control beside it.
function Lift.base(k,x,z)
    base(k)
    if k.detail==0 then control(k,x,z) end
end

-- Everything between the floor and a deck whose top is at height h.
function Lift.linkage(k,h)
    scissors(k,h-0.11)
    ramp(k,h)
end

-- The deck with its clamp. The origin is the middle of its top.
function Lift.deck(k)
    k:bevel(0,-0.045,0,2*wide,0.09,2*half,P.slate,0.012)
    for s=-1,1,2 do k:box(s*(wide+0.004),-0.045,0,0.012,0.034,2*half-0.1,P.ink) end
    clamp(k)
    if k.detail>0 then return end
    k:box(0,0.001,0,2*wide-0.06,0.002,2*half-0.06,P.steel)
    tread(k,0.0035)
    for s=-1,1,2 do
        k:rod(s*0.2,-0.04,half+0.006,s*0.25,-0.04,half+0.006,0.02,P.chrome,8)
        k:loop(s*(wide+0.02),-0.05,0.55,0.03,0.03,0.006,P.chrome,true,10)
    end
end

return Lift
