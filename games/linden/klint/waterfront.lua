local Plan = require("games.linden.klint.plan")
local Buckets = require("engine.world.buckets")
local Grounds = require("games.linden.klint.grounds")
local Grade = require("games.linden.klint.breakers.grade")
local Nature = require("games.linden.scenery.nature")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Waterfront = {}
local horizon = {x=0,z=0}
local walls = Buckets.new(48)

-- The exposed side of each quay faces out to sea. Leave the southern headlands rocky.
for _, coast in ipairs(Plan.coasts) do
    local a = coast[#coast]
    for _, b in ipairs(coast) do
        local dx,dz = b.x-a.x,b.z-a.z
        local length = math.sqrt(dx*dx+dz*dz)
        local n = math.ceil(length/15)
        for i = 1,n do
            local t = (i-0.5)/n
            local x,z = a.x+t*dx,a.z+t*dz
            if z < 12500 or (x < 408 and z < 12920) or not Grounds.clear(x,z,5) then
                local wall = {x=x,y=0,z=z,w=length/n,yaw=math.atan2(-dz,dx)}
                -- Keep the cap below the deck where an angled approach crosses the quay.
                for j=-2,2 do
                    if Plan.deck(x+j*dx/(4*n),z+j*dz/(4*n)) then wall.y=-0.16 break end
                end
                walls:add(wall,x+24,z+24,x+24,z+24)
            end
        end
        a = b
    end
end

local function clear(x,z,r)
    return Grounds.clear(x,z,r) and Grade.clear(x,z,r)
end

function Waterfront.populate(cell)
    cell.walls = walls:at(cell.x,cell.z)
    if Plan.shore(cell.x,cell.z) < -35 then return end
    cell.i,cell.j = cell.x/48,cell.z/48
    Nature.populate(cell,Grounds,clear)
end

local function edge(k,p)
    k:box(0,-2.36,0,p.w+0.05,4.78,1.42,M.concrete+0x514f49)
    k:box(0,-2.95,-0.41,p.w+0.07,1.13,0.75,M.salt+0x3c413b)
    k:box(0,-0.14,0,p.w,0.39,1.65,M.concrete+0x777368)
    if k.detail > 1 then return end
    for i = -1,1 do
        local x = i*p.w/3
        k:box(x,-2.02,-0.81,0.39,4.1,0.36,M.iron+0x493932)
        k:box(x,-0.58,-0.91,0.48,0.2,0.32,M.iron+0x303331)
    end
end

function Waterfront.draw(g,cell,detail)
    for _, p in ipairs(cell.walls or {}) do
        edge(Frame.new(g,detail == 3 and horizon or cell,p,detail),p)
    end
    if not cell.nature then return end
    if detail < 3 then return Nature.draw(g,cell,detail) end
    for _, t in ipairs(cell.nature) do
        local x,y,z,h = t.x,t.y,t.z,t.h
        if t.species then
            g:tube(x,y-0.5,z,x,y+h*0.6,z,0.22,0.13,3,0x423e38)
            g:tube(x,y+h*0.34,z,x,y+h*0.72,z,h*0.11,h*0.22,5,0x324636)
            g:tube(x,y+h*0.72,z,x,y+h,z,h*0.22,h*0.09,5,0x485b38)
        end
    end
end

return Waterfront
