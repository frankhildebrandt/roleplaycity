local P = require("games.linden.klint.motors.highside.palette")
local Mount = require("games.linden.klint.motors.highside.mount")
local Machine = require("games.linden.klint.motors.highside.machine")
local Forms = require("games.linden.vehicles.cycles.forms")
local Tyres = {}

local groove = 0x0e1113

-- A new tyre without its rim. The axle points along local X, two grooves run around the tread.
function Tyres.tyre(k,x,y,z,r,w,yaw)
    local near = k.detail==0
    Forms.ring(Mount.new(k,x,y,z,yaw),near and 14 or 8,near and {
        {-w*0.7,r*0.69,P.black},{-w,r*0.84,P.rubber},{-w*0.6,r*0.965,groove},{-w*0.42,r*0.98,0x1d2124},
        {w*0.6,r*0.965,P.rubber},{w,r*0.84,P.rubber},{w*0.7,r*0.69,0x101315},
    } or {{-w,r*0.72,P.rubber},{-w*0.6,r,P.rubber},{w*0.6,r,P.rubber},{w,r*0.72,groove}},0,0)
end

-- Three rows of tyres on a wall rack with sloping rails.
function Tyres.rack(k,w)
    for i=0,3 do
        local x = (i/3-0.5)*w
        k:box(x,1.35,0.03,0.05,2.6,0.06,P.iron)
        for row=0,2 do k:rod(x,0.42+row*0.84,0.04,x,0.3+row*0.84,0.6,0.02,P.iron,8) end
    end
    for row=0,2 do
        k:rod(-w/2,0.4+row*0.84,0.12,w/2,0.4+row*0.84,0.12,0.018,P.orange,8)
        k:rod(-w/2,0.32+row*0.84,0.5,w/2,0.32+row*0.84,0.5,0.018,P.orange,8)
    end
    local n = math.floor((w-0.1)/0.29)
    for row=0,2 do
        for i=1,n do
            if (i*3+row*5)%11~=0 then
                local wide = (i+row)%3==0 and 0.062 or 0.092
                Tyres.tyre(k,(i-(n+1)/2)*0.29,0.62+row*0.84,0.31,0.32,wide,0)
            end
        end
    end
end

function Tyres.pile(k,count)
    for i=0,count-1 do
        local r,w = 0.318,0.085
        for _,ring in ipairs({{r*0.99,0.02},{r,0.075},{r*0.97,0.13}}) do
            k:post(i%2*0.02,i*0.172+ring[2],0,ring[1],0.045,P.rubber,ring[1]*0.995,20)
        end
        k:post(i%2*0.02,i*0.172+0.004,0,r*0.93,0.164,0x1a1e21,r*0.93,20)
    end
    k:post((count-1)%2*0.02,count*0.172-0.003,0,0.215,0.004,0x0a0c0d,0.215,20)
end

-- The changer: a turntable with four claws, the mounting arm and the bead breaker at its side.
function Tyres.changer(k)
    k:bevel(0,0.38,0,0.62,0.76,0.7,P.orange,0.03)
    k:post(0,0.76,0,0.1,0.09,P.iron,0.09,14)
    k:post(0,0.85,0,0.29,0.035,P.steel,0.29,8)
    for i=0,3 do
        local a = i*math.pi/2+0.4
        k:rod(0.1*math.cos(a),0.9,0.1*math.sin(a),0.27*math.cos(a),0.9,0.27*math.sin(a),0.022,P.iron,6)
        k:box(0.25*math.cos(a),0.925,0.25*math.sin(a),0.05,0.07,0.05,P.chrome)
    end
    k:box(0,1.1,-0.42,0.15,1.5,0.14,P.slate)
    k:box(0,1.83,-0.16,0.11,0.1,0.66,P.slate)
    k:rod(0,1.13,0.12,0,1.95,0.12,0.026,P.chrome,10)
    k:box(0.04,1.11,0.12,0.16,0.035,0.06,P.chrome)
    k:box(-0.47,0.48,0.02,0.07,0.34,0.4,P.iron)
    k:rod(-0.31,0.66,-0.2,-0.5,0.56,0.02,0.035,P.iron,8)
    if k.detail>0 then return end
    for i=-1,1 do k:box(i*0.17,0.075,0.42,0.12,0.02,0.16,P.steel) end
    k:cord(0.011,0xd8b23a,{0.28,0.6,-0.3,0.42,0.3,-0.36,0.38,0.02,-0.5,0.05,0.015,-0.66})
    k:rod(0.34,1.3,-0.42,0.34,1.3,-0.5,0.06,P.cream,14)
    k:rod(0.34,1.3,-0.415,0.34,1.3,-0.41,0.05,P.black,14)
    k:rod(0.08,1.3,-0.44,0.34,1.3,-0.44,0.012,P.steel,6)
end

-- The balancer shows its reading on a small screen behind the hood.
function Tyres.balancer(k)
    k:bevel(0,0.44,0,0.74,0.88,0.44,P.slate,0.03)
    k:box(0,0.9,0.02,0.78,0.035,0.5,P.black)
    k:rod(0.1,0.74,0.2,0.1,0.74,0.56,0.022,P.chrome,12)
    Machine.wheel(k,0.1,0.74,0.42,90,true)
    k:box(-0.12,1.24,-0.15,0.05,0.66,0.05,P.iron)
    k:bevel(-0.02,1.52,-0.1,0.5,0.34,0.07,P.black,0.012)
    if k.detail>0 then return end
    k:box(-0.02,1.52,-0.063,0.44,0.28,0.004,0x3f17323c)
    for s=-1,1,2 do
        k:box(-0.02+s*0.1,1.54,-0.06,0.13,0.11,0.003,0x3f52ead2)
        k:box(-0.02+s*0.1,1.54,-0.058,0.09,0.07,0.003,0x3f17323c)
        for i=0,2 do k:box(-0.02+s*0.1,1.43+i*0.012,-0.06,0.1-i*0.03,0.007,0.003,0x3fff8a3c) end
    end
    for i=0,7 do k:box(-0.3+i*0.085,0.924,0.19,0.06,0.014,0.05,i%2==0 and P.steel or P.brass) end
end

return Tyres
