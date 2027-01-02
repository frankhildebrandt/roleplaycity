local M = require("games.linden.scenery.materials")
local Clubhouse = require("games.linden.klint.community.clubhouse")
local Paint = require("games.linden.scenery.traces.paint")
local Tools = require("games.linden.klint.community.wall_tools")
local Bike = require("games.linden.klint.community.project_bike")
local Floor = require("games.linden.klint.community.club_zones")
local engineBench = require("games.linden.klint.community.engine_bench")
local black,rust,bone,steel = 0x191616,0xc4562b,0xeadfc8,0xaeb6b8

-- The badge shows an open shark's jaw that has bitten into a spanner.
local function badge(k,r)
    k:rod(0,0,0,0,0,0.03,r,black,36)
    k:loop(0,0,0.03,0.94*r,0.94*r,0.045*r,rust,true,36)
    local rx,ry,count = 0.62*r,0.54*r,18
    k:loop(0,0,0.05,rx,ry,0.075*r,bone,true,28)
    for i=0,count-1 do
        local a,half = i*2*math.pi/count,math.pi/count*0.86
        local length = (0.66-0.1*(i%2))
        k:tri(rx*math.cos(a-half),ry*math.sin(a-half),0.08,rx*math.cos(a+half),ry*math.sin(a+half),0.08,
            rx*length*math.cos(a),ry*length*math.sin(a),0.08,bone)
    end
    local c,s = math.cos(0.42),math.sin(0.42)
    k:rod(-0.6*r*c,-0.6*r*s,0.1,0.6*r*c,0.6*r*s,0.1,0.07*r,steel,8)
    for side=-1,1,2 do
        local x,y = side*0.7*r*c,side*0.7*r*s
        for i=-2,2 do
            local a,b = 0.42+(side<0 and math.pi or 0)+math.pi+(i-0.5)*0.85,0.42+(side<0 and math.pi or 0)+math.pi+(i+0.5)*0.85
            k:rod(x+0.13*r*math.cos(a),y+0.13*r*math.sin(a),0.1,x+0.13*r*math.cos(b),y+0.13*r*math.sin(b),0.1,0.05*r,steel,6)
        end
    end
end

local Rustjaws = {
    shop=true, curtained=true, name="RUSTJAWS MC", trim=black, ink=rust, glow=0xff7a3a,
    skin=M.exterior(M.brick)+0x6b3f30, floor=M.concrete+0x5f5a55, cloth=0x7a2b22,
    wall=M.brick+0x7d4634, badge=badge, darts=-5.55, photos=-10.8, rug=0x3a2522,
}
Rustjaws.zones = Floor.layout(Rustjaws,{{2.5,-2.4}},{{2.5,-2.4,2.05},{-2.45,-4,2.1},{-2.45,-5,2.1}},{{-2.45,-4.5,0.84,1.8,0.88}})

function Rustjaws.fit(b)
    Clubhouse.fit(b)
    b:prop("asphalt_boxsack",-1.9,-15.4)
    b:prop("ganghof_werkbank",-6.8,-8.6,90)
    b:prop("asphalt_werkzeugwagen",-4.3,-7.7,14)
    b:prop("story_reifen",-6.3,-11.5)
    b:solid(-4.6,0.72,-2.6,2.3,1.44,0.8)
    b:prop("asphalt_plakate",7.34,-12.2,-90,2.3)
    b:prop("asphalt_werkstattlappen",-5.5,-2.42,25,0.4)
    b:prop("asphalt_nusskasten",-6.7,-7.45,80,0.93)
end

-- Painted outlines show which tool is missing.
local function shadowBoard(k)
    k:box(0,0,0.01,2.9,1.0,0.02,M.planks+0x8d6844)
    for i=0,7 do
        local length = 0.2+i*0.035
        Paint.face(k,-1.3+i*0.11,0.16,0.021,0.05,length+0.07,bone)
        if i~=5 then Tools.spanner(k:at(0,0,0.01),-1.3+i*0.11,0.16,length) end
    end
    for i=0,2 do Tools.hammer(k:at(0,0,0.015),-0.2+i*0.22,0.14,0.36+i*0.03) end
    for i=0,5 do Tools.driver(k:at(0,0,0.015),0.6+i*0.09,0.2,0.24,i%2==0 and rust or 0xe2b13c) end
    Tools.saw(k:at(0,0,0.015),-0.85,-0.31,0.62)
    Tools.saw(k:at(0,0,0.015),0,-0.31,0.5)
    for i=0,2 do k:loop(0.65+i*0.25,-0.28,0.03,0.09,0.1,0.014,black,true,14) end
end

-- Oil and tyre marks lead from the gate to the bench.
local function floorTraces(k)
    local oil,rubber = M.wear+0x2e2b29,M.wear+0x3a3735
    for i,p in ipairs({{-3.9,-3.5,0.4},{-5.9,-7,0.3},{-4.9,-9.1,0.46},{-3.2,-6.3,0.18},{-6.1,-3.6,0.16}}) do
        Paint.spot(k,p[1],0.005+i*0.0004,p[2],p[3],p[3]*0.7,oil,{1,0.93,0.84,0.88,0.97,1.04,0.98,0.86,0.78,0.83,0.94,1.07,1.1,1.05})
    end
    for s=0,1 do Paint.stroke(k,0.004,0.11,rubber,{-3+s*0.16,-0.4,-2.9+s*0.16,-2.4,-3.2+s*0.16,-4.6,-3.9+s*0.16,-6.4}) end
end

function Rustjaws.draw(k,b)
    Clubhouse.draw(k,b)
    local x,z,depth,length,height = unpack(Rustjaws.zones.islands[1])
    engineBench(k:at(x,0,z,90),length,depth,height)
    if k.detail>0 then return end
    Bike.draw(k:at(-4.6,0,-2.6,180),rust)
    shadowBoard(k:at(-7.35,2.25,-8.6,90))
    floorTraces(k)
end

return Rustjaws
