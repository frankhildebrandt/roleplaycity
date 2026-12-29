local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local Stations = require("games.linden.island.stations")
local Visit = require("tests.cape_visit")

local function reserved(x, z, pad)
    for _, lot in ipairs(Atlas.plots) do
        assert(math.abs(x-lot.x) > lot.w/2+pad or math.abs(z-lot.z) > lot.d/2+pad, lot.id)
    end
    for _, station in ipairs(Stations.list) do
        assert((x-station.x)^2+(z-station.z)^2 > (pad+20)^2, station.name)
    end
end

local function trail(name)
    for _, road in ipairs(Atlas.roads) do
        if road.name == name and road.kind == "trail" then return road end
    end
    error("Missing trail " .. name)
end

-- Walk off the graded road, then check slope and cover along every curved segment.
return function(world, site, plan)
    local road = trail(plan.trail)
    local start = road.points[1]
    local gap, lane, t = Lanes.nearest(start.x,start.z,true)
    assert(gap >= 0 and gap < road.width/2)
    local player = Game.spawn(1,"Wanderer")
    player.x, player.z = lane.x + t*lane.tx, lane.z + t*lane.tz
    for _, point in ipairs(road.points) do
        local x, z = player.x, player.z
        local dx, dz = point.x-x, point.z-z
        local distance = math.sqrt(dx*dx+dz*dz)
        local steps, previous = math.ceil(distance*3), world:height(x,z)
        reserved(point.x,point.z,road.width/2)
        for i = 1, steps do
            local u, v = x+dx*i/steps, z+dz*i/steps
            local height = world:height(u,v)
            assert(height > Game.layout.terrain.sea and math.abs(height-previous)*steps < 0.15*distance, road.name)
            assert(not world.grid:at(u,v).nature.clear(u,v,0.55), road.name)
            previous = height
        end
        world:move(player,dx,dz,Game.radius)
        assert(math.abs(player.x-point.x)+math.abs(player.z-point.z) < 0.001, road.name)
    end
    assert(math.abs(player.x-site.x) < 0.001 and math.abs(player.z-site.z-10*site.facing) < 0.001)
    reserved(site.x,site.z,48)
    Visit.walk(world,site,player,0,0)
end
