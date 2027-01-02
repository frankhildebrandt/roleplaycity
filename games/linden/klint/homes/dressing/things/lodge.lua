local Cloth = require("games.linden.klint.homes.dressing.things.cloth")
local disc = require("games.linden.klint.homes.dressing.things.disc")
local M = require("games.linden.scenery.materials")
local P = require("games.linden.scenery.traces.paint")
local Signet = require("games.linden.klint.homes.hotel.signet")
local Table = require("games.linden.klint.homes.dressing.things.table")
local Wall = require("games.linden.klint.homes.dressing.things.wall")
-- The house style of The Layover: petrol, bronze and coral, and everywhere a hint of flying. The origin lies on the wall at
-- floor height, +Z points into the room. Half width, lower and upper edge and depth of every piece.
local Lodge = {sizes={
    porthole={0.34,1.2,1.94,0.06},robe={0.2,0.55,1.85,0.2},stand={0.4,0,0.82,0.46},trolley={0.6,0,1.75,0.5},newsstand={0.34,0,1.15,0.28},
    clocks={0.62,1.75,2.15,0.05},routes={1.25,1.1,2.3,0.05},propeller={0.66,0.92,2.24,0.14},tray={0.24,0,0.2,0.34},gazette={0.2,0,0.03,0.34},
}}
local petrol,bronze,coral,cream = 0x17474e,M.lacquer+0x8c6a48,0xea7a5c,0xe8dfcf
local dark,wood,leather = 0x24292b,0x6b4a34,M.soil+0x7a4a2e
-- Sky, sun and the bands of cloud or sea below it, from far to near with their height across the window.
local views = {
    {0x35566b,0xf0b07a,{{0.06,0x6d6f86},{-0.05,0xb98079},{-0.13,0x4a4f66}}},
    {0x7fb0c4,0xf6ead0,{{-0.02,0xe9eef0},{-0.1,0xd3dee3}}},
    {0x16222f,0xe9e2cc,{{-0.06,0x223646},{-0.15,0x0f1a24}}},
    {0xe2a07c,0xf7dfb4,{{0.02,0xa9655c},{-0.09,0x2f5560}}},
}

-- The part of a round window below a level.
local function below(k,cy,r,level,z,color)
    local from = math.asin(level/r)
    local span = math.pi+2*from
    local x,y
    for i=0,12 do
        local a = math.pi-from+span*i/12
        local u,v = r*math.cos(a),cy+r*math.sin(a)
        if x then k:tri(0,cy+level,z,x,y,z,u,v,z,color) end
        x,y = u,v
    end
end

-- A cabin window with a view from above the clouds.
function Lodge.porthole(k,dice)
    local sky,sun,bands = unpack(dice:pick(views))
    local y = 1.57
    k:rod(0,y,0,0,y,0.045,0.31,bronze,20)
    disc(k,0,y,0.048,0.265,20,cream)
    disc(k,0,y,0.0505,0.24,20,sky)
    local x = dice:between(-0.11,0.11)
    disc(k,x,y+0.09,0.0515,0.045,10,sun)
    for i,band in ipairs(bands) do below(k,y,0.24,band[1],0.051+i*0.0012,band[2]) end
end

-- A bathrobe on a hook.
function Lodge.robe(k)
    k:box(0,1.76,0.01,0.09,0.09,0.02,bronze)
    k:rod(0,1.74,0.02,0,1.77,0.08,0.009,bronze,5)
    Cloth.coat(k,0,1.08,M.wool+0xe6dfd0,M.wool+petrol)
    k:box(0,1.17,0.158,0.13,0.05,0.014,M.wool+petrol)
end

-- A folding stand with the case of a guest.
function Lodge.stand(k,dice)
    for s=-1,1,2 do
        k:rod(s*0.3,0,0.08,s*0.3,0.44,0.4,0.014,wood,5)
        k:rod(s*0.3,0,0.4,s*0.3,0.44,0.08,0.014,wood,5)
        k:box(s*0.14,0.445,0.24,0.05,0.008,0.34,leather)
    end
    for _,z in ipairs({0.08,0.4}) do k:rod(-0.3,0.44,z,0.3,0.44,z,0.014,wood,5) end
    Table.luggage(k:at(0,0.452,0.24),dice)
end

-- A luggage cart below two arches of bronze.
function Lodge.trolley(k,dice)
    k:box(0,0.19,0.26,1.06,0.05,0.44,bronze)
    k:box(0,0.218,0.26,1.02,0.008,0.4,M.wool+petrol)
    for s=-1,1,2 do
        for _,z in ipairs({0.1,0.42}) do
            k:rod(s*0.44-0.015,0.07,z,s*0.44+0.015,0.07,z,0.07,dark,12)
            k:rod(s*0.44,0.1,z,s*0.44,0.17,z,0.016,bronze,6)
        end
        k:cord(0.016,bronze,{s*0.5,0.21,0.07,s*0.5,1.4,0.07,s*0.44,1.6,0.12,s*0.3,1.7,0.26,s*0.44,1.6,0.4,s*0.5,1.4,0.45,s*0.5,0.21,0.45})
    end
    k:rod(-0.3,1.7,0.26,0.3,1.7,0.26,0.016,bronze,6)
    Table.luggage(k:at(-0.12,0.222,0.26,dice:between(-5,5)),dice)
    k:box(0.33,0.36,0.26,0.16,0.27,0.34,M.lacquer+coral)
    k:box(0.33,0.51,0.26,0.03,0.03,0.14,dark)
