local P = require("games.linden.klint.motors.highside.palette")
local Paint = require("games.linden.scenery.traces.paint")
local Dyno = {}

local function fan(k)
    k:box(0,0.07,0,0.78,0.08,0.5,P.iron)
    for s=-1,1,2 do
        k:box(s*0.42,0.5,0,0.05,0.9,0.1,P.orange)
        k:rod(s*0.46,0.58,0,s*0.36,0.58,0,0.03,P.black,10)
    end
    for s=-1,1,2 do k:loop(0,0.58,s*0.14,0.36,0.36,0.018,P.orange,true,24) end
    for i=1,24 do
        local a = i*math.pi/12
        k:rod(0.36*math.cos(a),0.58+0.36*math.sin(a),-0.14,0.36*math.cos(a),0.58+0.36*math.sin(a),0.14,0.012,P.iron,4)
    end
    k:rod(0,0.58,-0.12,0,0.58,0.06,0.07,P.iron,14)
    for i=0,4 do
        local a = i*2*math.pi/5
        local c,s = math.cos(a),math.sin(a)
        k:tri(0.05*c,0.58+0.05*s,0.05,0.33*c-0.07*s,0.58+0.33*s+0.07*c,0.07,0.33*c+0.1*s,0.58+0.33*s-0.1*c,-0.04,P.steel)
        k:tri(0.05*c,0.58+0.05*s,0.05,0.33*c+0.1*s,0.58+0.33*s-0.1*c,-0.04,0.33*c-0.07*s,0.58+0.33*s+0.07*c,0.07,P.iron)
    end
    if k.detail>0 then return end
    for i=1,3 do k:loop(0,0.58,0.152,0.11*i-0.03,0.11*i-0.03,0.0035,P.chrome,true,16) end
    for i=0,7 do
        local a = i*math.pi/4
        k:rod(0,0.58,0.152,0.35*math.cos(a),0.58+0.35*math.sin(a),0.152,0.004,P.chrome,4)
    end
end

-- Power and torque of the last run, drawn from the axes upwards.
local function screen(k)
    k:bevel(0,0,0,0.72,0.44,0.05,P.black,0.01)
    if k.detail>0 then return end
    k:box(0,0,0.026,0.66,0.38,0.003,0x3f10242b)
    for i=0,4 do k:box(0.02,-0.13+i*0.07,0.0285,0.56,0.0015,0.001,0x3f2f5561) end
    local power,torque
    for i=0,18 do
        local t = i/18
        local x = -0.25+t*0.54
        local a,b = -0.14+0.27*t-0.06*math.max(0,t-0.82)*6,0.02+0.07*math.sin(t*2.6)
        if power then
            Paint.face(k,x-0.015,(a+power)/2,0.03,0.034,0.007,0x3fff7a35,math.deg(math.atan2(a-power,0.03)))
            Paint.face(k,x-0.015,(b+torque)/2,0.0305,0.034,0.006,0x3f52ead2,math.deg(math.atan2(b-torque,0.03)))
        end
        power,torque = a,b
    end
end

-- A low platform with the sunken roller. The machine faces local -Z, the fan blows at its engine.
function Dyno.draw(k)
    k:bevel(0,0.09,0,1.5,0.18,2.9,P.slate,0.02)
    k:tri(-0.5,0.18,1.45,-0.5,0.01,2.25,0.5,0.01,2.25,P.steel)
    k:tri(-0.5,0.18,1.45,0.5,0.01,2.25,0.5,0.18,1.45,P.steel)
    k:box(0,0.182,0.72,0.5,0.006,0.62,0x090b0c)
    k:rod(-0.24,0.1,0.72,0.24,0.1,0.72,0.145,P.steel,28)
    k:box(0,0.34,-0.98,0.26,0.32,0.06,P.orange)
    for s=-1,1,2 do
        k:box(s*0.1,0.3,-0.8,0.03,0.24,0.34,P.orange)
        k:post(s*0.66,0.18,-0.2,0.035,0.75,P.iron,0.035,10)
        k:box(s*0.752,0.15,0,0.006,0.03,2.8,P.ink)
    end
    fan(k:at(0,0.005,-1.92))
    local arm = k:at(-0.66,0,-1.2,38)
    arm:post(0,0.18,0,0.03,1.25,P.iron,0.03,10)
    screen(arm:at(0,1.56,0.04))
    if k.detail>0 then return end
    for i=-9,9 do
        Paint.sheet(k,-0.5,0.1825,i*0.14,0.2,0.012,0x5d6a70,45)
        Paint.sheet(k,0.5,0.1825,i*0.14,0.2,0.012,0x5d6a70,-45)
    end
    for s=-1,1,2 do k:cord(0.012,P.ink,{s*0.66,0.9,-0.2,s*0.22,0.99,-0.3}) end
    k:cord(0.015,P.black,{-0.66,0.2,-1.2,-0.9,0.02,-1.1,-0.95,0.02,-0.2,-0.76,0.06,0.1})
end

return Dyno
