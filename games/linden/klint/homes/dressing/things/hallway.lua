local Floor = require("games.linden.klint.homes.dressing.things.floor")
local Heater = require("games.linden.klint.homes.dressing.things.heater")
local M = require("games.linden.scenery.materials")
local P = require("games.linden.scenery.traces.paint")
local plant = require("games.linden.klint.homes.dressing.things.plant")
local Table = require("games.linden.klint.homes.dressing.things.table")
local sack = require("games.linden.klint.furniture.sack")
local shade = require("games.linden.klint.homes.dressing.shade")
-- What gathers in entrances, on stairs and in front of doors. The origin lies on the wall at floor height, +Z points into
-- the room. Half width, lower and upper edge and depth of every piece.
local Hallway = {sizes={
    bank={0.66,0.78,1.72,0.5},fuses={0.26,1.1,1.86,0.34},radiator={0.48,0.05,0.8,0.16},pram={0.54,0,1.1,0.5},scooter={0.36,0,0.86,0.3},
    parcels={0.3,0,0.52,0.34},rubbish={0.42,0,0.6,0.42},broom={0.3,0,1.45,0.34},wreck={0.72,0,1.02,0.36},console={0.52,0,1.2,0.32},
    planter={0.24,0,1.1,0.4},flyers={0.4,0,0.05,0.5},
}}
local dark,steel,brass,wood = 0x24292b,M.lacquer+0xa9afae,M.lacquer+0xb8965c,0x8a6242
local paper = {0xefe8d8,0xe6d9a5,0xcfdcd8,0xeac9b5}
-- Doors of the letter boxes, their frame and how many percent of them are bent open.
local banks = {
    reich={M.lacquer+0x9a7a48,M.planks+0x4b3529,0},gehoben={M.lacquer+0x9a7a48,M.planks+0x6b4a34,0},
    mittel={M.iron+0x8b9492,M.iron+0x59615f,3},arm={M.iron+0x77786a,M.iron+0x4d5048,10},slum={M.iron+0x6d6a5a,M.iron+0x46463c,26},
}

-- One letter box: a door with slot, name and lock. A broken one shows its dark inside behind a bent door.
local function box(k,x,y,color,open,dice)
    local w,h = 0.225,0.155
    if open then
        k:box(x,y,0.153,w,h,0.004,0x1d1f1e)
        k:box(x-w/2+0.012,y-0.006,0.153+w*0.32,0.007,h,w*0.62,shade(color,-0.15),-dice:between(8,26))
        return
    end
    k:box(x,y,0.157,w,h,0.012,color)
    k:box(x,y+0.046,0.1635,w*0.66,0.016,0.003,dark)
    P.face(k,x-0.03,y-0.012,0.164,0.1,0.026,0xe6dfce)
    k:box(x+0.075,y-0.03,0.165,0.018,0.018,0.006,brass)
    if dice:chance(22) then k:box(x+dice:between(-0.02,0.02),y+0.05,0.18,0.12,0.005,0.07,dice:pick(paper)) end
end

-- A letter box for every flat in the house, in rows of five.
function Hallway.bank(k,dice,_,class,count)
    local color,frame,broken = unpack(banks[class])
    local rows = math.max(2,math.min(5,math.ceil((count or 20)/5)))
    local high = rows*0.17+0.05
    k:box(0,1.7-high/2,0.075,1.24,high,0.15,frame)
    for row=1,rows do for col=1,5 do
        box(k,(col-3)*0.238,1.7-0.025-(row-0.5)*0.17,color,dice:chance(broken),dice)
    end end
end

-- Porcelain fuses in an iron cabinet. Its door stands open where nobody looks after it.
function Hallway.fuses(k,dice,_,class)
    local iron,open = M.iron+0x6f7467,class=="arm" or class=="slum"
    k:box(0,1.48,0.045,0.46,0.7,0.09,iron)
    k:rod(-0.15,1.83,0.045,-0.15,2.5,0.045,0.018,iron,6)
    if not open then
        k:box(0,1.48,0.094,0.43,0.67,0.008,shade(iron,0.08))
        k:tri(-0.05,1.55,0.0985,0.05,1.55,0.0985,0,1.64,0.0985,0xd9a441)
        k:box(0.19,1.48,0.104,0.02,0.07,0.014,dark)
        return
    end
    k:box(0,1.48,0.092,0.4,0.64,0.005,0x2b2f2c)
    for row=0,2 do for col=-1,1 do
        k:rod(col*0.11,1.68-row*0.15,0.09,col*0.11,1.68-row*0.15,0.13,0.034,0xe0dccd,10)
    end end
    k:box(0.236,1.48,0.2,0.008,0.67,0.22,shade(iron,0.08),8)
    if class=="slum" then
        for i=1,3 do
            local x = -0.14+i*0.07
            k:cord(0.006,({0x8c3a30,0x2c3133,0x3f5a78})[i],{x,1.24,0.1,x+0.03,1.16-i*0.02,0.14,x+dice:between(-0.05,0.05),1.12+i*0.02,0.17})
        end
    end
