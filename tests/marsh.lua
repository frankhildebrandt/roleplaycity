local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Objects = require("engine.world.objects")
local Stations = require("games.linden.island.stations")
local routes = require("tests.marsh_routes")
local seats = require("tests.marsh_seats")
local targets = require("games.linden.places.marsh")
local world = require("engine.world").new(Game.layout)
local expected = {windhuf = 8, renette = 6, farbenrain = 6, luettentanz = 12, klinkensiel = 6}
local waterside = {marsch_steg = 1, marsch_sieltor = 2, marsch_kaimauer = 10, marsch_pegel = 2}
local placed = {}
local totalSeats, lights, models = 0, 0, 0
Game.prepare(world)
Game.updateDoors(world, {}, 0, Game.radius)

-- Travel through the public map before checking the local paths.
local function visitors(target)
    local players = {}
    for id = 1, Game.capacity do
        local p = Game.spawn(id, "Mira")
        assert(Atlas.targets[target.id] == target)
        assert(Game.action(world, p, players, "travel:" .. target.id))
        assert(p.yaw == -target.yaw)
        assert(p.x and not world:blocked(p.x, p.z, Game.radius), target.name)
        local y, biome, shore = Terrain.sample(p.x, p.z)
        assert(y > Terrain.sea and shore > 0)
        if id <= 16 then
            assert(biome == "town" and Lanes.nearest(p.x, p.z) > Game.radius)
            assert(Game.location(world, p) == target.name)
        end
        for _, other in ipairs(players) do
            assert((p.x-other.x)^2 + (p.z-other.z)^2 > (2*Game.radius)^2)
        end
        players[id] = p
    end
end

-- Include roofs, free-standing signs and quay ends in the footprint, even across cell edges.
local function footprint(site)
    assert(site.x-site.rx >= -2000 and site.x+site.rx <= 1550 and site.z-site.rz >= 1060 and site.z+site.rz <= 2550)
    for _, list in ipairs({Atlas.targets, Stations.list, require("games.linden.island.buildings")}) do
        for _, other in pairs(list) do
            assert(other.id == site.target.id or math.abs(site.x-other.x) > site.rx+(other.w or 32)/2
                or math.abs(site.z-other.z) > site.rz+(other.d or 32)/2, site.target.id)
        end
    end
    for _, obj in ipairs(world.objects.all) do
        if math.abs(obj.cx-site.x) <= site.rx and math.abs(obj.cz-site.z) <= site.rz then
            local box = Objects.volume(obj, obj.shape.bounds)
            local id = obj.shape.id
            placed[id] = (placed[id] or 0) + 1
            if waterside[id] then
                assert(obj.scale == 1 and math.abs(obj.y-1.55-Terrain.sea) < .00001, id .. " waterline")
            elseif id == "marsch_box" then
                assert(math.abs(obj.y-world:height(obj.x, obj.z)-.024) < .001, "Stall floor")
            end
            assert(obj.fixed and not obj.index and math.abs(box.x-site.x)+box.rx <= site.rx
                and math.abs(box.z-site.z)+box.rz <= site.rz, obj.shape.id)
            assert(Lanes.nearest(box.x, box.z) > math.max(box.rx, box.rz)+Game.radius, obj.shape.id)
        end
    end
end

local function checkSite(site, target)
    assert(site.target == target and target.id:match("^[a-z]+$") and expected[target.id])
    assert(target.name ~= "" and target.description ~= "" and math.abs(target.yaw) <= math.pi)
    footprint(site)
    local before = lights
    site.lights({light = function(_, x, y, z, radius, colour, power)
        assert(math.abs(x-site.x) <= site.rx and math.abs(z-site.z) <= site.rz)
        assert(y > world:height(x, z) and radius > 0 and colour and power > 0)
        lights = lights+1
    end})
    assert(lights > before)
    visitors(target)
    local player = Game.spawn(1, "Mira")
    routes(world, target, player)
    local n = seats(world, site, player)
    assert(n == expected[target.id], target.id .. " seats " .. n)
    totalSeats, expected[target.id] = totalSeats+n, nil
end

-- Follow the entire trail from Salzwiesen, then verify water on both sides of the dry sill.
local function sluice()
    local player = Game.spawn(1, "Mira")
    for _, road in ipairs(Atlas.roads) do
        if road.name == "Sielpfad" then
            player.x, player.z = road.points[1].x, road.points[1].z
            local gap, segment = Lanes.nearest(player.x, player.z, true)
            assert(gap < 0 and segment.road.name == "Salzwiesen")
            for _, p in ipairs(road.points) do
                world:move(player, p.x-player.x, p.z-player.z, Game.radius)
                assert(math.abs(player.x-p.x)+math.abs(player.z-p.z) < .001, road.name)
            end
        end
    end
    assert(math.abs(player.x-1514)+math.abs(player.z-2504) < .001)
    for _, x in ipairs({1460, 1510, 1519, 1529, 1539, 1550}) do
        local y, biome = Terrain.sample(x, 2536)
        assert(y < Terrain.sea and biome == "sea" and Terrain.blocked(x, 2536))
    end
    for z = 2527, 2545, .25 do
        assert(math.abs(world:height(1524, z)-Terrain.sea-1.55) < .001)
    end
end

assert(#targets == 5)
for index, site in ipairs(require("tests.place_sites")(world, targets)) do checkSite(site, targets[index]) end
for id, shape in pairs(world.objects.library) do
    if id:match("^marsch_") then
        assert(placed[id], id)
        local lod = shape.levels
        assert(#lod == 3 and lod[1].triangles > lod[2].triangles and lod[2].triangles > lod[3].triangles, id)
        for _, level in ipairs(lod) do assert(level.triangles > 0 and level.batches <= 4, id) end
        models = models+1
    end
end
assert(models == 40)
assert(placed.marsch_box == 5)
for id, count in pairs(waterside) do assert(placed[id] == count, id) end
sluice()
print(("Checked %d marsh arrivals, %d seats, %d lamps and %d models"):format(
    #targets*Game.capacity, totalSeats, lights, models))
