local Plan = require("games.linden.klint.plan")
local Quays = require("games.linden.klint.quays")
local Grounds = require("games.linden.klint.grounds")
local Grade = require("games.linden.klint.breakers.grade")
local pilings = require("games.linden.klint.waterfront.pilings")
local Nature = require("games.linden.scenery.nature")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Waterfront = {}
local horizon = {x=0,z=0}
local salt, crust = M.salt+0x3c413b, M.salt+0x777566

local function clear(x,z,r)
    return Grounds.clear(x,z,r) and Grade.clear(x,z,r) and Quays.clear(x,z,r)
end

function Waterfront.populate(cell)
    Quays.populate(cell)
    if Plan.shore(cell.x,cell.z) < -35 then return end
    cell.i,cell.j = cell.x/48,cell.z/48
    Nature.populate(cell,Grounds,clear)
end

-- Sample the same high-water mark at shared ends, even where a bridge lowers the cap.
local function highWater(k,p,x)
    local u,v = p.x+x*k.c,p.z-x*k.s
    return Grounds.sea-p.y+0.61+0.09*math.sin(u*1.37+v*0.93)
end

-- Only the seaward face is wet. Leave broken salt deposits along its upper edge.
local function tide(k,p,seed)
    local bottom = Grounds.sea-p.y-0.52
    local x = -p.w/2
    local y = highWater(k,p,x)
    for i=1,3 do
        local u = p.w*(i/3-0.5)
        local v = highWater(k,p,u)
        k:tri(x,y,-0.716,u,v,-0.716,u,bottom,-0.716,salt)
        k:tri(x,y,-0.716,u,bottom,-0.716,x,bottom,-0.716,salt)
        if (seed+i)%3~=0 then
            local f = 0.32+(seed+i*3)%8*0.08
            k:tri(x,y,-0.72,x+f*(u-x),y+f*(v-y),-0.72,x+0.19*(u-x),y-0.064,-0.72,crust)
        end
        x,y = u,v
    end
end

local function edge(k,p)
    local seed
    k:box(0,-2.36,0,p.w+0.05,4.78,1.42,M.concrete+0x514f49)
    if k.detail==0 then
        seed = math.floor(p.x*71+p.z*53)%997
        tide(k,p,seed)
    else
        k:box(0,-2.95,-0.41,p.w+0.07,1.13,0.75,salt)
    end
    k:box(0,Quays.top-0.195,0,p.w,0.39,Quays.width,M.concrete+0x777368)
    if k.detail < 2 then pilings(k,p,seed,Grounds.sea-p.y) end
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
