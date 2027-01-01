local P = require("games.linden.klint.motors.highside.palette")
local M = require("games.linden.scenery.materials")
local Mount = require("games.linden.klint.motors.highside.mount")
local Forms = require("games.linden.vehicles.cycles.forms")
local Gear = require("games.linden.klint.motors.highside.gear")
local Parts = require("games.linden.klint.motors.highside.parts")
local Tyres = require("games.linden.klint.motors.highside.tyres")
local Paint = require("games.linden.scenery.traces.paint")
local Lounge = {counter=0.92}

-- Two worn tyres carry a round glass top.
function Lounge.table(k)
    Tyres.pile(k,2)
    k:post(0,0.345,0,0.05,0.03,P.chrome,0.05,12)
    k:tube(0,0.375,0,0,0.387,0,0.43,0.43,28,0x5f7377)
    k:loop(0,0.381,0,0.43,0.43,0.007,P.chrome,false,28)
    if k.detail>0 then return end
    for i,color in ipairs({0xd9561f,0x2f5d73,0xe9e0cc}) do
        k:box(-0.14+i*0.02,0.385+i*0.005,0.06,0.21,0.005,0.28,color,i*17-20)
    end
    k:box(-0.08,0.4025,0.09,0.15,0.001,0.05,P.black,31)
    for s=-1,1,2 do
        k:post(0.2,0.387,s*0.14,0.037,0.085,s<0 and P.ink or P.cream,0.041,12)
        k:post(0.2,0.468,s*0.14,0.035,0.001,0x2a1a12,0.035,12)
    end
end

-- A narrow sideboard for coffee. Machine and refrigerator are props.
function Lounge.bar(k,w)
    k:box(0,0.05,0.28,w-0.06,0.1,0.46,P.black)
    k:box(0,0.48,0.3,w,0.78,0.58,P.slate)
    k:bevel(0,0.895,0.31,w+0.04,0.05,0.66,P.oak,0.01)
    local n = math.floor(w/0.55)
    for i=1,n do
        local x = (i-(n+1)/2)*w/n
        k:bevel(x,0.48,0.594,w/n-0.03,0.74,0.02,i%2==0 and P.orange or P.slate,0.006)
        k:rod(x-0.1,0.79,0.625,x+0.1,0.79,0.625,0.008,P.chrome,8)
    end
    k:bevel(0,1.62,0.14,w,0.04,0.26,P.oak,0.006)
    for s=-1,1,2 do k:box(s*(w/2-0.15),1.55,0.12,0.02,0.1,0.22,P.iron) end
    if k.detail>0 then return end
    for i=0,7 do
        local x = -w/2+0.16+i*0.12
        k:post(x,1.64,0.14,0.034,0.09,i%3==0 and P.ink or P.cream,0.04,12)
        k:loop(x+0.045,1.685,0.14,0.022,0.027,0.006,i%3==0 and P.ink or P.cream,true,8)
    end
    for i=0,2 do
        k:post(w/2-0.5+i*0.13,1.64,0.14,0.05,0.15,M.pane+0xe4ecea,0.05,12)
        k:post(w/2-0.5+i*0.13,1.64,0.14,0.046,0.05+i*0.03,i==1 and 0xe9ddc4 or 0x4a2c1b,0.046,12)
        k:post(w/2-0.5+i*0.13,1.79,0.14,0.052,0.02,P.oak,0.052,12)
    end
end

local function plate(k,x,y)
    k:box(x,y,0.056,0.13,0.035,0.006,P.brass)
    for i=0,1 do k:box(x,y+0.007-i*0.013,0.0595,0.09-i*0.03,0.004,0.001,P.black) end
end

-- Long scratches run the way the part slid.
local function scars(k,x,y,z,w,h)
    for i=0,6 do Paint.face(k,x+((i*5)%7-3)*w/16,y+(i/6-0.5)*h,z,w*(0.4+(i*3%5)*0.1),0.004,0xcfd2cf,-12+i%3*3) end
end

