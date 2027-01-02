local Cloth = require("games.linden.klint.homes.dressing.things.cloth")
local Floor = require("games.linden.klint.homes.dressing.things.floor")
local M = require("games.linden.scenery.materials")
local Table = require("games.linden.klint.homes.dressing.things.table")
local sack = require("games.linden.klint.furniture.sack")
-- What stands along the walls where money is short. The origin lies on the wall at floor height, +Z points into the room.
-- Half width, lower and upper edge and depth of every piece.
local Digs = {sizes={
    crates={0.44,0,0.86,0.36},rack={0.56,0,1.64,0.44},mattress={0.52,0,1.72,0.3},bags={0.5,0,0.62,0.46},cases={0.36,0,0.74,0.42},
    heater={0.36,0,0.66,0.26},airer={0.5,0,1.02,0.48},toys={0.42,0,0.46,0.5},reading={0.3,0,0.62,0.34},heap={0.42,0,0.3,0.5},
    cartons={0.42,0,0.78,0.42},boots={0.3,0,0.34,0.36},
}}
local slat,dark,steel,brass = M.planks+0x9a7448,0x24292b,M.lacquer+0xa9afae,M.lacquer+0xb8965c
local dyes = {M.wool+0x7f3f34,M.wool+0x3f5a5f,M.wool+0xa9884d,M.wool+0xc9bfa9,M.wool+0x55604a,M.wool+0x5f4a5e}

-- A fruit crate on its side, open to the room.
local function crate(k,w,h,d)
    for s=-1,1,2 do
        k:box(s*(w/2-0.01),h/2,d/2,0.02,h,d,slat)
        k:box(0,h/2+s*(h/2-0.008),d/2,w-0.04,0.016,d,slat)
    end
    for i=0,2 do k:box(0,h*(0.2+i*0.3),0.008,w-0.04,h*0.22,0.014,slat-0x14100c) end
end

-- Crates from the market instead of a chest of drawers.
function Digs.crates(k,dice)
    for i=0,1 do
        local box = k:at(0.04*(i*2-1),i*0.37,0.02,dice:between(-3,3))
        crate(box,0.66,0.36,0.3)
        for s=-1,1,2 do
            if dice:chance(60) then Table.towels(box:at(s*0.155,0.02,0.15),dice)
            else Table.books(box:at(s*0.155,0.02,0.15),dice) end
        end
    end
    Table[dice:pick({"radio","candle","clock","medicine","glass"})](k:at(dice:between(-0.15,0.15),0.735,0.17),dice)
end

-- Everything from one wardrobe on a tube with castors.
function Digs.rack(k,dice)
    for s=-1,1,2 do
        k:rod(s*0.48,0.07,0.22,s*0.48,1.56,0.22,0.013,steel,6)
        k:rod(s*0.48,0.07,0.06,s*0.48,0.07,0.38,0.013,steel,6)
        for t=-1,1,2 do k:ball(s*0.48,0.035,0.22+t*0.15,0.034,dark) end
    end
    k:rod(-0.48,1.56,0.22,0.48,1.56,0.22,0.013,steel,6)
    k:rod(-0.48,0.1,0.22,0.48,0.1,0.22,0.01,steel,6)
    for i=1,6 do
        if dice:chance(85) then
            local hanger = k:at((i-3.5)*0.135,1.5,0.22,75+dice:between(-12,12))
            hanger:rod(0,0.06,0,0,-0.01,0,0.004,steel,3)
            Cloth[dice:pick({"shirt","shirt","trousers"})](hanger,dice:pick(dyes))
        end
    end
    Floor.shoes(k:at(0,0.1,0.02),dice)
end

-- The second mattress leans here until somebody stays the night. Its back is against the wall and has no face.
function Digs.mattress(k,dice)
    local ticking,stripe,half = M.wool+0xc6bea8,dice:pick({0x7d5a50,0x5f7484,0x6d7558}),0.47
    local function edge(up,out) return {0.02+up*1.63,0.14-up*0.12+out} end
    local function strip(from,to,low,high,color)
        k:tri(from,low[1],low[2],to,low[1],low[2],to,high[1],high[2],color)
        k:tri(from,low[1],low[2],to,high[1],high[2],from,high[1],high[2],color)
    end
    local foot,top,rear,crest = edge(0,0.14),edge(1,0.14),edge(0,0),edge(1,0)
    strip(-half,half,foot,top,ticking)
    strip(-half,half,top,crest,ticking)
    for i=-3,3 do strip(i*0.13-0.012,i*0.13+0.012,edge(0,0.1415),edge(1,0.1415),stripe) end
    for s=-1,1,2 do
        local b,d = s>0 and rear or top,s>0 and top or rear
        k:tri(s*half,foot[1],foot[2],s*half,b[1],b[2],s*half,crest[1],crest[2],ticking)
        k:tri(s*half,foot[1],foot[2],s*half,crest[1],crest[2],s*half,d[1],d[2],ticking)
    end
end

-- Chequered bags from the last move and a sack of clothes beside them.
function Digs.bags(k,dice)
    local ink = dice:pick({0x3f5f8a,0xa34a42})
    k:box(-0.2,0.2,0.2,0.5,0.4,0.28,0xd9d5c8)
    for i=-2,2 do
        k:box(-0.2+i*0.1,0.2,0.2,0.022,0.402,0.282,ink)
        k:box(-0.2,0.2+i*0.08,0.2,0.502,0.018,0.283,ink)
    end
    for s=-1,1,2 do k:loop(-0.2,0.4,0.2+s*0.07,0.11,0.08,0.008,ink,true,8) end
    sack(k,0.27,0,0.2,0.16,0.46,dice:pick({0x33383a,0x4d5a52}),dice:roll(7))