end

-- Heating without a window above it. Old paint comes off around the valve.
function Hallway.radiator(k,dice,_,class)
    local poor = class=="arm" or class=="slum"
    Heater(k,0.8,0.56,poor and M.iron+0xbfb79f or nil)
    if not poor then return end
    for i=1,5 do P.face(k,(dice:roll(9)-5)*0.075,dice:between(0.16,0.58),0.0965,0.03,dice:between(0.04,0.1),0x8a5a3a,dice:between(-10,10)) end
end

-- A pram with its hood up, parked along the wall.
function Hallway.pram(k,dice)
    local cloth = dice:pick({M.wool+0x33505f,M.wool+0x5e3f4a,M.wool+0x4c5a45})
    for _,x in ipairs({-0.3,0.3}) do
        for s=-1,1,2 do
            k:loop(x,0.14,0.25+s*0.17,0.13,0.13,0.011,dark,true,12)
            k:rod(x,0.14,0.25+s*0.17-0.012,x,0.14,0.25+s*0.17+0.012,0.03,steel,8)
        end
        k:rod(x,0.14,0.08,x,0.14,0.42,0.008,steel,5)
        for s=-1,1,2 do k:rod(x,0.14,0.25+s*0.13,-x*0.6,0.47,0.25+s*0.13,0.01,steel,5) end
    end
    k:bevel(0,0.58,0.25,0.72,0.24,0.34,cloth,0.06)
    k:box(0.08,0.705,0.25,0.5,0.03,0.3,M.wool+0xd9d1bd)
    local last
    for i=0,5 do
        local a = math.rad(-12+i*24)
        local at = {-0.1-0.27*math.cos(a),0.7+0.29*math.sin(a)}
        if last then
            local x,y,u,v = last[1],last[2],at[1],at[2]
            k:tri(x,y,0.09,u,v,0.41,u,v,0.09,cloth) k:tri(x,y,0.09,x,y,0.41,u,v,0.41,cloth)
            k:tri(x,y,0.09,u,v,0.09,u,v,0.41,shade(cloth,-0.3)) k:tri(x,y,0.09,u,v,0.41,x,y,0.41,shade(cloth,-0.3))
            for s=0,1 do
                local z = 0.09+s*0.32
                k:tri(-0.1,0.7,z,x,y,z,u,v,z,cloth)
                k:tri(-0.1,0.7,z,u,v,z,x,y,z,cloth)
            end
        end
        last = at
    end
    for s=-1,1,2 do k:rod(0.3,0.62,0.25+s*0.14,0.5,1,0.25+s*0.14,0.01,steel,5) end
    k:rod(0.5,1,0.11,0.5,1,0.39,0.016,dark,6)
end

-- A child's scooter leans where it was dropped.
function Hallway.scooter(k,dice)
    local paint = M.lacquer+dice:pick({0xb5513c,0x3f7f95,0xd99a35})
    for s=-1,1,2 do k:rod(s*0.27,0.06,0.15,s*0.27,0.06,0.18,0.06,dark,10) end
    k:box(-0.03,0.085,0.165,0.44,0.02,0.1,paint)
    k:rod(0.27,0.07,0.165,0.2,0.8,0.05,0.014,paint,6)
    k:rod(0.2,0.8,-0.04+0.05,0.2,0.8,0.2,0.014,dark,6)
end

