local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Patina = require("games.linden.scenery.traces.models.patina")
local coat = require("games.linden.klint.furniture.coat")
local Backstage = {}
local steel,zinc,black = M.iron+0x6b6a70,M.iron+0x8d9299,M.iron+0x241f26
local board,rope = M.planks+0x6d5138,M.wear+0xa08a66
local trunk = {x=0.3,z=-19.2,w=0.56,d=0.5,h=0.62}
local hooks = {y=1.76,radius=0.018}
local robes = {0x35506b,0x7a5a3a,0x2f3a36}

function Backstage.solids(solid) solid(trunk.x,trunk.z,trunk.w,trunk.d,trunk.h) end

-- Lines for the curtains end at a pin rail. Spare rope hangs in coils below.
local function fly(k)
    k:bevel(0,1.18,0.05,1.5,0.1,0.1,board,0.012)
    k:bevel(0,3.55,0.05,1.5,0.12,0.1,steel,0.012)
    for i=-3,3 do
        local x = i*0.21
        k:rod(x,1.02,0.08,x,1.36,0.08,0.014,board,8)
        k:rod(x,1.2,0.1,x+0.01,3.52,0.07,0.009,rope,5)
        if i%2==0 then
            for t=0,2 do k:loop(x,0.86-t*0.02,0.1+t*0.014,0.07,0.17,0.009,rope,true,12) end
        end
        k:box(x,1.245,0.103,0.05,0.022,0.004,i%3==0 and 0xc9b98e or 0xa9413a)
    end
end

-- The case for the costumes carries tape, scuffs and a strap.
local function case(k)
    k:bevel(0,0.31,0,trunk.w-0.03,0.6,trunk.d-0.03,M.wear+0x2b2d35,0.02,0.014)
    for s=-1,1,2 do
        k:box(s*(trunk.w/2-0.03),0.31,0,0.04,0.61,trunk.d-0.01,zinc)
        k:box(0,0.31+s*0.29,0,trunk.w-0.01,0.03,trunk.d-0.01,zinc)
    end
    k:bevel(0.05,0.36,-trunk.d/2,0.15,0.1,0.02,steel,0.012)
    k:box(-0.06,0.628,0.02,0.05,0.004,trunk.d-0.06,0xd6c9a4)
    Paint.sheet(k,0.1,0.63,0,0.2,0.13,0xe3dcc8,12)
end

-- Running orders and a few loose notes share one cork board.
local function notes(k)
    k:bevel(0,1.62,0.016,1.1,0.76,0.03,board,0.02)
    k:box(0,1.62,0.032,1.02,0.68,0.004,M.wool+0x9a7046)
    for i,p in ipairs({{-0.36,1.68,0.21,0.3,-2},{-0.1,1.72,0.21,0.3,1},{0.18,1.66,0.16,0.22,4},{0.39,1.77,0.13,0.13,-6},{0.37,1.53,0.15,0.1,3}}) do
        Paint.face(k,p[1],p[2],0.0365+i*0.0004,p[3],p[4],i==4 and 0xe7ca6a or 0xe9e2d2,p[5])
        k:ball(p[1],p[2]+p[4]/2-0.015,0.042,0.009,i%2==0 and 0xb8433a or 0x3f6d8c)
        if i<3 then
            for j=0,6 do Paint.face(k,p[1]-0.01,p[2]+0.1-j*0.033,0.0385,0.15-j%3*0.02,0.005,0x4b4a4a,p[5]) end
        end
    end
end

-- Dressing gowns hang over the bench between two numbers. Shoes wait below.
local function pegs(k)
    k:rod(-0.75,hooks.y,0.24,0.75,hooks.y,0.24,hooks.radius,zinc,8)
    for s=-1,1,2 do
        k:rod(s*0.7,hooks.y,0,s*0.7,hooks.y,0.24,0.014,zinc,8)
        k:post(s*0.7,hooks.y-0.05,0,0.03,0.1,zinc,nil,8)
    end
    for i,x in ipairs({-0.46,-0.2,0.34}) do coat(k:at(x,0,0.24,84+i*5),robes[i],8+i%2*6,hooks) end
end

-- Exposed services run over the mirrors: the supply duct, its outlets and a tray for the stage cables.
local function services(k)
    k:rod(-6.95,3.38,-20.5,2.8,3.38,-20.5,0.19,zinc,16)
    for i=0,10 do k:rod(-6.5+i*0.9,3.38,-20.5,-6.475+i*0.9,3.38,-20.5,0.2,steel,16) end
    for i=0,3 do
        local x = -5.3+i*2.3
        k:box(x,3.2,-20.5,0.5,0.06,0.2,black)
        for j=-3,3 do k:box(x+j*0.065,3.168,-20.5,0.02,0.008,0.17,zinc) end
        for s=-1,1,2 do k:post(x+0.5,3.38,-20.5+s*0.2,0.006,0.37,black) end
    end
    for s=-1,1,2 do k:box(-2,3.34,-19.5+s*0.12,9.6,0.06,0.014,steel) end
    for i=0,23 do k:box(-6.7+i*0.41,3.32,-19.5,0.025,0.014,0.24,steel) end
    for i,r in ipairs({0.018,0.013,0.022}) do k:rod(-6.75,3.33+r,-19.6+i*0.055,2.75,3.33+r,-19.58+i*0.045,r,0x18181e,6) end
end

-- Cue lights and a headset hang where the performers wait. Tape on the boards marks the way to the steps.
local function cues(k)
    k:bevel(0,1.5,0.04,0.2,0.3,0.08,black,0.014)
    for i,c in ipairs({0x01d84a38,0x01e0a040,0x0146b478}) do
        k:rod(0,1.6-i*0.05,0.08,0,1.6-i*0.05,0.088,0.013,c,8)
    end
    k:loop(0.24,1.42,0.05,0.075,0.085,0.008,black,true,14)
    for s=-1,1,2 do k:oval(0.24+s*0.075,1.36,0.05,0.022,0.036,0.03,8,black) end
    k:cord(0.005,0x15151c,{0.2,1.34,0.05, 0.12,1.2,0.05, 0.04,1.26,0.06, 0,1.35,0.06})
    Patina.sternaufkleber(k:at(-0.3,1.62,0.002))
end

function Backstage.draw(k)
    if k.detail>0 then return end
    fly(k:at(-5.4,0,-14.12,180))
    case(k:at(trunk.x,0.01,trunk.z,180))
    notes(k:at(0.35,0,-18.92,180))
    pegs(k:at(1.9,0,-18.92,180))
    services(k)
    cues(k:at(-5.71,0,-16.4,-90))
    for i,p in ipairs({{-4.95,-16.2,0},{-4.95,-16.75,0},{-4.75,-17.3,28}}) do Paint.sheet(k,p[1],0.0135+i*0.0001,p[2],0.05,0.3,0x01506a52,p[3]) end
end

return Backstage
