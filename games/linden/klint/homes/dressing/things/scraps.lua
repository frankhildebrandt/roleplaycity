local Cloth = require("games.linden.klint.homes.dressing.things.cloth")
local M = require("games.linden.scenery.materials")
local P = require("games.linden.scenery.traces.paint")
local shade = require("games.linden.klint.homes.dressing.shade")
-- What people with little money put on their walls, and what shows through them. The origin lies on the wall at floor
-- height, +Z points into the room. Half width, lower and upper edge and depth of every piece.
local Scraps = {sizes={
    line={0.82,1.24,2.06,0.12},cards={0.42,1.25,1.9,0.02},drawings={0.46,0.95,1.62,0.02},shard={0.17,1.36,1.78,0.04},
    hooks={0.4,0.76,1.72,0.2},bare={0.42,0.5,1.35,0.02},crack={0.3,1.3,2.35,0.02},damp={0.5,0.1,0.95,0.01},notice={0.15,1.34,1.76,0.03},
}}
local dark,steel,paper = 0x3a3d3c,M.lacquer+0xa9afae,0xe6dfce
local dyes = {M.wool+0x7f3f34,M.wool+0x3f5a5f,M.wool+0xa9884d,M.wool+0xc9bfa9,M.wool+0x55604a,M.wool+0x8d9aa0}
local crayons = {0xc9543f,0x3f7f95,0xd99a35,0x5d8a55,0x7a5a8a}