function Hallway.parcels(k,dice)
    local board = {0xb08d5c,0xa37f50,0xbd9a68}
    local y = 0
    for i=1,1+dice:roll(2) do
        local w,h = 0.44-i*0.07,dice:between(0.12,0.17)
        local one = k:at(dice:between(-0.03,0.03),y,0.17,dice:between(-9,9))
        one:box(0,h/2,0,w,h,0.24,dice:pick(board))
        one:box(0,h+0.001,0,0.045,0.003,0.242,0xd9c9a0)
        P.sheet(one,w*0.27,h+0.003,0.04,0.1,0.07,0xefe8d8)
        y = y+h
    end
end

-- Two bags that should have gone down yesterday.
function Hallway.rubbish(k,dice)
    sack(k,-0.18,0,0.21,0.17,0.48,0x2f3436,dice:roll(7))
    sack(k,0.19,0,0.19,0.15,0.38,dice:pick({0x3b4a55,0x3a3f3a}),dice:roll(7)+2)
    k:post(0.02,0,0.37,0.033,0.1,M.lacquer+0xb5573f,0.033,8)
end

-- Somebody sweeps here every Saturday.
function Hallway.broom(k)
    k:rod(-0.16,0.06,0.15,-0.2,1.42,0.03,0.012,wood,6)
    k:box(-0.16,0.06,0.15,0.3,0.045,0.06,wood)
    k:box(-0.16,0.022,0.15,0.28,0.044,0.05,0x4a3b2b)
    Floor.bucket(k:at(0.14,0,-0.08))
end

-- The rest of a bicycle, still locked to the pipe behind it.
function Hallway.wreck(k)
    local frame,rust = M.iron+0x6a4638,M.iron+0x8a5a3a
    k:loop(-0.38,0.33,0.16,0.31,0.31,0.014,dark,true,18)
    for i=0,7 do
        local a = i*math.pi/4
        k:rod(-0.38,0.33,0.16,-0.38+0.3*math.cos(a),0.33+0.3*math.sin(a),0.16,0.003,steel,3)
    end
    k:rod(-0.38,0.33,0.14,-0.38,0.33,0.18,0.025,rust,8)
    for _,p in ipairs({{-0.38,0.33,0.02,0.3},{0.02,0.3,0.36,0.78},{0.02,0.3,-0.1,0.84},{-0.1,0.72,0.38,0.74},{-0.38,0.33,-0.09,0.68},{0.38,0.84,0.52,0.3}}) do
        k:rod(p[1],p[2],0.16,p[3],p[4],0.16,0.016,frame,7)
    end
    k:box(-0.11,0.87,0.16,0.22,0.05,0.12,dark)
    k:rod(0.37,0.9,0.05,0.37,0.9,0.3,0.012,steel,6)
    k:loop(-0.12,0.52,0.12,0.13,0.13,0.01,0x3f5a78,true,10)
    k:box(-0.24,0.5,0.1,0.05,0.07,0.035,steel)
end

-- A narrow table with flowers for everybody who comes home.
function Hallway.console(k,dice)
    k:box(0,0.79,0.15,0.96,0.035,0.28,M.planks+0x5b3a26)
    for s=-1,1,2 do for t=0,1 do k:rod(s*0.43,0,0.05+t*0.2,s*0.43,0.78,0.05+t*0.2,0.014,brass,6) end end
    k:box(0,0.2,0.15,0.86,0.018,0.22,M.planks+0x5b3a26)
    Table.flowers(k:at(-0.27,0.8075,0.15),dice)
    Table.magazines(k:at(0.12,0.8075,0.15,8),dice)
    Table.letters(k:at(0.36,0.8075,0.15),dice)
    for s=-1,1,2 do Table.towels(k:at(s*0.2,0.209,0.15),dice) end
end

-- A rubber plant that somebody waters.
function Hallway.planter(k,dice)
    k:post(0,0,0.2,0.1,0.26,dice:pick({M.soil+0xa9613f,M.lacquer+0xd9d3c4,M.lacquer+0x3f5870}),0.13,12)
    k:post(0,0.25,0.2,0.12,0.006,M.soil+0x3b2a1d,0.12,10)
    plant(k:at(0,0.25,0.2),1)
end

-- Advertising that nobody wanted to carry upstairs.
function Hallway.flyers(k,dice)
    for i=1,9 do
        P.sheet(k,dice:between(-0.34,0.34),0.003+i*0.0012,dice:between(0.1,0.44),0.15,0.21,dice:pick({0xe6d9a5,0xcfdcd8,0xc9735c,0x7fa0ad,0xefe8d8}),dice:between(0,180))
    end
end

return Hallway
