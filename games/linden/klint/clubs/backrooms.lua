local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Posters = require("games.linden.scenery.traces.models.posters")
local Patina = require("games.linden.scenery.traces.models.patina")
local Backrooms = {}
local steel,zinc,black = M.iron+0x3b3c46,M.iron+0x8a8f96,M.iron+0x191a20
-- Office and WC mirror each other on both sides of the passage. Metres in the frame of the service wing.
local room = {near=1.592,far=5.186,front=-0.102,back=-4.486,top=3.03}
local hall = {x=1.356,front=0.03,back=-4.428}
local door = {from=-1.11,to=-2.57,top=2.34}
local stall = {x=3.97,z=-3.52,w=1.5,d=0.96,h=2.06}
-- Each club chooses its paint, tiles and floor. "course" is the size of a wall tile in metres and "dado" how high the
-- tiles reach. Panels and boards replace the tiles in the office.
local styles = {
    rubyrooms={wall=M.plaster+0x4a1723,tile=M.lacquer+0x35101a,grout=0xa9793f,course=0.3,dado=1.5,floor=M.lacquer+0x1d1216,
        inlay=0x6a2b34,ceiling=0x2a1218,trim=M.lacquer+0xb98a4a,stall=M.lacquer+0x471920,tint=0xffb98c,
        panel=M.planks+0x471920,boards=M.planks+0x4a2c28},
    aftercut={wall=M.plaster+0x383a46,tile=M.lacquer+0xa9b3b4,grout=0x2b2f35,course=0.15,dado=2.1,floor=M.concrete+0x43444d,
        inlay=0x34353d,ceiling=0x15161c,trim=M.iron+0x1f6f6c,stall=M.iron+0x22615f,tint=0xd9f3ee,worn=true,
        panel=M.iron+0x1c3c44,boards=M.wool+0x2b2d36},
    velvetfinch={wall=M.plaster+0x1d4a42,tile=M.lacquer+0x17423b,grout=0xb08d4c,course=0.2,dado=1.32,floor=M.lacquer+0xd6d0bf,
        inlay=0x1c2b29,ceiling=0xcfc6ae,trim=M.lacquer+0xc59b5d,stall=M.planks+0x4a2f22,tint=0xffe3b4,
        panel=M.planks+0x4a2f22,boards=M.planks+0x533627},
}

for _,style in pairs(styles) do
    style.office = setmetatable({tile=style.panel,grout=0x15151a,course=0.44,dado=1.09},{__index=style})
end

function Backrooms.tint(p) return styles[p.id].tint end

function Backrooms.solids(solid,seam)
    solid(stall.x,stall.z-seam-stall.d/2,stall.w,stall.d,stall.h)
end

-- Paint above the dado, tiles below it and a moulding between them. The frame looks into the room along +Z.
local function face(f,from,to,style,low)
    local w,x,high = to-from,(from+to)/2,room.top
    low = low or 0.012
    local split = math.max(low,style.dado)
    Paint.face(f,x,(split+high)/2,0,w,high-split,style.wall)
    if split<=low then return end
    Paint.face(f,x,(low+split)/2,0,w,split-low,style.tile)
    f:box(x,split,0.008,w,0.045,0.05,style.trim)
    if low<0.1 then f:box(x,0.075,0.01,w,0.13,0.06,black) end
    local step = style.course
    for i=1,math.floor((split-low)/step) do Paint.face(f,x,low+i*step,0.0015,w,0.008,style.grout) end
    for i=1,math.floor(w/(2*step)) do Paint.face(f,from+i*2*step,(low+split)/2,0.0015,0.008,split-low,style.grout) end
end

-- One wall with the opening of its sliding door. Distances run along the wall from the front.
local function doorway(f,from,to,style,flip)
    local a,b = flip*door.from,flip*door.to
    if a>b then a,b = b,a end
    face(f,from,a,style)
    face(f,b,to,style)
    face(f,a,b,style,door.top)
end

