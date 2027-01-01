-- What guests leave lying about for an afternoon at the beach.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local C = require("games.linden.scenery.traces.palette")
local terrain = require("games.linden.klint.grounds")
local Leisure = {}
local pole, rope, linen = M.planks+0x80674a, C.rope, 0xece5d4
local cloths = {{0xc9523f,linen},{0x2f7f86,linen},{0xe0a93c,0x3f5c74},{0x7c5673,linen}}
local sand = M.sand+0xc4a872

Leisure.net = {parts={{-4.5,0,0.16,0.16,2.7,-0.3},{4.5,0,0.16,0.16,2.7,-0.3}}}

-- A volleyball net sags a little between its two posts.
function Leisure.net.draw(k)
    for s = -1,1,2 do
        k:rod(s*4.5,-0.3,0,s*4.5,2.45,0,0.07,pole,6)
        if k.detail < 2 then k:rod(s*4.5,2.35,0,s*6,0,0,0.012,rope,3) end
    end
    k:box(0,2.36,0,8.9,0.07,0.02,linen)
    if k.detail > 1 then return end
    k:box(0,1.44,0,8.9,0.04,0.02,linen)
    local gap = k.detail == 0 and 0.3 or 0.9
    for x = -4.4,4.4,gap do k:rod(x,1.44,0,x,2.36,0,0.006,rope,3) end
    if k.detail > 0 then return end
    for y = 1.67,2.2,0.23 do k:rod(-4.45,y,0,4.45,y,0,0.006,rope,3) end
    k:ball(2.1,0.11,1.7,0.11,C.yellow)
end

Leisure.bin = {parts={{0,0,0.6,0.6,0.92,0}}}

-- Wire baskets on short legs hold a liner that flaps over the rim.
function Leisure.bin.draw(k)
    local sides = k.detail == 0 and 12 or 7
    k:post(0,0.04,0,0.25,0.8,M.iron+0x3e5f58,0.3,sides)
    k:post(0,0.82,0,0.315,0.07,0x2c3133,0.315,sides)
    if k.detail > 0 then return end
    for y = 0.2,0.7,0.24 do k:post(0,y,0,0.285+y*0.04,0.03,M.iron+0x6a7471,0.285+y*0.04,sides) end
    k:post(0.08,0.86,0.04,0.05,0.14,C.red,0.04,7)
    k:box(-0.09,0.9,-0.05,0.2,0.06,0.16,C.paper,24)
end

Leisure.camp = {parts={{-1.05,-0.55,0.1,0.1,2,-0.2}}}

-- Cloth follows the slope of the sand under each of its corners.
local function lay(k,site,x,z,turn,w,d,lift,color)
    local c,s = math.cos(math.rad(turn)),math.sin(math.rad(turn))
    local cos,sin = math.cos(site.yaw),math.sin(site.yaw)
    local function corner(a,b)
        local u,v = x+a*w/2*c+b*d/2*s,z+b*d/2*c-a*w/2*s
        return u,terrain.height(site.x+u*cos+v*sin,site.z+v*cos-u*sin)-site.y+lift,v
    end
    local ax,ay,az = corner(-1,-1)
    local bx,by,bz = corner(-1,1)
    local cx,cy,cz = corner(1,1)
    local dx,dy,dz = corner(1,-1)
    k:tri(ax,ay,az,bx,by,bz,cx,cy,cz,color)
    k:tri(ax,ay,az,cx,cy,cz,dx,dy,dz,color)
end

local function towel(k,site,x,z,turn,colors)
    lay(k,site,x,z,turn,0.8,1.75,0.03,colors[1])
    if k.detail > 0 then return end
    local c,s = math.cos(math.rad(turn)),math.sin(math.rad(turn))
    for i = -2,2 do lay(k,site,x+i*0.33*s,z+i*0.33*c,turn,0.8,0.09,0.036,colors[2]) end
    lay(k,site,x-0.7*s,z-0.7*c,turn,0.42,0.26,0.09,colors[2])
end

-- The small umbrella leans against the sun over two towels and a cool box.
function Leisure.camp.draw(k,site)
    local colors = cloths[site.seed%#cloths+1]
    towel(k,site,-0.35,0.1,5,colors)
    towel(k,site,0.72,0.18,-7,cloths[(site.seed+1)%#cloths+1])
    k:rod(-1.05,-0.2,-0.55,-0.85,2.02,-0.42,0.025,linen,5)
    local sides = 8
    local x,z = -0.85+1.05,-0.42
    for i = 1,sides do
        local a = i*2*math.pi/sides
        local u,v = -0.85+1.05*math.cos(a),-0.42+1.05*math.sin(a)
        local color = colors[i%2+1]
        k:tri(-0.85,2.05,-0.42,u,1.68,v,x,1.68,z,color)
        k:tri(-0.85,2.05,-0.42,x,1.68,z,u,1.68,v,color)
        x,z = u,v
    end
    if k.detail > 1 then return end
    k:box(1.45,0.17,-0.4,0.52,0.34,0.34,cloths[(site.seed+2)%#cloths+1][1],14)
    k:box(1.45,0.37,-0.4,0.54,0.07,0.36,linen,14)
    if k.detail > 0 then return end
    for s = -1,1,2 do k:box(-0.3+s*0.09,0.03,1.25+s*0.04,0.1,0.04,0.26,C.navy,s*9) end
    k:box(0.72,0.075,0.5,0.15,0.03,0.21,C.teal,-20)
end

Leisure.castle = {parts={}}

-- Four bucket towers inside a wall that the next tide will take.
function Leisure.castle.draw(k)
    if k.detail > 1 then return end
    for i = 0,3 do
        local a = i*math.pi/2+0.5
        local x,z = 0.42*math.cos(a),0.42*math.sin(a)
        local b = a+math.pi/2
        k:post(x,-0.04,z,0.15,0.3,sand,0.1,9)
        k:rod(x,0.03,z,0.42*math.cos(b),0.03,0.42*math.sin(b),0.07,sand,5)
    end
    k:post(0,-0.04,0,0.2,0.46,sand,0.12,9)
    if k.detail > 0 then return end
    k:tri(0,0.58,0,0,0.49,0,0.13,0.53,0.02,C.red)
    k:tri(0,0.58,0,0.13,0.53,0.02,0,0.49,0,C.red)
    k:rod(0,0.4,0,0,0.58,0,0.006,C.oak,3)
    k:post(0.85,0,0.3,0.08,0.17,C.red,0.11,9)
    k:rod(0.7,0.02,-0.2,1,0.05,-0.34,0.014,C.blue,4)
    k:box(1.06,0.05,-0.37,0.1,0.02,0.13,C.blue,24)
    Paint.spot(k,0,0.012,0,0.85,0.85,M.soil+0x8d744a,{1,0.9,1.05,0.95,1.02,0.9,1,0.94})
end

return Leisure
