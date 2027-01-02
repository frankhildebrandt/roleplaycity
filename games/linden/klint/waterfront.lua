local Plan = require("games.linden.klint.plan")
local Quays = require("games.linden.klint.quays")
local Grounds = require("games.linden.klint.grounds")
local Grade = require("games.linden.klint.breakers.grade")
local taken = require("games.linden.klint.beach.clearing")
local apron = require("games.linden.klint.waterfront.apron")
local Moorage = require("games.linden.klint.waterfront.moorage")
local Vessels = require("games.linden.klint.waterfront.vessels")
local pilings = require("games.linden.klint.waterfront.pilings")
local Stairs = require("games.linden.klint.waterfront.stairs")
local flight = require("games.linden.klint.waterfront.stairs.draw")
local Nature = require("games.linden.scenery.nature")
local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Waterfront = {}
local horizon = {x=0,z=0}
local salt, crust = M.salt+0x3c413b, M.salt+0x777566
local bends, depth, lip = {}, 0.716, 0.03

-- Two quarter-point smoothing passes put the coastline on a sixteenth-metre grid.
local function key(x,z)
    return math.floor(x*16+0.5)+65536*math.floor(z*16+0.5)
end

-- Neighbouring walls use the same half-angle tangent, even across streamed tiles.
for _,coast in ipairs(Plan.coasts) do
    local a = coast[#coast]
    for i,b in ipairs(coast) do
        local c = coast[i%#coast+1]
        local x,z = b.x-a.x,b.z-a.z
        local u,v = c.x-b.x,c.z-b.z
        local lengths = math.sqrt((x*x+z*z)*(u*u+v*v))
        bends[key(b.x,b.z)] = (x*v-z*u)/(lengths+x*u+z*v)
        a = b
    end
end

local function clear(x,z,r)
    return Grounds.clear(x,z,r) and Grade.clear(x,z,r) and Quays.clear(x,z,r) and not Quays.paved(x,z,r) and Stairs.clear(x,z,r)
        and not taken(x,z,r)
end

function Waterfront.populate(cell)
    Quays.populate(cell)
    Stairs.populate(cell)
    Moorage.populate(cell)
    Vessels.populate(cell)
    if Plan.shore(cell.x,cell.z) < -35 then return end
    cell.i,cell.j = cell.x/48,cell.z/48
    Nature.populate(cell,Grounds,clear)
end

-- Sample the same high-water mark at shared ends, even where a bridge lowers the cap.
local function highWater(k,p,x)
    local u,v = p.x+x*k.c,p.z-x*k.s
    return Grounds.sea-p.y+0.61+0.09*math.sin(u*1.37+v*0.93)
end

-- Tangent of half the turn from this section into the next one.
local function bend(k,p,side)
    local x = side*p.w/2
    return bends[key(p.x+x*k.c,p.z-x*k.s)] or 0
end

-- Follow the exposed end of the concrete back to the bisector. Inside bends meet on the face.
local function endFace(k,p,side,bottom)
    local x = side*p.w/2
    local y = highWater(k,p,x)
    local turn = bend(k,p,side)
    if depth*turn<=lip then return x+side*depth*turn,y,false end
    x = x+side*lip
    local a,b = -depth,-lip/turn
    if side<0 then a,b = b,a end
    k:tri(x,y,a,x,y,b,x,bottom,b,salt)
    k:tri(x,y,a,x,bottom,b,x,bottom,a,salt)
    return x,y,true
end

-- Fan the three waterline spans to one submerged corner. Two returns use the crust budget.
local function tide(k,p,seed)
    local bottom = Grounds.sea-p.y-0.52
    local x,y,left = endFace(k,p,-1,bottom)
    local stop,top,right = endFace(k,p,1,bottom)
    k:tri(x,y,-depth,stop,bottom,-depth,x,bottom,-depth,salt)
    for i=1,3 do
        local u = i==3 and stop or p.w*(i/3-0.5)
        local v = i==3 and top or highWater(k,p,u)
        k:tri(x,y,-depth,u,v,-depth,stop,bottom,-depth,salt)
        if not (left and right) and (seed+i)%3~=0 then
            local f = 0.32+(seed+i*3)%8*0.08
            k:tri(x,y,-0.72,x+f*(u-x),y+f*(v-y),-0.72,x+0.19*(u-x),y-0.064,-0.72,crust)
        end
        x,y = u,v
    end
end

local function edge(k,p)
    local seed
    if p.paved then apron(k,p,bend(k,p,-1),bend(k,p,1)) end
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
        local k = Frame.new(g,detail == 3 and horizon or cell,p,detail)
        edge(k,p)
        if p.moorage and detail < 3 then p.moorage.draw(k,p) end
    end
    for _, p in ipairs(cell.stairs or {}) do flight(Frame.new(g,detail == 3 and horizon or cell,p,detail)) end
    Vessels.draw(g,cell,detail)
    if not cell.nature then return end
    if detail < 3 then return Nature.draw(g,cell,detail) end
    Waterfront.canopy(g,cell.nature)
end

function Waterfront.canopy(g,trees)
    for _, t in ipairs(trees) do
        local x,y,z,h = t.x,t.y,t.z,t.tall or t.h
        if t.species then
            g:tube(x,y-0.5,z,x,y+h*0.6,z,0.22,0.13,3,0x423e38)
            g:tube(x,y+h*0.34,z,x,y+h*0.72,z,h*0.11,h*0.22,5,0x324636)
            g:tube(x,y+h*0.72,z,x,y+h,z,h*0.22,h*0.09,5,0x485b38)
        end
    end
end

return Waterfront