-- Two triangles facing up or down.
local function level(k,x0,x1,z0,z1,y,color,up)
    if up then
        k:tri(x0,y,z0,x0,y,z1,x1,y,z1,color)
        k:tri(x0,y,z0,x1,y,z1,x1,y,z0,color)
    else
        k:tri(x0,y,z0,x1,y,z1,x0,y,z1,color)
        k:tri(x0,y,z0,x1,y,z0,x1,y,z1,color)
    end
end

-- Large slabs with a darker inlay on every second crossing.
local function floor(k,x0,x1,z0,z1,style)
    level(k,x0,x1,z0,z1,0.0135,style.floor,true)
    for i=0,math.floor((x1-x0)/0.45) do
        for j=0,math.floor((z1-z0)/0.45) do
            local x,z = x0+0.2+i*0.45,z0+0.2+j*0.45
            if (i+j)%2==0 and x<x1-0.1 and z<z1-0.1 then Paint.sheet(k,x,0.0145,z,0.16,0.16,style.inlay,45) end
        end
    end
end

local function lining(k,s,style)
    local near,far = math.min(s*room.near,s*room.far),math.max(s*room.near,s*room.far)
    face(k:at(0,0,room.front,180),-far,-near,style)
    face(k:at(0,0,room.back),near,far,style)
    face(k:at(s*room.far,0,0,-s*90),math.min(s*room.front,s*room.back),math.max(s*room.front,s*room.back),style)
    doorway(k:at(s*room.near,0,0,s*90),math.min(-s*room.front,-s*room.back),math.max(-s*room.front,-s*room.back),style,-s)
    level(k,near,far,room.back,room.front,room.top,style.ceiling)
    k:box(s*3.09,1.86,room.back+0.03,3.1,1.5,0.06,style.trim)
    k:box(s*3.09,1.86,room.back+0.045,2.98,1.38,0.05,black)
    for i=-8,8 do k:box(s*3.09,1.86+i*0.08,room.back+0.072,2.94,0.05,0.016,M.lacquer+style.ceiling) end
end

-- The second cubicle stays locked. Both share one partition on steel feet.
local function cubicles(k,style)
    local c = stall
    local front,left = c.z,c.x-c.w/2
    k:box(left,1.1,c.z-c.d/2,0.035,1.9,c.d,style.stall)
    k:box(c.x,1.1,front,c.w,1.9,0.035,style.stall)
    k:box(c.x+c.w/2,1.1,c.z-c.d/2,0.035,1.9,c.d,style.stall)
    k:box(c.x,2.06,front,c.w+0.06,0.05,0.05,style.trim)
    k:box(left,2.06,c.z-c.d/2,0.05,0.05,c.d,style.trim)
    for s=-1,1,2 do
        k:box(c.x+s*0.36,1.1,front+0.019,0.008,1.84,0.006,black)
        k:post(c.x+s*(c.w/2-0.06),0.012,front,0.018,0.16,zinc,nil,8)
    end
    k:rod(c.x+0.27,1.05,front+0.018,c.x+0.27,1.05,front+0.032,0.034,zinc,14)
    k:rod(c.x+0.27,1.05,front+0.032,c.x+0.27,1.05,front+0.035,0.02,0xa8322a,10)
end

-- Water, waste and electrics stay on the wall, as in any converted building.
local function services(k)
    k:rod(5.12,0.02,-4.35,5.12,3,-4.35,0.055,black,10)
    for i,z in ipairs({-2.58,-2.9}) do
        k:cord(0.012,M.iron+0xa86c43,{5.16,0.62,z, 5.165,0.3,z, 5.165,0.16+i*0.04,z, 5.165,0.16+i*0.04,-4.3})
    end
    k:bevel(5.1,1.32,-1.2,0.17,0.3,0.26,zinc,0.03,0.02)
    k:box(5.1,1.165,-1.2,0.1,0.012,0.16,black)
    k:cord(0.01,zinc,{5.17,1.47,-1.2, 5.17,2.98,-1.2})
end

