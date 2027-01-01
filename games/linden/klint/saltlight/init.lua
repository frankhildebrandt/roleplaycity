local Site = require("games.linden.klint.saltlight.site")
local Plan = require("games.linden.klint.saltlight.plan")
local Build = require("games.linden.klint.saltlight.build")
local Trail = require("games.linden.klint.saltlight.trail")
local Brand = require("games.linden.klint.saltlight.brand")
local Roof = require("games.linden.klint.saltlight.roof")
local Planks = require("games.linden.klint.beach.planks")
local Pavement = require("games.linden.klint.lanes.height")
local Frame = require("games.linden.scenery.city.frame")
local fixtures = require("games.linden.placements.eigenheim.lighting")
local Saltlight = {}
local half,o = 24,Site.origin
local world,horizon = {x=0,y=0,z=0,yaw=0},{x=0,z=0}
local boards = Planks.stations(Trail.points)
local candles

local club = Build.new(o.x,o.y,o.z,o.yaw)
for _,name in ipairs({"court","portal","house","counter","deck","basins","roof","cabanas","stage","garden"}) do
    require("games.linden.klint.saltlight."..name).build(club)
end
local p = Site.parking
local lot = Build.new(p.x,p.y,p.z,p.yaw)
require("games.linden.klint.saltlight.parking").build(lot)

local function within(cell,x,z)
    return x>=cell.x-half and x<cell.x+half and z>=cell.z-half and z<cell.z+half
end

local function near(cell)
    return cell.x>1120 and cell.x<1300 and cell.z>12640 and cell.z<12820
end

function Saltlight.install(objects)
    local first = #objects.all+1
    require("games.linden.klint.saltlight.furnish")(objects)
    candles = fixtures(objects.all,first)
end

function Saltlight.populate(cell)
    if not near(cell) then return end
    club:populate(cell)
    lot:populate(cell)
    local a = Site.area
    cell.venues = cell.venues or {}
    cell.venues[#cell.venues+1] = {target=Site,x=a.x,z=a.z,rx=a.rx,rz=a.rz}
end

-- The pavement keeps its dropped edge where a drive crosses it.
function Saltlight.ground(x,z)
    if not Site.near(x,z) then return end
    local y,_,crossing = Plan.surface(x,z)
    local lift = crossing and Pavement.lift(x,z) or 0
    return lift>0 and lift or y
end

function Saltlight.surface(x,z)
    if not Site.near(x,z) then return end
    local _,kind = Plan.surface(x,z)
    return kind
end

function Saltlight.height(level,x,z)
    if level==1 and Site.near(x,z) then return Plan.roof(Site.locate(x,z)) end
end

-- Guests change the storey on the landing beside the roof terrace.
function Saltlight.advance(player)
    if not Site.near(player.x,player.z) then return end
    local u,v = Site.locate(player.x,player.z)
    if Plan.roof(u,v) and Plan.flight(u,v) then
        player.state.floor = 1
    elseif player.state.floor==1 and not Plan.roof(u,v) then
        player.state.floor = 0
    end
    return true
end

function Saltlight.storey(cell,level)
    if level==1 and near(cell) then Roof.seats(cell) end
end

function Saltlight.draw(g,cell,detail)
    if not near(cell) then return end
    club:render(g,cell,detail)
    lot:render(g,cell,detail)
    local base = detail==3 and horizon or cell
    Planks.line(Frame.new(g,base,world,detail),boards,Trail.half,function(x,z) return within(cell,x,z) end)
end

function Saltlight.label(fonts,cell)
    Brand.label(fonts,function(x,z) return within(cell,x,z) end)
end

function Saltlight.lights(renderer,cell,power)
    if not near(cell) then return end
    if within(cell,o.x,o.z) then candles(renderer) end
    club:shine(renderer,cell,power)
    lot:shine(renderer,cell,power)
end

return Saltlight
