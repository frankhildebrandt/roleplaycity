if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end

local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Stations = require("games.linden.island.stations")
local Parts = require("games.linden.island.station_parts")
local Lanes = require("games.linden.island.lanes")
local Forecourts = require("games.linden.island.forecourts")
local Collision = require("games.linden.vehicles.collision")
local models = require("games.linden.vehicles.catalog")
local world = require("engine.world").new(Game.layout)
local fleet = require("games.linden.vehicles").new(world)
local abs = math.abs

local function checkBay(site, kind)
    local bay = site.bays[kind]
    local closest, distance = Stations.closest(bay.x, bay.z)
    assert(closest == site and distance == bay.offset and Lanes.nearest(bay.x, bay.z) > 10)
    for _, spec in ipairs(models) do
        local car = {spec = spec, x = bay.x, z = bay.z, speed = 0}
        for side = 0, 1 do
            car.yaw = site.yaw + side*math.pi
            local place, lane = Stations.nearest(car)
            assert(place == site and lane == kind)
            assert(not Collision.blocked(fleet, car, car.x, site.y, car.z, car.yaw), site.id)
            car.x, car.z = Stations.point(site, bay.offset+Stations.halfWidth-spec.halfWidth,
                Stations.halfLength-spec.halfLength)
            assert(Stations.nearest(car) == site, site.id)
            car.x, car.z = bay.x, bay.z
        end
        car.speed = -0.01
        assert(not Stations.nearest(car))
        car.speed = 0
        car.x, car.z = Stations.point(site, bay.offset+Stations.halfWidth-spec.halfWidth+0.01, 0)
        assert(not Stations.nearest(car))
        car.x, car.z = Stations.point(site, bay.offset, Stations.halfLength-spec.halfLength+0.01)
        assert(not Stations.nearest(car))
    end
    local bus = {x = bay.x, z = bay.z, spec = models[9], yaw = bay.yaw+math.pi/2}
    assert(not Stations.nearest(bus))
end

-- Check both sides of any tile seam through the posts, dispensers and overhead roof.
local function checkParts(site)
    assert(world.grid:at(site.x, site.z).station == site)
    for _, p in ipairs(Parts) do
        local x, z = Stations.point(site, p.x, p.z)
        if p.y < Parts.clearance then assert(not Stations.nearest({x = x, z = z})) end
        assert(Lanes.nearest(x, z) > 3 and abs(world:height(x, z)-site.y) < 0.001)
        for dx = -1, 1, 2 do
            for dz = -1, 1, 2 do
                local u, v = Stations.point(site, p.x+dx*p.w*0.49, p.z+dz*p.d*0.49)
                local hit = false
                for _, solid in ipairs(world.grid:at(u, v).solids) do
                    if solid.station == site and solid.kind == p.kind and solid.x == x and solid.z == z then
                        hit = true
                    end
                end
                assert(hit, site.id .. " " .. p.kind)
            end
        end
    end
    for _, kind in ipairs(Stations.lanes) do
        local bay = site.bays[kind]
        assert(not world:blocked(bay.x, bay.z, Game.radius))
        local from = {x = bay.x, y = site.y+1, z = bay.z}
        assert(world:trace(from, {x = bay.x, y = site.y+7, z = bay.z}, 0) < 1)
        local x, z = Stations.point(site, bay.offset-3, 0)
        assert(world:blocked(x, z, Game.radius))
    end
end

-- Check the whole paved mesh, including the two mirrored approaches at the pass.
local function checkGround(site)
    local function height(x, z) return world:height(Stations.point(site, x, z)) end
    for x = -18, 20, 2 do
        for z = -42, 42, 2 do
            local y = height(x, z)
            if x >= -4 and abs(z) <= 8 then assert(abs(y-site.y) < 0.001, site.id) end
            if Forecourts.verge(Stations.point(site,x,z)) <= 0 then
                assert(abs(height(x+2, z)-y) < 0.21 and abs(height(x, z+2)-y) < 0.21, site.id)
            end
        end
    end
    for _, z in ipairs({-28, 0, 28}) do
        local u, v = Stations.point(site, -18, z)
        assert(Lanes.nearest(u, v) < 0 and not Stations.nearest({x = u, z = v}))
    end
    world:solids(site.x-44, site.z-44, site.x+44, site.z+44, function(box)
        assert(box.station == site or not Forecourts.paved(box.x, box.z, 0), site.id)
    end)
end

assert(Atlas.stations == Stations.list and #Stations.list == 7)
assert(Stations.prices.petrol == 175 and Stations.prices.diesel == 161 and Stations.prices.electric == 49)
local ids = {}
for _, site in ipairs(Stations.list) do
    assert(not ids[site.id] and not Atlas.targets[site.id])
    ids[site.id] = true
    checkGround(site)
    checkParts(site)
    for _, kind in ipairs(Stations.lanes) do checkBay(site, kind) end
end
for _, target in pairs(Atlas.targets) do
    assert(not Forecourts.paved(target.x, target.z, Game.radius), target.name)
end
for _, car in ipairs(fleet.list) do
    assert(not Forecourts.paved(car.x, car.z, car.spec.extent))
    assert(not Stations.nearest(car) and not Collision.blocked(fleet, car, car.x, car.y, car.z, car.yaw), "Car " .. car.id)
end
require("tests.stations_drive")(world)
require("tests.stations_models")
