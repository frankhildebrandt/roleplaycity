local Buckets = require("engine.world.buckets")
local Plan = require("games.linden.klint.tides.plan")
local Site = require("games.linden.klint.tides.site")
local Solids = require("games.linden.klint.tides.solids")
local Decks = require("games.linden.klint.tides.decks")
local Festoon = require("games.linden.klint.tides.festoon")
local Stele = require("games.linden.klint.tides.stele")
local Planks = require("games.linden.klint.beach.planks")
local Pavement = require("games.linden.klint.lanes.height")
local Frame = require("games.linden.scenery.city.frame")
local fixtures = require("games.linden.placements.eigenheim.lighting")
local Tides = {}
local tile,half = 48,24
local world,horizon = {x=0,y=0,z=0,yaw=0},{x=0,z=0}
local frame = {x=Site.origin.x,y=0,z=Site.origin.z,yaw=Site.turn}
local walk = Planks.stations(Plan.walk)
local candles

local function within(cell,x,z)
    return x>=cell.x-half and x<cell.x+half and z>=cell.z-half and z<cell.z+half
end

-- Each deck belongs to the tile of its middle.
local function holds(cell,v)
    return within(cell,Site.point(0,v))
end

local function near(cell)
    return cell.x>540 and cell.x<756 and cell.z>12780 and cell.z<13068
end

function Tides.install(objects)
    local first = #objects.all+1
    require("games.linden.klint.tides.furnish")(objects)
    candles = fixtures(objects.all,first)
end

local solids = Buckets.new(tile)
local function add(box)
    local u = (box.w*math.abs(box.cos)+box.d*math.abs(box.sin))/2
    local v = (box.d*math.abs(box.cos)+box.w*math.abs(box.sin))/2
    solids:add(box,box.x+half-u,box.z+half-v,box.x+half+u,box.z+half+v)
end
for _,box in ipairs(Solids) do add(box) end
add({x=Stele.x,y=Stele.y,z=Stele.z,w=Stele.w,d=0.22,h=Stele.h,cos=-1,sin=0,volume=true})

function Tides.populate(cell)
    for _,box in ipairs(solids:at(cell.x+half,cell.z+half) or {}) do cell.solids[#cell.solids+1] = box end
    local a = Site.area
    if math.abs(cell.x-a.x)>=a.rx+half or math.abs(cell.z-a.z)>=a.rz+half then return end
    cell.venues = cell.venues or {}
    cell.venues[#cell.venues+1] = {target=Site,x=a.x,z=a.z,rx=a.rx,rz=a.rz}
end

-- The pavement keeps its edge on top of the first boards. Away from it the lift is zero, far above the decks at sea.
function Tides.ground(x,z)
    local y = Plan.height(x,z)
    if not y then return end
    local paving = Pavement.lift(x,z)
    return paving>0 and math.max(y,paving) or y
end

local function rim(deck,u,v)
    local distance = math.sqrt(u*u+(v-deck.v)^2)
    return distance>deck.r-Site.rim and distance<=deck.r
end

-- The stage, the dance floor and the rims of both decks are stone, everything else is boards.
function Tides.surface(x,z)
    if not Plan.height(x,z) then return end
    local u,v = Site.locate(x,z)
    local stage,floor = Site.stage,Site.floor
    local paved = u*u+(v-stage.v)^2<stage.r^2 or u*u+(v-Site.feast.v)^2<floor.r^2
        or rim(Site.vows,u,v) or rim(Site.feast,u,v)
    return paved and "paving" or "wood"
end

function Tides.draw(g,cell,detail)
    if not near(cell) then return end
    local base = detail==3 and horizon or cell
    Planks.line(Frame.new(g,base,world,detail),walk,Plan.half,function(x,z) return within(cell,x,z) end)
    if within(cell,Stele.x,Stele.z) then Stele.draw(Frame.new(g,base,Stele,detail)) end
    local k = Frame.new(g,base,frame,detail)
    if holds(cell,Site.vows.v) then Decks.vows(k) end
    if holds(cell,Site.feast.v) then
        Decks.feast(k)
        Festoon.draw(k)
    end
end

function Tides.label(fonts,cell)
    if within(cell,Stele.x,Stele.z) then Stele.sign(fonts) end
end

function Tides.lights(renderer,cell,power)
    if not near(cell) then return end
    if holds(cell,Site.feast.v) then candles(renderer) end
    if power<=0 then return end
    for _,l in ipairs(Festoon.lights) do
        if within(cell,l.x,l.z) then renderer:light(l.x,l.y,l.z,l.radius,l.color,l.power*power,true) end
    end
end

return Tides