end

local function paper(k,x,y,z,turn)
    P.sheet(k,x,y,z,0.24,0.31,cream,turn)
    P.sheet(k,x,y+0.001,z,0.19,0.03,0x4a4b4a,turn)
    P.sheet(k,x+0.03,y+0.001,z+0.07,0.1,0.09,0x9a988f,turn)
end

-- Newspapers over the rungs of a stand.
function Lodge.newsstand(k,dice)
    for s=-1,1,2 do
        k:box(s*0.3,0.56,0.13,0.03,1.12,0.03,wood)
        k:box(s*0.3,0.015,0.13,0.04,0.03,0.24,wood)
    end
    for i=1,3 do
        local y,x = 0.1+i*0.32,dice:between(-0.03,0.03)
        k:rod(-0.3,y,0.13,0.3,y,0.13,0.01,bronze,5)
        for s=-1,1,2 do k:box(x,y-0.12,0.13+s*0.014,0.44,0.25,0.006,cream) end
        k:box(x,y+0.008,0.13,0.44,0.006,0.034,cream)
        P.face(k,x,y-0.04,0.1485,0.34,0.035,0x3f4140)
        P.face(k,x-0.09,y-0.15,0.1485,0.17,0.12,0x8d8c84)
        for line=1,4 do P.face(k,x+0.1,y-0.08-line*0.026,0.1485,0.15,0.008,0x7c7b74) end
    end
end

-- The same minute in three parts of the world.
function Lodge.clocks(k)
    for i,hour in ipairs({10,3,7}) do Wall.dial(k:at((i-2)*0.42,0,0),bronze,hour+1/6) end
end

-- Lines in bronze lead from the island to airfields far away.
function Lodge.routes(k)
    k:box(0,1.7,0.012,2.4,1.1,0.024,bronze)
    k:box(0,1.7,0.026,2.34,1.04,0.006,petrol)
    for i=-5,5 do k:box(i*0.2,1.7,0.0295,0.004,1.04,0.001,0x2b5d64) end
    for i=-2,2 do k:box(0,1.7+i*0.2,0.0295,2.34,0.004,0.001,0x2b5d64) end
    for _,p in ipairs({{-1,2.02},{-0.72,1.36},{0.28,2.08},{0.95,1.88},{1.02,1.4},{0.5,1.3}}) do
        local points = {}
        for i=0,8 do
            local t = i/8
            points[#points+1] = -0.25+(p[1]+0.25)*t
            points[#points+1] = 1.62+(p[2]-1.62)*t+0.2*math.sin(math.pi*t)*math.abs(p[1]+0.25)
            points[#points+1] = 0.034
        end
        k:cord(0.006,bronze,points)
        disc(k,p[1],p[2],0.041,0.024,8,cream)
    end
    disc(k,-0.25,1.62,0.043,0.045,12,coral)
end

-- A retired propeller as the only ornament of a wall.
function Lodge.propeller(k)
    local y = 1.58
    k:rod(0,y,0,0,y,0.1,0.075,bronze,14)
    k:tube(0,y,0.1,0,y,0.14,0.075,0.02,14,bronze)
    for blade=0,2 do
        local a = math.pi/2+blade*2*math.pi/3
        local c,s = math.cos(a),math.sin(a)
        local function at(out,across) return out*c-across*s,y+out*s+across*c end
        local rim = {{0.06,0.03},{0.25,0.065},{0.48,0.06},{0.62,0.03}}
        for i=1,#rim-1 do
            local p,q = rim[i],rim[i+1]
            local x1,y1 = at(p[1],p[2])
            local x2,y2 = at(p[1],-p[2])
            local x3,y3 = at(q[1],-q[2])
            local x4,y4 = at(q[1],q[2])
            local color = i==3 and coral or M.lacquer+0xa9a294
            k:tri(x1,y1,0.045,x2,y2,0.08,x3,y3,0.07,color)
            k:tri(x1,y1,0.045,x3,y3,0.07,x4,y4,0.05,color)
        end
    end
end

-- What is left of a late supper.
function Lodge.tray(k,dice)
    k:box(0,0.012,0.18,0.44,0.014,0.3,wood)
    for s=-1,1,2 do k:box(s*0.215,0.026,0.18,0.012,0.022,0.3,bronze) end
    Table.meal(k:at(-0.07,0.02,0.18,dice:between(-20,20)),dice)
end

function Lodge.gazette(k,dice) paper(k,dice:between(-0.03,0.03),0.012,0.17,dice:between(-16,16)) end

-- The signet of the house in the floor. Guests read it as they come in.
function Lodge.inlay(k)
    k:post(0,0,0,0.86,0.004,bronze,nil,40)
    k:post(0,0.003,0,0.82,0.004,petrol,nil,40)
    Signet({detail=0,tri=function(_,x,y,z,u,v,w,a,b,c,color) k:tri(x,z,-y,u,w,-v,a,c,-b,color) end},0,0,0.009,1.15,coral)
end

-- Towels and a throw in the colours of the house lie across the foot of every bed.
function Lodge.throw(k,half,dice)
    k:box(0,0.46,0.655,2*half+0.02,0.24,0.54,M.wool+petrol)
    for s=-1,1,2 do k:box(0,0.461,0.655+s*0.2,2*half+0.024,0.242,0.03,M.wool+coral) end
    Table.towels(k:at(half*dice:between(-0.35,0.35),0.582,0.655,dice:between(-10,10)),dice)
end

return Lodge
