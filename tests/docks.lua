local Glimmer = require("games.linden.scenery.glimmer")
local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Stations = require("games.linden.island.stations")
local targets = require("games.linden.places.docks")
local Ground = require("games.linden.places.docks.ground")
local Yards = require("games.linden.places.docks.yards")
local Scenery = require("games.linden.places.docks.scenery")
local walk = require("tests.docks_walk")
local world = require("engine.world").new(Game.layout)

-- Check the approaches and grading margins as well as solid buildings against the reserved land.
local function clear(x1, z1, x2, z2)
    assert(z1 > 2640 and (x2 < 170 or x1 > 290 or z2 < 3370 or z1 > 3490))
    local function outside(p, w, d)
        assert(x2 < p.x-w or x1 > p.x+w or z2 < p.z-d or z1 > p.z+d, "Occupied " .. p.id)
    end
    for _, lot in ipairs(Atlas.plots) do outside(lot,lot.w/2,lot.d/2) end
    for _, station in ipairs(Stations.list) do outside(station,16,16) end
    for id, target in pairs(Atlas.targets) do
        if not Yards.sites[id] then outside(target,2,2) end
    end
end
Ground.pave(clear)
Ground.grade(function(x,z,w,d,y,blend)
    clear(x-w/2-blend,z-d/2-blend,x+w/2+blend,z+d/2+blend)
end,world.terrain.height)

local function visitors(target)
    local players = {}
    for id = 1, Game.capacity do
        local p = Game.spawn(id,"Gast")
        assert(Atlas.targets[target.id] == target)
        assert(Game.action(world,p,players,"travel:" .. target.id))
        assert(p.yaw == -target.yaw and p.state.floor == 0)
        assert(p.x and not world:blocked(p.x,p.z,Game.radius))
        local y, ground = world.terrain.sample(p.x,p.z)
        assert(ground == "town" and y > world.terrain.sea+1, "Bad arrival at " .. target.id)
        players[id] = p
    end
end

local function solids(site)
    for _, b in ipairs(site.boxes) do
        clear(b.x-b.w/2,b.z-b.d/2,b.x+b.w/2,b.z+b.d/2)
        assert(b.volume and b.w > 0 and b.d > 0 and b.h > 0)
        local y = world:height(b.x,b.z)
        if b.y < y+world.clearance then
            assert(b.y+b.h > y and world:blocked(b.x,b.z,Game.radius), "No collision at " .. site.id)
        end
        world.grid:visit(b.x-b.w/2,b.z-b.d/2,b.x+b.w/2,b.z+b.d/2,function(cell)
            for _, solid in ipairs(cell.solids) do if b == solid then return end end
            error("Missing collision in adjacent tile at " .. site.id)
        end)
    end
end

-- Count triangles in the three street meshes and in the distant terrain patch.
local signs = {zolltor=3, altewerft=2, kolben=8, glutkaje=2, nachlauf=2}
local function render(cell, site)
    local g, count, previous, top, labels, lights = {}, 0, math.huge, 0, 0, 0
    function g:box(x,y,z,w,h,d,color)
        assert(w > 0 and h > 0 and d > 0 and color)
        top, count = math.max(top,y+h/2), count+12
    end
    function g:triangle(x,y,z,u,v,w,a,b,c,color)
        assert(color)
        top, count = math.max(top,y,v,b), count+1
    end
    function g:tube(x,y,z,u,v,w,r,tip,n,color)
        assert(r > 0 and tip >= 0 and (x-u)^2+(y-v)^2+(z-w)^2 > 0 and n >= 3 and n <= 24 and color)
        top, count = math.max(top,y,v), count+n*(tip == 0 and 2 or 4)
    end
    function g:oval(x,y,z,w,h,d,n,color)
        assert(w > 0 and h > 0 and d > 0 and color)
        count = count+2*n*(math.floor(n/2)-1)
    end
    for detail = 0, 3 do
        count, top = 0, -math.huge
        if detail == 3 then Scenery.horizon(g,{x=cell.x-24,z=cell.z-24,size=48,lamps=Glimmer.new()})
        else Scenery.tile(g,cell,detail) end
        assert(top-site.y > 7 and count > 0 and count < previous and count < 9000, site.id)
        previous = count
    end
    function g:sign(text) assert(#text > 0) labels = labels+1 end
    function g:light(x,y,z,r,color,power)
        assert(r > 0 and color and power > 0)
        lights = lights+1
    end
    Scenery.label({bold=g},cell)
    require("games.linden.scenery").lights(g, {{cell = cell}}, {lamps = 1})
    assert(labels == signs[site.id] and lights >= 2, site.id)
end

local seen = {}
assert(#targets == 5)
for _, target in ipairs(targets) do
    assert(target.id:match("^[a-z]+$") and not seen[target.id] and target.name and target.description)
    seen[target.id] = true
    local site = Yards.sites[target.id]
    local cell = world.grid:at(site.x,site.z)
    assert(cell.dock == site and #site.seats >= 4 and math.abs(target.yaw) <= math.pi)
    assert(Game.location(world, site) == target.name)
    visitors(target)
    solids(site)
    render(cell,site)
    walk(world,site)
end
require("tests.docks_truck").check(world,Yards.sites)
