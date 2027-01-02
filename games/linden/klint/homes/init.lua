local Facade = require("games.linden.klint.homes.facade")
local Pictures = require("games.linden.klint.homes.pictures")
local Plan = require("games.linden.klint.homes.plan")
local Shell = require("games.linden.klint.homes.studio.shell")
local Stairs = require("games.linden.klint.homes.stairs")
local Stock = require("games.linden.klint.homes.stock")
local Stoop = require("games.linden.klint.homes.stoop")
local Storeys = require("games.linden.klint.homes.storeys")
local Homes = {}
local objects

local function footprint(b)
    local r,open = b.reach,b.layout=="gallery" or b.layout=="cottage"
    local z1,z2 = open and r.z1 or -b.d/2,b.d/2
    local x1,za = b:point(-b.w/2,z1)
    local x2,zb = b:point(b.w/2,z2)
    return math.min(x1,x2),math.max(x1,x2),math.min(za,zb),math.max(za,zb)
end

-- New homes take over every closed block on their plot.
function Homes.replace(b)
    if b.residents or b.community then return false end
    local rx,rz = b.rx or b.w/2,b.rz or b.d/2
    for _,home in ipairs(Stock.all()) do
        if not home.host and not home.above then
            local x1,x2,z1,z2 = footprint(home)
            if b.x+rx>x1+0.2 and b.x-rx<x2-0.2 and b.z+rz>z1+0.2 and b.z-rz<z2-0.2 then
                b.homes = home
                return true
            end
        end
    end
end

-- Flats above a shop share its house. The shop keeps its rooms, the storeys follow the flats.
function Homes.fit(b)
    local home = b.address and Stock.above(b.address)
    if not home or b.homes then return end
    local front = b.z+b.facing*b.d/2
    b.homes,b.residents,b.cuts,b.bays,b.pictures = home,true,home.cuts,home.bays,Pictures.wall(home)
    b.w,b.d,b.h,b.style,b.seed = home.w+0.24,home.d+0.24,home.y+home.h,home.style,home.seed
    b.x,b.z = home.x,front-b.facing*b.d/2
end

function Homes.install(list)
    objects = list
end

-- The upper storeys of a villa stand back from the ground floor, each behind its own glass.
local function recessed(b,put)
    for n=1,b.top do
        for _,f in ipairs(b.outline(n)) do
            local middle,span = (f.from+f.to)/2,f.to-f.from
            local across = f.at-f.out*0.13
            if f.upright then put(across,middle,0.26,span,b.heights[n],b.pitch)
            else put(middle,across,span,0.26,b.heights[n],b.pitch) end
        end
    end
end

-- Somebody on the street meets only the outer walls of the upper storeys. The rooms take over upstairs.
local function envelope(cell,b)
    if b.top==0 or math.abs(b.x-cell.x)>24+b.rx or math.abs(b.z-cell.z)>24+b.rz then return end
    local function put(u,v,w,d,y,h)
        local x,z = b:point(u,v)
        cell.solids[#cell.solids+1] = {x=x,y=b.y+y,z=z,w=w,d=d,h=h,cos=b.cos,sin=b.sin,volume=true}
    end
    if b.outline then return recessed(b,put) end
    if b.masses then return Shell.envelope(b,put) end
    local y,thick = b.heights[1],0.24
    for side=-1,1,2 do
        put(0,side*(b.d-thick)/2,b.w,thick,y,b.h-y)
        put(side*(b.w-thick)/2,0,thick,b.d,y,b.h-y)
    end
end

-- The horizon has cells without doors. It only wants to know which houses to draw.
function Homes.populate(cell)
    for _,b in ipairs(Stock.near(cell.x,cell.z)) do
        if cell.doors then
            Storeys.fill(objects,cell,b,0)
            envelope(cell,b)
            Stoop.solids(cell,b)
        end
        local x,z = b.x-cell.x,b.z-cell.z
        if x>=-24 and x<24 and z>=-24 and z<24 then
            cell.homes = cell.homes or {}
            cell.homes[#cell.homes+1] = b
        end
    end
end

-- One storey of every home in this cell, for people who are up there.
function Homes.storey(cell,n)
    for _,b in ipairs(Stock.near(cell.x,cell.z)) do
        if n<=b.top then Storeys.fill(objects,cell,b,n) end
    end
end

function Homes.height(n,x,z)
    if n<1 then return end
    local b,u,v = Stock.at(x,z)
    if b and n<=b.top then return b.y+Stairs.height(b,n,u,v) end
end

function Homes.ground(x,z)
    local b,u,v = Stock.at(x,z)
    if not b then return Stoop.ground(x,z) end
    local space = Plan.at(b.plans[0],u,v)
    if not space or space.kind=="garden" or space.kind=="void" then return Stoop.ground(x,z) end
    return b.y+Stairs.height(b,0,u,v)
end

function Homes.advance(p,previousZ,previousX)
    local b,u,v = Stock.at(p.x,p.z)
    if not b or not previousZ then return end
    local n = p.state.floor or 0
    if n>b.top then return end
    local before,behind = b:locate(previousX or p.x,previousZ)
    p.state.floor = Stairs.advance(b,n,u,v,before,behind)
    if n>0 or Plan.at(b.plans[0],u,v) then return true end
end

Homes.draw,Homes.label,Homes.lights = Facade.draw,Facade.label,Facade.lights

return Homes
