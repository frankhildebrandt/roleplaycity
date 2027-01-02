local Game = require("games.linden")
local Alleys = require("games.linden.island.alleys")
local Lanes = require("games.linden.island.lanes")
local Surface = require("games.linden.island.streets.surface")
local Stations = require("games.linden.island.stations")
local Rain = require("games.linden.scenery.rain")
local Placement = require("games.linden.workshop.placement")

-- Include the eaves and projecting sign. Test the occupied plot against all neighbouring systems.
local function clear(world, site)
    local function separate(other, rx, rz)
        assert(math.abs(site.x-other.x) > site.rx+rx or math.abs(site.z-other.z) > site.rz+rz,
            ("Overlap at %.2f / %.2f"):format(other.x, other.z))
    end
    for _, v in ipairs(world.objects.venues) do
        if v ~= site then separate(v, v.rx, v.rz) end
    end
    for _, b in ipairs(require("games.linden.island.buildings")) do separate(b, b.w/2, b.d/2) end
    for _, g in ipairs(require("games.linden.island.gardens").sites) do
        separate(g.plot, g.plot.w/2, g.plot.d/2)
    end
    require("games.linden.scenery.city.plan")(function(_, x, z) separate({x = x, z = z}, 1, 1) end)
    for _, p in ipairs(require("games.linden.vehicles.parking")) do separate(p, 3, 3) end
    assert(#Stations.list == 7)
    for _, s in ipairs(Stations.list) do separate(s, 25, 25) end
end

local function assets(world, site)
    local used, lights = {}, 0
    local shelter = {waescherei_waschmaschine_en=true,waescherei_trockner_en=true,waescherei_wagen=true}
    for _, item in ipairs(world.objects.all) do
        if math.abs(item.cx-site.x) < site.rx and math.abs(item.cz-site.z) < site.rz then
            local problem = Placement.check(world, item, item)
            assert(not problem, item.shape.id .. " " .. tostring(problem))
        end
        if item.shape.id:match("^waescherei_") and item.z>10000 then
            assert(item.fixed and shelter[item.shape.id] and math.abs(item.x+239)<4 and math.abs(item.z-11743)<2)
            shelter[item.shape.id] = nil
        elseif item.shape.id:match("^waescherei_") then
            assert(math.abs(item.x-site.x) < site.rx and math.abs(item.z-site.z) < site.rz)
            used[item.shape.id] = (used[item.shape.id] or 0) + 1
        end
    end
    local count = 0
    for id in pairs(used) do
        local lod = world.objects.library[id].levels
        assert(#lod == 3 and lod[1].triangles > lod[2].triangles and lod[2].triangles > lod[3].triangles, id)
        for _, level in ipairs(lod) do assert(level.batches <= 3 and level.triangles > 0, id) end
        count = count + 1
    end
    assert(not next(shelter))
    assert(count == 36 and used.waescherei_tuer == 5 and used.waescherei_trockner == 3)
    assert(used.waescherei_waschmaschine == 2 and used.waescherei_beladung == 1)
    assert(used.waescherei_wagen == 2 and used.waescherei_ladung == 2)
    assert(used.waescherei_paket == 2)
    for _, name in ipairs({"fundsocke", "buegeltuch", "kleiderbuegel", "waschpulver",
                           "pulverspur", "fleckbuerste", "kantenblech"}) do
        local id = "waescherei_" .. name
        local shape = world.objects.library[id]
        assert(used[id] == 1 and #shape.colliders == 0, id)
        for _, level in ipairs(shape.levels) do assert(level.batches == 1, id) end
    end
    site.lights({light = function(_, x, y, z, radius, colour, power)
        assert(math.abs(x-site.x) < site.rx and math.abs(z-site.z) < site.rz)
        assert(y > world:height(x, z) and radius > 0 and colour and power > 0)
        lights = lights + 1
    end})
    assert(lights == 11)
end

-- Sample both edges of an accessible path from the existing dropped kerb to the brass sill.
local function paving(world, origin)
    local gap, road = Lanes.nearest(origin.x, origin.z)
    assert(road.road.name == "Osttor" and gap > 0 and origin.yaw == 180)
    assert(require("tests.alley_walk")(world, Game.radius)(origin.x, origin.z-.52))
    for _, x in ipairs({origin.x-.75, origin.x, origin.x+.75}) do
        assert(Surface.lift(x, 15.6) <= .02)
        for i = 120, 230 do
            local z = i/10
            assert(Lanes.nearest(x, z) <= 0 or Surface.lift(x, z) > 0 or Alleys.near(x, z),
                "Unpaved gap at " .. z)
            if z < origin.z-.5 then
                assert(not (world:blocked(x,z,Game.radius) or world.vehicles:blocked(x,z,Game.radius)))
            end
        end
    end
    for i = -72, 72 do assert(Alleys.near(origin.x + i/10, origin.z-1.84)) end
end

return function(world, target)
    local o = target.origin
    assert(o.x == 244 and o.z == 23 and target.x == o.x and target.z == o.z-target.distance)
    local site
    for _, v in ipairs(world.objects.venues) do
        if v.target == target then site = v end
    end
    clear(world, assert(site))
    assets(world, site)
    paving(world, o)
    for i = -7, 7 do
        for j = 1, 11 do
            local x, z = o.x+i, o.z+j
            assert(not Alleys.near(x, z), "An existing path runs through the laundry")
            assert(Rain.surface(world, x, z) >= world:height(x, z)+3.5, "Exposed interior")
        end
    end
    for _, x in ipairs({o.x-4, o.x, o.x+4}) do
        assert(Rain.surface(world, x, o.z-1.1) > world:height(x, o.z)+2.5, "Exposed porch")
        assert(Rain.surface(world, x, o.z-2.2) == world:height(x, o.z-2.2), "Covered walk")
    end
end
