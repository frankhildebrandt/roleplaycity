package.path = "./?.lua;./?/init.lua;" .. package.path

local Objects = require("engine.world.objects")
local World = require("engine.world")
local Game = require("games.linden")
local Demo = require("games.autohaus")
local Placement = require("games.linden.workshop.placement")
local assemble = require("games.linden.placements.autohaus")
local rooms = require("tests.autohaus_raeume")
local samples = require("tests.autohaus_ablagen")

local function close(a, b)
    return math.abs(a - b) < 0.0001
end

local function visit(world, site)
    local function point(x, z, y)
        local u, v = site.x + x * site.c + z * site.s, site.z - x * site.s + z * site.c
        return {x = u, y = world:height(u, v) + (y or 0), z = v}
    end

    local function walk(path)
        local p = point(unpack(path[1]))
        assert(not world:blocked(p.x, p.z, Game.radius))
        for i = 2, #path do
            local to = point(unpack(path[i]))
            world:move(p, to.x - p.x, to.z - p.z, Game.radius)
            assert(close(p.x, to.x) and close(p.z, to.z), "Blocked approach to " .. table.concat(path[i], ", "))
        end
        return p
    end

    samples(world, point)

    -- Approach either side of the door, circle the second table and leave through the delivery bay.
    for _, x in ipairs({-1.17, 0, 1.17}) do walk({{x, 6}, {x, -10.66}, {x, 4}}) end
    walk({{0, 4}, {0, -1}, {-9.92, -1}, {-9.92, -8.36}, {0, -8.36}, {0, 4}})
    walk({{0, 4}, {0, -9.65}, {10.64, -9.65}, {10.64, -11.5}, {16, -11.5}})
    walk({{15, -13.27}, {10.52, -13.27}, {3, -13.27}, {3, -9.76}, {0, -9.76}, {0, 4}})
    for _, xy in ipairs({{1.85, 0}, {-7, 0}, {8, 0}, {11.83, -5}, {0, -16}, {-11.84, -8},
                         {-6.65, -4.13}, {0, -11.85}, {6.65, -4.13}, {-8.52, -15.25}}) do
        local p = point(unpack(xy))
        assert(world:blocked(p.x, p.z, Game.radius), "Missing collision at " .. table.concat(xy, ", "))
    end
    for _, xy in ipairs({{0, -3}, {-3.51, -2.8}, {-2.95, -9}, {2.95, -9}, {10.33, -11.5}}) do
        local p = point(unpack(xy))
        assert(not world:blocked(p.x, p.z, Game.radius), "Blocked by decoration")
    end
    assert(world:trace(point(0, 3, 2.08), point(0, -2, 2.08)) == 1)
    assert(world:trace(point(0, 3, 3.1), point(0, -2, 3.1)) < 1)
    assert(world:trace(point(-7, 2, 1.6), point(-7, -1, 1.6)) == 1)
    assert(world:trace(point(-7, 2, .3), point(-7, -1, .3)) < 1)
    assert(world:trace(point(14, -11.5, 3.17), point(10, -11.5, 3.17)) == 1)
    assert(world:trace(point(14, -11.5, 3.7), point(10, -11.5, 3.7)) < 1)

    local function sit(x, z, angle, path, offset)
        local p = walk(path)
        local a, b = Game.spawn(1, "Mira"), Game.spawn(2, "Frank")
        a.x, a.z, b.x, b.z = p.x, p.z, p.x, p.z
        local players, yaw = {a, b}, math.rad(angle)
        offset = offset or 0.0725
        local target = point(x + offset * math.sin(yaw), z + offset * math.cos(yaw))
        assert(Game.interaction(world, a, players) == "sit")
        assert(Game.action(world, a, players, "use") and a.state.sitting)
        assert(close(a.x, target.x) and close(a.z, target.z))
        if world.objects == Game.layout.objects then assert(Game.location(world, a) == "Autohaus") end
        assert(close(math.cos(a.yaw - site.yaw - yaw), -1), "Facing away from table")
        assert(not Game.action(world, b, players, "use"), "Seat claimed twice")
        Game.step(world, a, {x = 1, z = 0}, 1)
        assert(close(a.x, target.x) and close(a.z, target.z))
        b.x = b.x + 2
        assert(Game.action(world, a, players, "use") and not a.state.sitting)
        assert(a.x == p.x and a.z == p.z and not world:blocked(a.x, a.z, Game.radius))
    end

    for _, t in ipairs({{6.65, -4.13}, {-6.65, -4.13}, {-6.65, -10.54}}) do
        local x, z = unpack(t)
        for _, s in ipairs({-1, 1}) do
            sit(x + s, z, -90 * s, {{0, 4}, {0, z + 1}, {x + s, z + 1}})
        end
        local aisle = x > 0 and 4 or -4
        sit(x, z - 1, 0, {{0, 4}, {0, z + 1}, {aisle, z + 1}, {aisle, z - 2}, {x, z - 2}})
    end
    sit(-0.91, -13, 0, {{0, 4}, {0, -9.8}, {-2.8, -9.8}, {-2.8, -14}, {-0.91, -14}})
    rooms(world, point, walk, sit)
end

local function sandbox(objects)
    return World.new({
        size = objects.size, extent = 5, clearance = Game.layout.clearance, objects = objects,
        generate = function(cell)
            cell.seats = {}
            objects:populate(cell)
        end,
    })
end

local function checkSite(world, site)
    visit(world, site)
    for _, item in ipairs(world.objects.all) do
        if math.abs(item.x - site.x) <= 21 and math.abs(item.z - site.z) <= 22 then
            assert(close(world:height(item.x, item.z), world:height(site.x, site.z)), "Uneven site")
            local reason = Placement.check(world, item, item)
            assert(not reason, item.shape.id .. " " .. tostring(reason))
        end
    end
end

local island = World.new(Game.layout)
checkSite(island, island.objects:group(require("games.linden.island.atlas").targets.autohaus.origin))
local demo = World.new(Demo.layout)
checkSite(demo, Demo.site)
for id = 1, 2 do
    local p = Demo.spawn(id, "Test")
    demo:move(p, 0, -18, Game.radius)
    assert(close(p.z, Demo.site.z - 5), "Spawn does not face the entrance")
end
assert(Demo.layout.objects.library.autohaus_halle ~= Game.layout.objects.library.autohaus_halle)
assert(Game.layout.objects:clear(Demo.site.x, Demo.site.z, 1), "Demo occupied a regular building plot")

-- Exercise both sides of the world cell boundaries, then place another copy in the same world.
for yaw = 0, 359 do
    local objects = Objects.new(48, function() return 0 end)
    objects:define("autohaus_sessel", {})
    local first = assemble(objects, {x = 24, z = 24, yaw = yaw})
    if yaw == 37 then
        local count = #objects.all
        local second = assemble(objects, {x = -46, z = -64, yaw = -90})
        assert(#objects.all == 2 * count)
        for i = 1, count do
            local shape = objects.all[i].shape
            assert(shape == objects.all[i + count].shape and shape == objects.library[shape.id])
            assert(#shape.levels == 3 and not shape.blocks)
        end
        assert(#objects.slidingDoors == 4)
        local world = sandbox(objects)
        world.open[objects.slidingDoors[1].id] = true
        visit(world, second)
        assert(world.open[objects.slidingDoors[1].id], "One copy closed the other's door")
    end
    visit(sandbox(objects), first)
end
print("PASS Autohaus · Osttor, Demo, 360 Drehwinkel, zwei Kopien, Muster, Auftragsmappe, beide Schiebetüren und zehn Sitze")
