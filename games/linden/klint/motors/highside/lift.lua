local P = require("games.linden.klint.motors.highside.palette")
local Paint = require("games.linden.scenery.traces.paint")
local half,wide = 1.16,0.37

-- Two crossed arms on each side, joined by pins that roll in the frame below and the deck above.
local function scissors(k,top)
    for s=-1,1,2 do
        k:tube(s*0.28,0.11,-0.74,s*0.28,top,0.74,0.042,0.042,4,P.orange)
        k:tube(s*0.21,0.11,0.74,s*0.21,top,-0.74,0.042,0.042,4,P.orange)
        for t=-1,1,2 do
            k:rod(s*0.18,0.11,t*0.74,s*0.33,0.11,t*0.74,0.034,P.steel,10)
            k:rod(s*0.18,top,t*0.74,s*0.33,top,t*0.74,0.034,P.steel,10)
        end
    end
    k:rod(-0.33,(top+0.11)/2,0,0.33,(top+0.11)/2,0,0.028,P.steel,10)
    local y,z = 0.11+(top-0.11)*0.68,-0.27
    k:rod(0,0.13,0.5,0,(y+0.13)/2,0.11,0.048,P.iron,10)
    k:rod(0,(y+0.13)/2,0.11,0,y,z,0.027,P.chrome,10)
    k:rod(-0.28,y,z,0.28,y,z,0.024,P.steel,8)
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
local function clamp(k,h)
    k:box(0,h+0.035,-0.94,0.5,0.07,0.1,P.iron)
    for s=-1,1,2 do
        k:box(s*0.1,h+0.17,-0.8,0.026,0.3,0.34,P.orange)
        k:box(s*0.085,h+0.17,-0.8,0.01,0.24,0.28,P.rubber)
        k:rod(s*0.11,h+0.16,-0.8,s*0.24,h+0.16,-0.8,0.015,P.chrome,8)
    end
    k:rod(0.25,h+0.09,-0.8,0.25,h+0.23,-0.8,0.012,P.chrome,6)
end

local function pedal(k)
    k:bevel(0.78,0.05,0.42,0.2,0.1,0.28,P.orange,0.02)
    for s=-1,1,2 do k:box(0.78+s*0.045,0.108,0.44,0.065,0.03,0.14,P.black) end
    k:cord(0.013,P.black,{0.7,0.045,0.34,0.58,0.02,0.18,0.46,0.02,0.24,0.34,0.05,0.3})
end

-- The ramp hangs from its hinge: two rails with rungs between them.
local function ramp(k,h)
    local low,far = h-0.5,half+0.17
    for s=-1,1,2 do k:tube(s*0.19,h-0.04,half+0.02,s*0.19,low,far,0.024,0.024,4,P.orange) end
    for i=0,6 do
        local t = (i+0.5)/7
        local y,z = h-0.04+(low-h+0.04)*t,half+0.02+(far-half-0.02)*t
        k:rod(-0.18,y,z,0.18,y,z,0.014,P.iron,6)
    end
end

-- A hydraulic bike lift. The machine faces local -Z and rolls up over the ramp at +Z.
return function(k,h)
    base(k)
    scissors(k,h-0.11)
    k:bevel(0,h-0.045,0,2*wide,0.09,2*half,P.slate,0.012)
    for s=-1,1,2 do k:box(s*(wide+0.004),h-0.045,0,0.012,0.034,2*half-0.1,P.ink) end
    clamp(k,h)
    ramp(k,h)
    if k.detail>0 then return end
    k:box(0,h+0.001,0,2*wide-0.06,0.002,2*half-0.06,P.steel)
    tread(k,h+0.0035)
    pedal(k)
    for s=-1,1,2 do
        k:rod(s*0.2,h-0.04,half+0.006,s*0.25,h-0.04,half+0.006,0.02,P.chrome,8)
        k:loop(s*(wide+0.02),h-0.05,0.55,0.03,0.03,0.006,P.chrome,true,10)
    end
end