-- What comes home after a highside: fairing, levers, sliders and the helmet that did its job.
function Lounge.relics(k,w)
    k:box(0,0,0.02,w,1.04,0.04,P.boards)
    for s=-1,1,2 do
        k:box(s*w/2,0,0.03,0.04,1.08,0.06,P.iron)
        k:box(0,s*0.53,0.03,w,0.04,0.06,P.iron)
    end
    if k.detail>0 then return end
    local flank = Mount.new(k,-w/2+0.58,0.02,0.1,90)
    Forms.hull(flank,{{-0.4,0.008,-0.05,0.1},{-0.15,0.035,-0.2,0.2},{0.15,0.04,-0.24,0.24},{0.38,0.012,-0.05,0.2}},M.wear+0xb33e29,P.black)
    for i=0,1 do Paint.face(k,-w/2+0.6,0.14-i*0.26,0.1405,0.34-i*0.06,i==0 and 0.05 or 0.02,P.cream,-4) end
    for i=0,3 do Paint.face(k,-w/2+0.46+i*0.05,0.01,0.141,0.018,0.11,P.black,-24) end
    scars(k,-w/2+0.58,0.02,0.143,0.5,0.26)
    plate(k,-w/2+0.58,-0.42)
    for i=0,2 do
        local y = 0.3-i*0.24
        k:cord(0.011,P.steel,{-0.38,y,0.06,-0.24,y-0.02,0.08,-0.12,y-0.05-i*0.03,0.1,-0.07+i*0.01,y+0.03-i*0.05,0.14})
        k:rod(-0.4,y,0.045,-0.4,y,0.085,0.022,P.iron,10)
    end
    plate(k,-0.24,-0.42)
    for s=-1,1,2 do
        for i=0,2 do
            k:bevel(0.2+s*0.085,0.3-i*0.22,0.062,0.11,0.16,0.045-i*0.01,i%2==0 and P.ink or 0x2f5d73,0.012)
            Paint.face(k,0.2+s*0.085,0.3-i*0.22,0.086-i*0.005,0.08,0.1,0x24282b,s*14)
        end
    end
    plate(k,0.2,-0.42)
    k:box(0.62,-0.17,0.14,0.34,0.03,0.24,P.iron)
    Gear.helmet(k:at(0.62,-0.155,0.15,-28),0xe9e3d2,0x2f5d73)
    for i=0,5 do k:rod(0.54+i*0.02,0.03+i*0.012,0.302-i*0.004,0.57+i*0.025,0.06+i*0.01,0.3-i*0.005,0.0025,P.black,4) end
    plate(k,0.62,-0.42)
    Parts.disc(k,w/2-0.3,0.02,0.06,0.19,false)
    plate(k,w/2-0.3,-0.42)
end

-- Heavy shelving for spares that wait for their machine.
function Lounge.stores(k,w)
    for i=0,2 do
        for t=0,1 do k:box((i/2-0.5)*w,1.2,0.05+t*0.58,0.06,2.4,0.06,P.orange) end
    end
    for row=0,3 do k:box(0,0.2+row*0.68,0.34,w,0.05,0.66,P.iron) end
    if k.detail>1 then return end
    local cartons = {0x9a7650,0xa98459,0x8a6a48,0xc9b394}
    for row=0,3 do
        local n = math.floor(w/0.52)
        for i=1,n do
            local pick = (i*7+row*3)%9
            local x,y = (i-(n+1)/2)*0.52,0.225+row*0.68
            local a,h,d = 0.38+pick%3*0.04,0.22+pick%4*0.075,0.44+pick%2*0.06
            if pick<7 then
                k:box(x,y+h/2,0.35,a,h,d,M.wear+cartons[pick%4+1],pick-3)
                if k.detail==0 then
                    k:box(x,y+h/2,0.35,0.05,h+0.003,d+0.003,0xc8a877,pick-3)
                    k:box(x+0.1,y+h*0.4,0.353+d/2,0.11,0.07,0.003,P.cream,pick-3)
                end
            elseif row<3 and k.detail==0 then
                Parts.barrel(k,x-0.1,y,0.4)
                Parts.carburettor(k,x+0.1,y,0.4)
            end
        end
    end
end

return Lounge
