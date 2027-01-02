local M = require("games.linden.scenery.materials")
local P = require("games.linden.scenery.traces.paint")
-- Things that lie flat on the floor or stand close to a wall. Nobody stumbles over them, so they have no colliders.
local Floor = {}
local dyes = {M.wool+0x7f3f34,M.wool+0x3f5a5f,M.wool+0xb58f4e,M.wool+0xcdbf9f,M.wool+0x55604a,M.wool+0x5f4a5e}
local cream,coal = M.wool+0xd9cdb0,M.wool+0x2f3234
local rugs = {}

local function field(k,w,d,y,color) P.sheet(k,0,y,0,w,d,color) end

local function fringe(k,w,d)
    for s=-1,1,2 do for i=1,math.floor(d/0.07) do k:box(s*(w/2+0.03),0.004,-d/2+(i-0.5)*0.07,0.06,0.004,0.02,cream) end end
end

-- Bands across the rug with a wider one in the middle.
function rugs.bands(k,w,d,dice)
    local one,two = dice:pick(dyes),dice:pick(dyes)
    for i,x in ipairs({-0.42,-0.33,-0.2,0.2,0.33,0.42}) do
        P.sheet(k,x*w,0.011,0,i%3==0 and 0.03 or w*0.05,d,i%2==0 and one or cream)
    end
    P.sheet(k,0,0.011,0,w*0.2,d,two)
    for i=1,math.floor(d/0.2) do P.sheet(k,0,0.013,-d/2+(i-0.5)*0.2,0.1,0.1,cream,45) end
end

-- A border and a row of diamonds.
function rugs.diamonds(k,w,d,dice)
    local one,two = dice:pick(dyes),dice:pick(dyes)
    for s=-1,1,2 do
        P.sheet(k,0,0.011,s*(d/2-0.1),w-0.14,0.035,cream)
        P.sheet(k,s*(w/2-0.1),0.011,0,0.035,d-0.14,cream)
    end
    local count = math.max(2,math.floor(w/d+0.5)+1)
    local size = math.min((w-0.4)/count,d-0.4)*0.7
    for i=1,count do
        local x = (i-(count+1)/2)*(w-0.4)/count
        P.sheet(k,x,0.011,0,size,size,one,45)
        P.sheet(k,x,0.012,0,size*0.62,size*0.62,cream,45)
        P.sheet(k,x,0.013,0,size*0.36,size*0.36,two,45)
    end
end

-- Plain wool with a darker edge.
function rugs.plain(k,w,d,dice)
    local color = dice:pick(dyes)
    for s=-1,1,2 do
        P.sheet(k,0,0.011,s*(d/2-0.05),w,0.1,color)
        P.sheet(k,s*(w/2-0.05),0.011,0,0.1,d,color)
    end
end

function Floor.rug(k,w,d,dice)
    k:box(0,0.005,0,w,0.01,d,dice:pick(dyes))
    rugs[dice:pick({"bands","diamonds","plain"})](k,w,d,dice)
    if dice:chance(60) then fringe(k,w,d) end
end

-- A long carpet between two lines, for halls and corridors.
function Floor.runner(k,w,d,color)
    k:box(0,0.004,0,w,0.008,d,color)
    for s=-1,1,2 do
        P.sheet(k,0,0.009,s*(d/2-0.07),w,0.025,M.wool+0xc9ab6a)
        P.sheet(k,0,0.009,s*(d/2-0.11),w,0.01,M.wool+0xc9ab6a)
    end
end

function Floor.mat(k,dice)
    local color = dice:pick({M.soil+0x7a5f3f,M.wool+0x4b5350,M.soil+0x8d6b45,M.wool+0x6b4038})
    k:box(0,0.008,0,0.62,0.016,0.38,color)
    local line = dice:pick({0x2f2a24,0xc9b98f})
    for s=-1,1,2 do P.sheet(k,0,0.017,s*0.15,0.54,0.02,line) end
    if dice:chance(50) then P.sheet(k,0,0.017,0,0.15,0.15,line,45) else for i=-1,1 do P.sheet(k,i*0.15,0.017,0,0.07,0.07,line,45) end end
