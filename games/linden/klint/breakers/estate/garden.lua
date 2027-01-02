local Frame = require("games.linden.scenery.city.frame")
local Site = require("games.linden.klint.breakers.estate.site")
local Paving = require("games.linden.klint.breakers.estate.paving")
local Pool = require("games.linden.klint.breakers.estate.pool")
local Beds = require("games.linden.klint.breakers.estate.beds")
local Lounge = require("games.linden.klint.breakers.estate.lounge")
local furnish = require("games.linden.klint.breakers.estate.furnish")
local fixtures = require("games.linden.placements.eigenheim.lighting")
local Garden = {}
local x0,z0 = Site.point(0,0)
local origin = {x=x0,y=0,z=z0,yaw=0}
local horizon = {x=0,z=0}
local lamps

local function inside(u,v)
    local g = Site.garden
    return math.abs(u-g.u)<=g.w/2 and math.abs(v-g.v)<=g.d/2
end

-- House and garden lie within one 48 m tile.
local function owns(cell)
    return math.abs(cell.x-x0)<24 and math.abs(cell.z-z0)<24
end

function Garden.install(objects)
    local first = #objects.all+1
    furnish(objects)
    lamps = fixtures(objects.all,first)
end

function Garden.populate(cell)
    if not owns(cell) then return end
    cell.estate = true
    local function put(u,v,w,d,y,h)
        cell.solids[#cell.solids+1] = {x=x0+u,y=y,z=z0+v,w=w,h=h,d=d,volume=true}
    end
    Pool.solids(put)
    Beds.solids(put)
end

function Garden.draw(g,cell,detail)
    if not cell.estate then return end
    local k = Frame.new(g,detail==3 and horizon or cell,origin,detail)
    Paving.draw(k)
    Pool.draw(k)
    Beds.draw(k)
end

-- The lamps under the water line and in the lounge join the fixtures of the garden.
function Garden.lights(renderer,cell)
    if not cell.estate then return end
    lamps(renderer)
    local p = Site.pool
    for i=1,3 do
        renderer:light(x0+p.u1+(p.u2-p.u1)*(i-0.5)/3,0.5,z0+(p.v1+p.v2)/2,3.6,0x6fe3ee,0.5,false)
    end
    local site = Site.lounge
    local c,s = math.cos(math.rad(site.yaw)),math.sin(math.rad(site.yaw))
    for _,l in ipairs(Lounge.lights) do
        renderer:light(x0+site.u+l[1]*c+l[3]*s,l[2],z0+site.v-l[1]*s+l[3]*c,l[4],l[5],l[6],l[7])
    end
end

function Garden.ground(x,z)
    local u,v = Site.locate(x,z)
    if not inside(u,v) then return end
    return Pool.height(u,v) or Paving.height(u,v)
end

-- Every step down into the pool lies under water.
function Garden.surface(x,z)
    local u,v = Site.locate(x,z)
    if not inside(u,v) then return end
    return Pool.height(u,v) and "wet" or Paving.surface(u,v)
end

return Garden