-- An uneven patch on the wall around its middle. With an edge it fades into that colour.
local function blot(k,y,z,w,h,color,dice,edge)
    local rim = {}
    if edge then color = k.g:vertexColors(color,edge,edge) end
    for i=1,15 do
        local a,r = i*2*math.pi/15,dice:between(0.74,1)
        rim[i] = {w*r*math.cos(a),y+h*r*math.sin(a)}
    end
    for i,p in ipairs(rim) do
        local q = rim[i%#rim+1]
        k:tri(0,y,z,p[1],p[2],z,q[1],q[2],z,color)
    end
end

-- Socks and shirts on a cord between two nails.
function Scraps.line(k,dice)
    for s=-1,1,2 do k:rod(s*0.78,2,0,s*0.78,2.01,0.07,0.006,steel,5) end
    k:cord(0.004,0xcfc8b4,{-0.78,2,0.065,-0.3,1.955,0.065,0.3,1.955,0.065,0.78,2,0.065})
    local x = -0.6
    while x<0.66 do
        local kind = dice:pick({"shirt","sock","sock","trousers","sheet"})
        local half = kind=="sock" and 0.07 or 0.23
        if x+half>0.72 then break end
        Cloth[kind](k:at(x+half-0.07,1.955,0.065),dice:pick(dyes))
        k:box(x+half-0.07,1.965,0.065,0.014,0.055,0.022,0xb58a55)
        x = x+2*half+0.05
    end
end

-- Postcards and snapshots from people who are far away.
function Scraps.cards(k,dice)
    for i=1,7 do
        local x,y,turn = -0.3+(i-1)%4*0.2+dice:between(-0.03,0.03),i<5 and 1.72 or 1.47,dice:between(-9,9)
        local w,h = 0.15,0.105
        if i>4 then x,w,h = x+0.1,0.1,0.14 end
        P.face(k,x,y,0.003+i%2*0.002,w,h,paper,turn)
        P.face(k,x,y,0.006+i%2*0.001,w-0.018,h-0.018,dice:pick({0x6f93a8,0xc09a6b,0x7d8f6d,0x9a6a5c,0x46586a}),turn)
        P.face(k,x+0.01,y-h*0.2,0.008,w*0.6,h*0.28,dice:pick({0x40584a,0x8a5a3c,0xd9c9a0,0x2f3f4f}),turn)
    end
end

-- A house, a sun and somebody waving, signed by nobody older than six.
function Scraps.drawings(k,dice)
    for i=0,1 do
        local x,y,turn = i*0.44-0.22,1.3+dice:between(-0.08,0.08),dice:between(-5,5)
        local function face(u,v,z,w,h,color,angle) P.face(k,x+u,y+v,z,w,h,color,turn+(angle or 0)) end
        face(0,0,0.003,0.34,0.25,0xf0ebdd)
        face(0,-0.095,0.005,0.3,0.03,crayons[4])
        face(-0.05,-0.035,0.006,0.1,0.09,dice:pick(crayons))
        k:tri(x-0.115,y+0.01,0.007,x+0.015,y+0.01,0.007,x-0.05,y+0.07,0.007,crayons[1])
        face(0.11,0.07,0.006,0.05,0.05,crayons[3],20)
        face(0.11,0.07,0.007,0.05,0.05,crayons[3],65)
        face(0.08,-0.045,0.006,0.014,0.07,dice:pick(crayons))
        face(0.08,0.002,0.007,0.032,0.032,0xd9a882,45)
        for s=-1,1,2 do face(s*0.15,0.11,0.008,0.05,0.02,0xd5c89f,s*40) end
    end
end

-- A piece of mirror on two bent nails.
function Scraps.shard(k)
    local glass = M.lacquer+0x9fb3b6
    k:tri(-0.13,1.44,0.008,0.07,1.38,0.008,0.14,1.62,0.008,glass)
    k:tri(-0.13,1.44,0.008,0.14,1.62,0.008,0.02,1.76,0.008,glass)
    k:tri(-0.13,1.44,0.008,0.02,1.76,0.008,-0.11,1.68,0.008,glass)
    P.face(k,-0.02,1.58,0.0095,0.018,0.22,0xd9e4e4,-28)
    for _,p in ipairs({{-0.05,1.42},{0.03,1.755}}) do k:rod(p[1],p[2],0,p[1],p[2],0.02,0.006,steel,5) end
end

-- Work clothes and a bag on a board with nails.
function Scraps.hooks(k,dice)
    k:box(0,1.66,0.011,0.76,0.07,0.022,0x7d5f42)
    for i=-1,1 do
        k:rod(i*0.25,1.66,0.02,i*0.25,1.7,0.08,0.007,steel,5)
        local color = dice:pick(dyes)
        if i<1 then Cloth.coat(k,i*0.25,dice:between(0.55,0.85),color,shade(color,-0.1)) end
    end
    k:box(0.25,1.27,0.065,0.24,0.28,0.07,M.soil+0x6f6046)
    for s=-1,1,2 do k:rod(0.25+s*0.08,1.41,0.065,0.25,1.655,0.06,0.006,M.soil+0x5b4e38,4) end
end

-- Plaster that came down and left the laths bare.
function Scraps.bare(k,dice)
    local y = 0.94
    blot(k,y,0.0135,0.4,0.36,0xb9b09a,dice)
    blot(k,y,0.0145,0.33,0.29,0x4d4031,dice)
    for i=-2,2 do P.face(k,dice:between(-0.01,0.01),y+i*0.085,0.0155,0.56-math.abs(i)*0.13,0.06,M.planks+0x8d6f4d,dice:between(-1.5,1.5)) end
end

-- A settlement crack that runs up the wall in short turns.
function Scraps.crack(k,dice)
    local x,y = dice:between(-0.12,0.12),1.36
    for i=1,7 do
        local u,v = x+dice:between(-0.11,0.11),y+dice:between(0.09,0.15)
        local long,turn = math.sqrt((u-x)^2+(v-y)^2),math.deg(math.atan2(v-y,u-x))
        P.face(k,(x+u)/2,(y+v)/2,0.0135,long+0.006,0.014-i*0.0012,0x5b5344,turn)
        if i%3==0 then P.face(k,u+0.04,v+0.01,0.0135,0.1,0.005,0x5b5344,dice:between(-50,50)) end
        x,y = u,v
    end
end

-- Moisture climbs up behind the paint.
function Scraps.damp(k,dice,wall)
    local edge = shade(wall,-0.1)
    blot(k,0.5,0.0135,0.49,0.4,shade(wall,-0.42),dice,edge)
    for _=1,16 do
        local a,r = dice:between(0,6.28),dice:between(0.03,0.27)
        local size = 0.05-r*0.12
        P.face(k,r*1.2*math.cos(a),0.46+r*math.sin(a),0.0148,size,size*0.8,shade(wall,-0.62),dice:between(0,90))
    end
end

-- Somebody has a room, a cot or a bicycle to offer. Half of the slips are gone.
function Scraps.notice(k,dice)
    local turn = dice:between(-4,4)
    P.face(k,0,1.58,0.003,0.21,0.24,dice:pick({0xefe8d8,0xe6d9a5,0xcfdcd8}),turn)
    P.face(k,0,1.66,0.0045,0.15,0.028,0x3f4650,turn)
    for i=1,4 do P.face(k,0,1.63-i*0.026,0.0045,0.16,0.008,0x77726a,turn) end
    for i=-3,3 do if dice:chance(55) then P.face(k,i*0.029,1.43,0.003,0.025,0.07,0xefe8d8,turn+dice:between(-8,8)) end end
    for s=-1,1,2 do P.face(k,s*0.1,1.695,0.005,0.06,0.022,0xd5c89f,s*-40) end
end

return Scraps
