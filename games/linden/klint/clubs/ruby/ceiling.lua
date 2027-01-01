local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local speaker = require("games.linden.klint.clubs.speaker")
local Ceiling = {}
local field,rib,boss = M.lacquer+0x4a1822,M.lacquer+0x6b2632,M.lacquer+0x8a3a3c
local brass,black,mirror = M.lacquer+0xb98a4a,M.iron+0x241a20,M.lacquer+0x4b1526
local bulb,glow = 0x01ffbb76,0x016e1822
local lenses = {0x01ff4f9a,0x01ffb070,0x01fb5057}
-- Pressed tin spans the hall between the lobby wall and the dressing room. Metres from the entrance.
local hall = {from=-4.18,to=-13.98,half=6.94,across=12,along=9}
local canopy = {y=3.58,margin=0.42}
local truss = {x=1.98,y=3.3,from=-13.3,to=-6.5}

local function tin(k)
    local d = hall.from-hall.to
    k:box(0,3.738,(hall.from+hall.to)/2,2*hall.half,0.02,d,field)
    if k.detail>0 then return end
    local w,l = 2*hall.half/hall.across,d/hall.along
    for i=0,hall.across do k:box(-hall.half+i*w,3.715,(hall.from+hall.to)/2,0.07,0.03,d,rib) end
    for j=0,hall.along do k:box(0,3.713,hall.from-j*l,2*hall.half,0.03,0.07,rib) end
    for i=1,hall.across do
        for j=1,hall.along do
            local x,z = -hall.half+(i-0.5)*w,hall.from-(j-0.5)*l
            k:post(x,3.716,z,0.34,0.016,rib,0.37,12)
            k:post(x,3.69,z,0.1,0.03,boss,0.2,6)
        end
    end
end

-- A brass cornice hides a dim red line, so the outline of the hall stays readable.
local function cornice(k)
    local z,d = (hall.from+hall.to)/2,hall.from-hall.to
    for s=-1,1,2 do
        k:bevel(s*(hall.half-0.07),3.5,z,0.1,0.1,d,brass,0.02,0.012)
        k:box(s*(hall.half-0.07),3.562,z,0.03,0.02,d,glow)
    end
end

-- The canopy repeats the outline of the runway overhead. Bulbs run along its rim like on an old theatre front.
local function marquee(k)
    local r = Plan.runway
    local half,tip = r.half+canopy.margin,r.tip+canopy.margin
    local open = math.pi-math.asin(half/tip)
    local neck,edge = r.z-math.sqrt(tip^2-half^2),{}
    for i=0,8 do edge[#edge+1] = {-half,Plan.front+(neck-Plan.front)*i/8} end
    for i=1,23 do
        local a = open*(2*i/24-1)
        edge[#edge+1] = {tip*math.sin(a),r.z+tip*math.cos(a)}
    end
    for i=8,0,-1 do edge[#edge+1] = {half,Plan.front+(neck-Plan.front)*i/8} end
    local y = canopy.y
    for i=2,#edge do
        local b,c = edge[i-1],edge[i]
        local x,z,u,w = r.x+b[1],b[2],r.x+c[1],c[2]
        k:tri(r.x,y,r.z,u,y,w,x,y,z,mirror)
        k:tri(x,y-0.05,z,u,y-0.05,w,u,3.72,w,rib)
        k:tri(x,y-0.05,z,u,3.72,w,x,3.72,z,rib)
        k:rod(x,y-0.05,z,u,y-0.05,w,0.022,brass,6)
        k:ball((x+u)/2,y-0.085,(z+w)/2,0.032,bulb)
    end
    k:tri(r.x,y,r.z,r.x-half,y,Plan.front,r.x+half,y,Plan.front,mirror)
end

-- One can with a coloured filter looks across the rail at the middle of the runway.
local function can(k,s,z,lens)
    local x,y = Plan.runway.x+s*truss.x,truss.y-0.2
    local dx,dy = -s*0.58,-0.81
    k:box(x,truss.y-0.05,z,0.05,0.1,0.05,black)
    for t=-1,1,2 do k:box(x,y+0.02,z+t*0.125,0.03,0.2,0.012,black) end
    k:tube(x-dx*0.14,y-dy*0.14,z,x+dx*0.13,y+dy*0.13,z,0.085,0.11,12,black)
    k:rod(x+dx*0.13,y+dy*0.13,z,x+dx*0.15,y+dy*0.15,z,0.118,brass,12)
    k:rod(x+dx*0.145,y+dy*0.145,z,x+dx*0.155,y+dy*0.155,z,0.098,lens,12)
end

local function trusses(k)
    local y,step = truss.y,0.4
    for s=-1,1,2 do
        local x = Plan.runway.x+s*truss.x
        for _,t in ipairs({0,0.2}) do k:rod(x,y+t,truss.from,x,y+t,truss.to,0.022,black,8) end
        local n = math.floor((truss.to-truss.from)/step)
        for i=0,n-1 do
            local z,up = truss.from+i*step,i%2*0.2
            k:rod(x,y+up,z,x,y+0.2-up,z+step,0.011,black,5)
        end
        for i=0,3 do
            local z = truss.from+0.7+i*1.75
            k:post(x,y+0.2,z-0.3,0.009,3.72-y-0.2,black)
            can(k,s,z,lenses[(i+(s+1)/2)%3+1])
        end
        k:cord(0.012,0x15151c,{x+0.05,y+0.22,truss.from, x+0.04,y+0.2,-11, x+0.06,y+0.23,-9, x+0.05,y+0.2,truss.to})
    end
end

function Ceiling.draw(k)
    tin(k)
    if k.detail>0 then return end
    cornice(k)
    marquee(k)
    trusses(k)
    for s=-1,1,2 do
        for _,z in ipairs({-6.35,-13.45}) do
            speaker(k:at(s*6.97,0,z,-s*90),2.95,s*(z> -9 and 1 or -1)*32,black,brass)
        end
    end
end

return Ceiling
