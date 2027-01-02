-- The clock tower over the entrance: brick shaft, four dials, an open belfry and a slate spire with a weather vane.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Site = require("games.linden.klint.townhall.site")
local Arch = require("games.linden.klint.townhall.arch")
local Tower = {}
local half,proud = 3.2,Site.tower.proud
local middle = -Site.d/2-proud+half
local dial = {y=15.9,r=1.3}
local slate,copper,gold,dark = M.roof+0x465057,M.iron+0x5f8f7e,0xcaa565,0x1f2628
local belfry,spire = 18.4,22.2

local function ring(k,y,out,h,color)
    k:box(0,y,0,2*(half+out),h,2*(half+out),color)
end

local function clock(k,s)
    local sides = k.detail<2 and 40 or 12
    k:rod(0,0,0,0,0,0.1,dial.r+0.22,s.stone,sides)
    k:rod(0,0,0.1,0,0,0.14,dial.r,M.backlit+0xefe3c6,sides)
    if k.detail>1 then return end
    for i=1,12 do
        local a = i*math.pi/6
        local r,l = dial.r*0.86,i%3==0 and 0.24 or 0.14
        k:rod(r*math.sin(a),r*math.cos(a),0.145,(r-l)*math.sin(a),(r-l)*math.cos(a),0.145,i%3==0 and 0.04 or 0.025,dark,4)
    end
end

local function shaft(k,s)
    k:box(0,(9+belfry)/2,0,2*half,belfry-9,2*half,s.face)
    ring(k,13.5,0.1,0.28,s.stone)
    ring(k,belfry,0.3,0.45,s.stone)
    for i=0,3 do
        local face = k:at(half*math.sin(i*math.pi/2),0,half*math.cos(i*math.pi/2),90*i)
        clock(face:at(0,dial.y,0.02),s)
        for j=-1,1 do Paint.face(face,j*1.15,11.9,0.03,0.55,1.7,M.glass+0x36474f) end
        if k.detail<2 then
            for side=-1,1,2 do face:box(side*(half-0.35),15.8,0.06,0.7,4.4,0.14,s.face) end
            for j=-1,1 do
                face:box(j*1.15,10.98,0.08,0.8,0.14,0.18,s.stone)
                face:box(j*1.15,12.85,0.05,0.8,0.2,0.12,s.stone)
            end
        end
    end
end

-- Arched openings with louvres between four corner piers.
local function bells(k,s)
    local r = half-0.25
    local y,h = belfry+0.22,spire-belfry-0.45
    k:box(0,y+h/2,0,2*r-0.9,h,2*r-0.9,dark)
    for i=0,3 do
        local a = math.rad(90*i)
        local face = k:at(r*math.sin(a),y,r*math.cos(a),90*i)
        face:box(-(r-0.55),h/2,-0.55,1.1,h,1.1,s.face)
        if k.detail>1 then face:box(0,h-0.35,-0.2,2*r-2.2,0.7,0.4,s.stone)
        else
            local opening = r-1.1
            Arch.wall(face:at(0,h-opening-0.15,0),opening,opening+0.15,-0.04,0.4,s.stone,8)
            for j=0,6 do face:box(0,0.2+j*0.3,-0.28,2*opening,0.05,0.26,M.iron+0x54635d) end
        end
    end
end

local function pyramid(k,y1,r1,y2,r2,color)
    for i=0,3 do
        local side = k:at(0,0,0,90*i)
        side:tri(-r1,y1,r1,r1,y1,r1,r2,y2,r2,color)
        if r2>0 then side:tri(-r1,y1,r1,r2,y2,r2,-r2,y2,r2,color) end
    end
end

-- A gull on the vane looks out over the river.
local function vane(k,y)
    k:post(0,y-0.2,0,0.06,1.9,gold,0.03)
    k:ball(0,y+0.35,0,0.2,gold)
    if k.detail>1 then return end
    k:rod(-0.7,y+1.1,0,0.7,y+1.1,0,0.025,gold,4)
    k:tri(0.7,y+1.25,0,0.7,y+0.95,0,1,y+1.1,0,gold)
    k:tri(0.7,y+1.25,0,1,y+1.1,0,0.7,y+0.95,0,gold)
    for s=-1,1,2 do
        k:tri(-0.1,y+1.55,0,0.3,y+1.55,0,s*0.15,y+1.95,s*0.45,gold)
        k:tri(0.3,y+1.55,0,-0.1,y+1.55,0,s*0.15,y+1.95,s*0.45,gold)
    end
    k:oval(0.05,y+1.55,0,0.32,0.1,0.1,8,gold)
end

function Tower.draw(k,s)
    for side=-1,1,2 do
        k:box(side*(half-0.4),7.025,-Site.d/2-proud/2+0.05,0.8,4.05,proud+0.1,s.face)
    end
    k:box(0,8.7,-Site.d/2-proud/2,2*half,1.2,proud,s.face)
    local t = k:at(0,0,middle)
    shaft(t,s)
    bells(t,s)
    ring(t,spire,0.35,0.4,s.stone)
    pyramid(t,spire+0.2,half+0.45,spire+1.7,half-0.8,slate)
    pyramid(t,spire+1.7,half-0.8,spire+9.3,0,slate)
    t:box(0,spire+1.7,0,2*half-1.5,0.12,2*half-1.5,copper)
    vane(t,spire+9.2)
end

-- The pivots of the moving hands on all four dials, in the form the world clocks use.
function Tower.dials()
    local list = {}
    for i=0,3 do
        local yaw = i*math.pi/2
        list[i+1] = {x=Site.x,y=Site.y+dial.y,z=Site.z+middle,scale=1,c=math.cos(yaw),s=math.sin(yaw),yaw=yaw,range=90,
            dial={y=0,z=half+0.19,r=dial.r}}
    end
    return list
end

return Tower