end

-- A coir mat in a metal frame behind the door of a house. Where nobody cares it is worn through in the middle.
function Floor.scraper(k,w,worn)
    k:box(0,0.004,0,w+0.05,0.008,0.77,M.iron+0x6a6d68)
    k:box(0,0.008,0,w,0.014,0.72,M.soil+0x5f4a33)
    for i=-3,3 do P.sheet(k,0,0.0155,i*0.1,w-0.06,0.02,M.soil+0x49371f) end
    if worn then P.spot(k,0,0.0165,0,0.34,0.24,0x8a7a60,{1,0.8,1.1,0.85,1.15,0.75,1,0.9}) end
end

local function shoe(k,color,boot)
    k:box(0,0.012,0.02,0.09,0.024,0.27,0x2b2725)
    k:oval(0,0.05,0.09,0.043,0.035,0.07,8,color)
    k:box(0,0.06,-0.04,0.08,0.08,0.13,color)
    if boot then k:post(0,0.08,-0.05,0.045,0.18,color,0.05,8) end
end

-- Pairs side by side, toes to the room.
function Floor.shoes(k,dice)
    for i=1,1+dice:roll(2) do
        local color,boot = dice:pick({0x3a2c24,0x7a4a2c,0x25282b,0xc9bfae,0x4f5d66}),dice:chance(30)
        for s=-1,1,2 do shoe(k:at((i-2)*0.27+s*0.055,0,0.17+dice:between(-0.02,0.02),dice:between(-9,9)),color,boot) end
    end
end

-- Clothes that did not make it into the basket.
function Floor.basket(k,dice)
    k:post(0,0,0.24,0.17,0.46,M.wool+0xa98556,0.21,12)
    k:post(0,0.455,0.24,0.217,0.03,M.wool+0x86643d,0.217,12)
    for i=1,5 do k:oval(0.09*math.cos(i*1.3),0.49,0.24+0.09*math.sin(i*1.3),0.1,0.05,0.085,7,dice:pick(dyes)) end
end

function Floor.papers(k,dice)
    for i=1,6 do
        local x,z,turn = dice:between(-0.5,0.5),dice:between(0.1,0.6),dice:between(0,180)
        P.sheet(k,x,0.003+i*0.001,z,0.29,0.21,i%2==0 and 0xcfc8b4 or 0xb9b09a,turn)
        P.sheet(k,x,0.0036+i*0.001,z,0.2,0.05,0x77726a,turn)
    end
end

function Floor.empties(k,dice)
    for i=1,4 do
        local x,z = (i-2.5)*0.13,0.1+i%2*0.07
        if i==3 then k:rod(x-0.1,0.036,z+0.2,x+0.12,0.036,z+0.26,0.036,M.lacquer+0x4f7048,8)
        else
            k:post(x,0,z,0.036,0.18,dice:pick({M.lacquer+0x4f7048,M.lacquer+0x7a4f2c}),0.036,8)
            k:post(x,0.18,z,0.036,0.09,M.lacquer+0x5f6b3e,0.012,8)
        end
    end
end

function Floor.bucket(k)
    k:post(0,0,0.25,0.12,0.25,M.lacquer+0x54707a,0.15,12)
    k:post(0,0.2,0.25,0.138,0.004,M.pane+0x7f9296,0.138,12)
    k:loop(0,0.25,0.25,0.15,0.13,0.005,coal,true,10)
end

function Floor.umbrellas(k,dice)
    k:post(0,0,0.14,0.09,0.42,M.iron+0x3b4243,0.1,10)
    for i=1,2 do
        local s = i*2-3
        k:tube(s*0.02,0.12,0.14,s*0.06,0.66,0.14,0.012,0.035,7,dice:pick(dyes))
        k:cord(0.009,M.planks+0x5b3a24,{s*0.06,0.66,0.14,s*0.07,0.8,0.14,s*0.1,0.83,0.14,s*0.12,0.79,0.14})
    end
end

return Floor
