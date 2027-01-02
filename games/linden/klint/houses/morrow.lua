local Washrooms = require("games.linden.klint.houses.washrooms")
local report = require("games.linden.klint.lamp")
local M = require("games.linden.scenery.materials")
local brick,oak = M.brick+0x895244,M.planks+0x704734
local ivory,steel,teal = M.plaster+0xd6cbb7,M.iron+0x313a39,M.plaster+0x265050
local brass = M.iron+0xbe9250
local Morrow = {front=10.6,back=22.9,doors=-16.7}
local walls,lights = {},{}

-- The guest washrooms have their own route around the left end of the service counter.
local rooms = {
    {-9,-5.7,"WC",ivory,0xffe6c6}, {-5.7,-2.4,"WC",ivory,0xffe6c6},
    {-2.4,1.4,"Cold Room",0xabb9b8,0xc0eaff},
    {1.4,5.2,"Changing Room",ivory,0xffe5c4}, {5.2,9,"Office",oak,0xffcf95},
}
rooms[1].sign,rooms[2].sign = "Men","Women"
Morrow.rooms = rooms

local function wall(x,z,w,d,color,y)
    walls[#walls+1] = {x=x,z=z,w=w,d=d,h=3.75-(y or 0),y=y or 0,color=color}
end

local function lamp(x,z,tint)
    lights[#lights+1] = {x=x,z=z,color=tint}
end

wall(-4.94,-11.93,0.16,4.58,brick)
wall(0,-14.3,10.04,0.16,brick)
wall(7.99,-14.3,2.02,0.16,brick)
wall(-2.4,-15.5,0.16,2.24,teal)
for i,r in ipairs(rooms) do
    local x = (r[1]+r[2])/2
    local wing = (r[2]-r[1])/2-0.61
    r.entry = x + (r[3]=="WC" and 0.32 or 0)
    -- Abut the front partition and line only the inside of the outer brick wall.
    wall(r[1]+(i==1 and 0.04 or 0),-19.84,i==1 and 0.08 or 0.16,6.12,r[4])
    wall(r.entry,Morrow.doors,1.22,0.16,teal,2.43)
    for s=-1,1,2 do
        local span = wing-s*(r.entry-x)
        wall(r.entry+s*(0.61+span/2),Morrow.doors,span,0.16,teal)
    end
    lamp(x,-19.94,r[5])
end
for _,x in ipairs({-6.57,-1.61,2.16,6.55}) do lamp(x,-12.02,0xffddaa) end
for _,x in ipairs({-5.22,1.09,6.83}) do lamp(x,-15.52,0xffe6c6) end

function Morrow.fit(solid)
    Washrooms.fit(solid)
    for _,p in ipairs(walls) do solid(p.x,p.z,p.w,p.d,p.h,p.y) end
end

function Morrow.draw(k,z)
    local depth = Morrow.back-Morrow.front
    local center = z-Morrow.front-depth/2
    k:box(0,-0.05,center,18,0.12,depth,M.concrete+0x908879)
    k:box(0,3.88,center,18.3,0.26,depth,0x423e38)
    k:box(0,1.875,z-Morrow.back-0.1,18.4,3.75,0.2,ivory)
    for s=-1,1,2 do
        k:box(9.1*s,1.875,center,0.2,3.75,depth,brick)
        k:box(8.19*s,1.875,z-Morrow.front+0.1,1.98,3.75,0.2,brick)
    end
    for _,p in ipairs(walls) do
        local bottom = math.max(0.01,p.y)
        k:box(p.x,(bottom+3.75)/2,z+p.z,p.w,3.75-bottom,p.d,p.color)
    end
    if k.detail>0 then return end
    Washrooms.draw(k,z)
    for i=-14,14 do k:joint(i*0.6,0.014,center+0.035,0.012,depth-0.09,0.5) end
    for i=1,20 do k:joint(0,0.014,z-Morrow.front-i*0.6,17.92,0.012,0.5) end
    for _,r in ipairs(rooms) do
        local x,v = (r[1]+r[2])/2,z+Morrow.doors
        local w = r[2]-r[1]-0.17
        k:box(x,1.88,z-22.885,w,3.73,0.03,r[4])
        local office = r[3]=="Office"
        k:box(x,office and 0.014 or 0.009,z-19.83,w-0.04,0.005,6.09,office and oak or M.concrete+0xaca898)
        k:box(x,0.10,z-22.845,w,0.19,0.05,teal)
        for s=-1,1,2 do k:box(x+s*(w/2-0.02),0.10,z-19.8,0.04,0.19,6.04,teal) end
        x = r.entry
        k:box(x,2.82,v+0.12,2.23,0.42,0.08,steel)
        k:box(x,2.64,v+0.166,2.21,0.024,0.025,brass)
        k:box(x,2.47,v+0.14,1.54,0.11,0.13,steel)
        for s=-1,1,2 do k:box(x+s*0.656,1.22,v+0.10,0.083,2.44,0.04,steel) end
    end
    for _,l in ipairs(lights) do
        k:box(l.x,3.68,z+l.z,1.28,0.14,0.48,steel)
        k:box(l.x,3.6,z+l.z,1.19,0.056,0.39,0x01000000+l.color)
    end
    k:box(-5.96,2.8,z-9.57,2.15,0.42,0.12,teal)
    for s=-1,1,2 do k:box(-5.96+s*0.79,3.38,z-9.57,0.04,0.75,0.04,steel) end
end

function Morrow.label(fonts,x,z)
    fonts.bold:sign("Restrooms",x-5.96,2.8,z-9.49,0.208,0,0xffe4ad,0.02)
    for _,r in ipairs(rooms) do
        fonts.bold:sign(r.sign or r[3],x+r.entry,2.83,z+Morrow.doors+0.18,0.176,0,0xffe4ad,0.02)
    end
end

function Morrow.lights(renderer,x,z)
    for _,l in ipairs(lights) do report(renderer,x+l.x,3.29,z+l.z,4.1,l.color,0.92,false,1.4) end
end

return Morrow