end

-- Suitcases on top of each other, the upper one still half packed.
function Digs.cases(k,dice)
    local colors = {M.soil+0x7a4f33,M.lacquer+0x40585c,M.soil+0x6b3b2f,M.soil+0x94795a}
    for i=0,1 do
        local case,color = k:at(0,i*0.22,0.21,dice:between(-5,5)),dice:pick(colors)
        case:box(0,0.105,0,0.62-i*0.06,0.2,0.36,color)
        for s=-1,1,2 do case:box(s*0.19,0.105,0,0.032,0.206,0.366,0x3a2c20) end
        case:box(0,0.12,0.186,0.13,0.022,0.018,brass)
    end
    Cloth.rumple(k:at(0,0.426,0.21),0.48,0.3,0.12,dice:pick(dyes),dice)
end

-- An oil heater on wheels, its cable runs to the nearest socket along the skirting.
function Digs.heater(k,dice)
    local paint = dice:pick({0xd6d0bf,0xc9c3ae})
    for i=-3,3 do k:box(i*0.065,0.34,0.14,0.046,0.46,0.13,paint) end
    k:box(0.25,0.36,0.14,0.07,0.4,0.13,0x3a3f40)
    k:rod(0.286,0.44,0.14,0.3,0.44,0.14,0.026,paint,8)
    for s=-1,1,2 do k:rod(s*0.17,0.05,0.04,s*0.17,0.05,0.24,0.03,dark,8) end
    k:cord(0.006,dark,{0.27,0.2,0.1,0.31,0.02,0.06,0.02,0.012,0.03,-0.33,0.012,0.02})
end

-- Washing on a folding frame.
function Digs.airer(k,dice)
    for s=-1,1,2 do
        k:rod(s*0.44,0.01,0.06,s*0.44,0.94,0.4,0.009,steel,5)
        k:rod(s*0.44,0.01,0.4,s*0.44,0.94,0.06,0.009,steel,5)
    end
    for i=0,3 do
        local z = 0.06+i*0.113
        k:rod(-0.44,0.94,z,0.44,0.94,z,0.005,steel,4)
        for side=-1,1,2 do
            if dice:chance(62) then
                Cloth[dice:pick({"shirt","sheet","trousers","sock","sock"})](k:at(side*dice:between(0.17,0.24),0.945,z),dice:pick(dyes))
            end
        end
    end
end

-- A box with building blocks, a ball and a bear that has seen better days.
function Digs.toys(k,dice)
    local paints = {0xb5513c,0x3f7f95,0xd9a441,0x5d8a55}
    crate(k:at(-0.14,0,0.02),0.44,0.24,0.28)
    for i=1,7 do
        local x,z = dice:between(-0.34,0.36),dice:between(0.34,0.46)
        k:box(x,0.027,z,0.054,0.054,0.054,dice:pick(paints),dice:between(0,90))
    end
    k:ball(0.27,0.09,0.13,0.09,dice:pick(paints))
    local fur = M.wool+0x94693f
    k:oval(-0.14,0.34,0.16,0.07,0.095,0.06,8,fur)
    k:ball(-0.14,0.47,0.165,0.06,fur)
    for s=-1,1,2 do
        k:ball(-0.14+s*0.045,0.525,0.16,0.022,fur)
        k:ball(-0.14+s*0.075,0.35,0.195,0.03,fur)
        k:ball(-0.14+s*0.045,0.265,0.225,0.034,fur)
        k:ball(-0.14+s*0.022,0.48,0.222,0.008,dark)
    end
end

-- Books that never got a shelf, with a mug on the lower pile.
function Digs.reading(k,dice)
    for i=0,3 do Table.books(k:at(-0.13,i*0.085,0.16,dice:between(-8,8)),dice) end
    for i=0,1 do Table.books(k:at(0.14,i*0.085,0.17,dice:between(-8,8)),dice) end
    Table.magazines(k:at(0.02,0,0.25,dice:between(-20,20)),dice)
end

-- Yesterday's clothes.
function Digs.heap(k,dice)
    Cloth.rumple(k:at(-0.08,0,0.25,dice:between(-30,30)),0.56,0.36,0.2,dice:pick(dyes),dice)
    Cloth.rumple(k:at(0.14,0.05,0.24,dice:between(-30,30)),0.42,0.32,0.2,dice:pick(dyes),dice)
end

function Digs.cartons(k,dice)
    local board = {0xb08d5c,0xa37f50,0xbd9a68}
    for i,p in ipairs({{-0.19,0,0.4,0.34},{0.2,0,0.36,0.26},{-0.14,0.34,0.34,0.28}}) do
        local x,y,w,h = unpack(p)
        local box = k:at(x,y,0.2,dice:between(-5,5))
        box:box(0,h/2,0,w,h,0.32,dice:pick(board))
        box:box(0,h+0.001,0,0.05,0.003,0.322,0xd0bb8b)
        if i==2 then for s=-1,1,2 do box:box(s*w*0.5,h+0.05,0,0.012,0.12,0.3,board[1],0) end end
    end
end

function Digs.boots(k,dice) Floor.shoes(k,dice) end

return Digs
