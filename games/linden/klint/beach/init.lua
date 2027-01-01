local Buckets = require("engine.world.buckets")
local Path = require("games.linden.klint.beach.path")
local Site = require("games.linden.klint.beach.site")
local Boards = require("games.linden.klint.beach.boards")
local Props = require("games.linden.klint.beach.props")
local Life = require("games.linden.klint.beach.life")
local Bar = require("games.linden.klint.beach.bar")
local Pavement = require("games.linden.klint.lanes.height")
local Frame = require("games.linden.scenery.city.frame")
local Beach = {}
local origin,horizon = {x=0,y=0,z=0,yaw=0},{x=0,z=0}
local tile = 48

local function within(cell,x,z)
    return x>=cell.x-tile/2 and x<cell.x+tile/2 and z>=cell.z-tile/2 and z<cell.z+tile/2
end

-- Only tiles that touch the boards or the furnished cove have something to show.
local function near(cell)
    local a = Site.area
    return math.abs(cell.x-a.x)<a.rx+tile/2 and math.abs(cell.z-a.z)<a.rz+tile/2
end

-- Loungers, tables, pines and low lights are regular objects, so guests can lie down and sit.
function Beach.install(objects)
    local beach = objects:group({x=0,z=0})
    for _,p in ipairs(Site.pairs) do
        for side=-1,1,2 do beach:place("strand_liege",{x=p.x+side*Site.spread,z=p.z}) end
    end
    for _,t in ipairs(Site.tables) do
        beach:place("klint_wohn_beistelltisch",t)
        for side=-1,1,2 do beach:place("eigenheim_terrassensessel",{x=t.x+side*0.86,z=t.z,yaw=-side*72}) end
    end
    for _,p in ipairs(Site.pines) do
        beach:place("eigenheim_strandkiefer",{x=p[1],z=p[2],yaw=p[3],scale=p[4]})
    end
    for _,p in ipairs(Site.lamps) do beach:place("eigenheim_wegleuchte",p) end
end

local solids = Buckets.new(tile)
for _,box in ipairs(Props.solids) do
    local u = (box.w*math.abs(box.cos)+box.d*math.abs(box.sin))/2
    local v = (box.d*math.abs(box.cos)+box.w*math.abs(box.sin))/2
    local x,z = box.x+tile/2,box.z+tile/2
    solids:add(box,x-u,z-v,x+u,z+v)
end

function Beach.populate(cell)
    for _,box in ipairs(solids:at(cell.x+tile/2,cell.z+tile/2) or {}) do cell.solids[#cell.solids+1] = box end
    Life.populate(cell)
    if not near(cell) then return end
    cell.venues = cell.venues or {}
    local a = Site.area
    cell.venues[#cell.venues+1] = {target=Site,x=a.x,z=a.z,rx=a.rx,rz=a.rz}
end

-- The boards cover the sand and the pavement keeps its own edge on top of them.
function Beach.ground(x,z)
    if not Path.near(x,z) then return end
    local gap,y = Path.nearest(x,z)
    if gap<=0 then return math.max(y,Pavement.lift(x,z)) end
    return Props.ground(x,z)
end

-- Steps on the walk, the sun deck and the ramp sound like wood. The sand around them belongs to the terrain.
function Beach.surface(x,z)
    if not Path.near(x,z) then return end
    if Path.nearest(x,z)<=0 then return "wood" end
    return Props.ground(x,z) and "paving"
end

function Beach.draw(g,cell,detail)
    Life.draw(g,cell,detail)
    if not near(cell) then return end
    local function inside(x,z) return within(cell,x,z) end
    local base = detail==3 and horizon or cell
    Boards.draw(Frame.new(g,base,origin,detail),inside)
    Props.draw(g,base,detail,inside)
end

function Beach.label(fonts,cell)
    if within(cell,Bar.x,Bar.z) then Bar.sign(fonts) end
end

function Beach.lights(renderer,cell,power)
    if power<=0 or not near(cell) then return end
    for _,l in ipairs(Props.lights) do
        if within(cell,l.x,l.z) then renderer:light(l.x,l.y,l.z,l.radius,0xffcf8f,l.power*power,true) end
    end
end

return Beach
