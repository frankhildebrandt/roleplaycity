-- Lawn, paths, trees and the flagpole around the house. The river side stays open.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Planting = require("games.linden.klint.planting")
local Trees = require("games.linden.scenery.nature.trees")
local Species = require("games.linden.scenery.nature.species")
local Site = require("games.linden.klint.townhall.site")
local Garden = {}
local low = -Site.drop
local plot,front = Site.plot,-Site.d/2
local lawn,path,edging = M.grass+0x5d7b3f,M.flags+0xa39c8c,M.concrete+0x9a9382
local steel,glow = M.iron+0x24302d,0x01ffe3b4
local flag = {x=15.6,z=-12.8,h=9}
local lamps = {{-19.8,-10.4},{13.6,-14.4}}
local elm,birch = Species.alder,Species.birch
local trees = {
    {x=7.4,z=-12.7,h=6.6,variant=elm.first,yaw=1},{x=-19.5,z=1,h=7.1,variant=elm.first+1,yaw=4},
    {x=-11,z=13,h=7.4,variant=birch.first,yaw=2},{x=10.5,z=13,h=7,variant=birch.first+1,yaw=5},
}
-- Beds along the facade: middle, width and depth.
local beds = {{-10.1,-10.4,10.2,1.6},{10.4,-10.3,10.6,1.4},{0,10.3,28,1.3}}

local function strip(k,x1,x2,z1,z2,top,color)
    k:box((x1+x2)/2,(top+low-0.1)/2,(z1+z2)/2,x2-x1,top-low+0.1,z2-z1,color)
end

-- The stripes carry the seal of Klint's harbour: navy, cream and verdigris.
local function pennant(k)
    local colors = {0x233c55,0xe9e0ca,0x3f7a6c}
    for i=0,5 do
        for j=1,3 do
            local x,y = flag.x+0.08+i*0.38,low+flag.h-0.25-j*0.45
            Paint.face(k,x+0.19,y+0.225,flag.z,0.38,0.45,colors[j])
            Paint.face(k:at(x+0.19,y+0.225,flag.z,180),0,0,0,0.38,0.45,colors[j])
        end
    end
end

local function furniture(k)
    for _,p in ipairs(lamps) do
        k:post(p[1],low,p[2],0.13,0.5,steel,0.07,8)
        k:post(p[1],low+0.5,p[2],0.05,2.9,steel,nil,8)
        k:oval(p[1],low+3.6,p[2],0.24,0.24,0.24,12,glow)
    end
    k:post(flag.x,low,flag.z,0.28,0.35,edging,0.24,12)
    k:post(flag.x,low+0.35,flag.z,0.07,flag.h-0.35,0xd8d5cb,0.035,8)
    k:ball(flag.x,low+flag.h+0.06,flag.z,0.09,0xcaa565)
    if k.g.flag then k:flag(flag.x,flag.z,function() pennant(k) end) else pennant(k) end
end

function Garden.draw(k)
    strip(k,plot.left,plot.right,front,plot.front,low-0.03,lawn)
    strip(k,plot.left,Site.ramp.left,plot.back,front,low,path)
    strip(k,Site.ramp.left,plot.right,plot.back,-14.8,low,path)
    strip(k,Site.ramp.left,-3.4,-14.8,Site.ramp.back,low-0.02,lawn)
    strip(k,3.4,plot.right,-14.8,front,low-0.02,lawn)
    strip(k,Site.ramp.left,-4.8,Site.ramp.front,front,low-0.02,lawn)
    if k.detail>2 then return end
    for _,t in ipairs(trees) do
        local root = k:at(t.x,low,t.z)
        Trees.broadleaf(k.g,root.x,root.y,root.z,t,k.detail)
    end
    if k.detail>1 then return end
    for i,p in ipairs(beds) do
        k:box(p[1],low+0.06,p[2],p[3],0.14,p[4],M.soil+0x56493a)
        Planting.border(k:at(p[1],low+0.13,p[2],i==3 and 0 or 180),p[3]-0.3,i*3,false)
    end
    furniture(k)
end

function Garden.build(b)
    for _,t in ipairs(trees) do b:solid(t.x,low+t.h/2,t.z,0.31,t.h,0.31) end
    for _,p in ipairs(beds) do b:solid(p[1],low+0.35,p[2],p[3],0.7,p[4]) end
    for _,p in ipairs(lamps) do
        b:solid(p[1],low+1.8,p[2],0.26,3.6,0.26)
        b:light(p[1],low+3.3,p[2],11,0xffe2b4,1.3)
    end
    b:solid(flag.x,low+2,flag.z,0.5,4,0.5)
    b:prop("bank",11.4,-11.8,180,low)
end

return Garden