-- Stickers and marker pens reach every surface beside a queue.
local function tags(k)
    local front = k:at(stall.x,0,stall.z+0.0185)
    local side = k:at(stall.x-stall.w/2-0.0185,0,stall.z-stall.d/2,-90)
    for i,p in ipairs({{-0.55,1.62},{-0.6,1.28},{0.02,1.5},{0.56,1.72},{0.52,1.38},{-0.1,0.86}}) do
        Patina[i%3==0 and "sternaufkleber" or i%3==1 and "wellensticker" or "inventarmarke"](front:at(p[1],p[2]-0.1,0))
    end
    for i,p in ipairs({{-0.25,1.5},{0.2,1.7},{0.12,1.2}}) do
        Patina[i%2==0 and "inventarmarke" or "wellensticker"](side:at(p[1],p[2]-0.1,0))
    end
    local ink = {0x1b1b22,0x8f2f5a,0x1f5d86}
    for i=1,7 do
        local x,y,c = -0.62+i*0.17,0.62+i*41%9*0.14,ink[i%3+1]
        front:cord(0.0035,c,{x,y,0.002, x+0.03,y+0.07,0.002, x+0.045,y-0.01,0.002, x+0.08,y+0.06,0.002, x+0.095,y,0.002, x+0.15,y+0.045,0.002})
    end
    Posters.druckreste(k:at(5.18,1.2,-0.55,-90))
    Posters.schattenspiel(k:at(2.2,1.25,room.front-0.004,180))
    Posters.kinobogen(k:at(3,1.2,room.front-0.004,180))
end

-- A fire door with a push bar closes the passage. Hands and hips keep the bar bright.
local function exit(k,style)
    local f = k:at(0,0,hall.back+0.015)
    f:box(0,1.19,0,1.84,2.36,0.06,style.trim)
    for s=-1,1,2 do
        f:box(s*0.445,1.18,0.03,0.87,2.28,0.03,M.iron+0x4a4f55)
        f:box(s*0.445,0.2,0.048,0.8,0.3,0.006,zinc)
        f:rod(s*0.82,1.02,0.11,s*0.08,1.02,0.11,0.017,zinc,8)
        for _,x in ipairs({0.8,0.1}) do f:box(s*x,1.02,0.075,0.05,0.09,0.07,black) end
    end
    f:box(0,2.56,0.03,0.42,0.16,0.05,black)
    f:box(0,2.56,0.057,0.38,0.12,0.006,0x012f9a5a)
end

local function safe(k)
    local f = k:at(-2.05,0.012,-4.14)
    f:bevel(0,0.36,0,0.56,0.7,0.5,M.iron+0x39424a,0.02,0.012)
    f:box(0,0.36,0.253,0.47,0.6,0.012,M.iron+0x4b555d)
    f:rod(0.08,0.42,0.258,0.08,0.42,0.285,0.05,zinc,16)
    f:box(-0.13,0.4,0.28,0.03,0.17,0.03,zinc)
end

-- Cover the walls of the shared service wing. Nobody sees them from the street, so only the close view has them.
function Backrooms.draw(k,p,seam)
    if k.detail>0 then return end
    local style = styles[p.id]
    local f = k:at(0,0,-seam)
    lining(f,-1,style.office)
    lining(f,1,style)
    for s=-1,1,2 do
        doorway(f:at(s*hall.x,0,0,-s*90),math.min(s*hall.front,s*hall.back),math.max(s*hall.front,s*hall.back),style.office,s)
    end
    face(f:at(0,0,hall.back),-hall.x,hall.x,style.office)
    level(f,-hall.x,hall.x,hall.back,hall.front,room.top,style.ceiling)
    level(f,-room.far,-room.near,room.back,room.front,0.0135,style.boards,true)
    floor(f,-hall.x,hall.x,hall.back,hall.front,style)
    floor(f,room.near,room.far,room.back,room.front,style)
    cubicles(f,style)
    services(f)
    exit(f,style)
    safe(f)
    if style.worn then tags(f) end
end

return Backrooms
