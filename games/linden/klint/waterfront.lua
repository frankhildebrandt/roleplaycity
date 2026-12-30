local Plan = require("games.linden.klint.plan")
local Quays = require("games.linden.klint.quays")
local Grounds = require("games.linden.klint.grounds")
local Grade = require("games.linden.klint.breakers.grade")
local Nature = require("games.linden.scenery.nature")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Waterfront = {}
local horizon = {x=0,z=0}

local function clear(x,z,r)
    return Grounds.clear(x,z,r) and Grade.clear(x,z,r) and Quays.clear(x,z,r)
end

function Waterfront.populate(cell)
    Quays.populate(cell)
    if Plan.shore(cell.x,cell.z) < -35 then return end
    cell.i,cell.j = cell.x/48,cell.z/48
    Nature.populate(cell,Grounds,clear)
end

local function edge(k,p)
    k:box(0,-2.36,0,p.w+0.05,4.78,1.42,M.concrete+0x514f49)
    k:box(0,-2.95,-0.41,p.w+0.07,1.13,0.75,M.salt+0x3c413b)
    k:box(0,Quays.top-0.195,0,p.w,0.39,Quays.width,M.concrete+0x777368)
    if k.detail > 1 then return end
    for i = -1,1 do
        local x = i*p.w/3
        k:box(x,-2.055,-0.81,0.39,4.03,0.36,M.iron+0x493932)
        k:box(x,-0.58,-0.91,0.48,0.2,0.32,M.iron+0x303331)
    end
end

function Waterfront.draw(g,cell,detail)
    for _, p in ipairs(cell.walls or {}) do
        edge(Frame.new(g,detail == 3 and horizon or cell,p,detail),p)
    end
    if not cell.nature then return end
    if detail < 3 then return Nature.draw(g,cell,detail) end
    Waterfront.canopy(g,cell.nature)
end

function Waterfront.canopy(g,trees)
    for _, t in ipairs(trees) do
        local x,y,z,h = t.x,t.y,t.z,t.h
        if t.species then
            g:tube(x,y-0.5,z,x,y+h*0.6,z,0.22,0.13,3,0x423e38)
            g:tube(x,y+h*0.34,z,x,y+h*0.72,z,h*0.11,h*0.22,5,0x324636)
            g:tube(x,y+h*0.72,z,x,y+h,z,h*0.22,h*0.09,5,0x485b38)
        end
    end
end

return Waterfront
