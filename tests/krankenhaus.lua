-- Run from the project root with luajit tests/krankenhaus.lua.
package.path = "./?.lua;./?/init.lua"

local Game = require("games.linden")
local World = require("engine.world")
local Objects = require("engine.world.objects")
local clinic = require("games.linden.placements.krankenhaus")
local radius = Game.radius

local function close(a, b)
    return math.abs(a - b) < 0.0001
end

local function localPoint(site, x, z)
    local c, s = math.cos(site.yaw), math.sin(site.yaw)
    return {x = site.x + x * c + z * s, z = site.z - x * s + z * c}
end

local function routes(world, site)
    local function point(x, z, y)
        local p = localPoint(site, x, z)
        p.y = world:height(p.x, p.z) + (y or 1.65)
        return p
    end
    local function walk(path)
        local player = point(unpack(path[1]))
        assert(not world:blocked(player.x, player.z, radius))
        for _, step in ipairs(path) do
            local dest = point(unpack(step))
            world:move(player, dest.x - player.x, dest.z - player.z, radius)
            assert(close(player.x, dest.x) and close(player.z, dest.z), "Blocked approach to " .. table.concat(step, ", "))
        end
    end
    walk({{0, 6}, {0, -2}, {-4.02, -2}, {-4.02, -7.7}, {-4.43, -8.13}, {-4.02, -7.7}, {-4.02, -2}})
    walk({{16.78, -3.12}, {4.02, -3.12}, {4.02, -7.2}, {3.43, -8.4}, {3.43, -10.21}})
    walk({{0, 5}, {0, -2}, {4.02, -2}, {4.02, -8.3}, {5.4, -8.3}, {5.4, -10.21}})
    walk({{-4.02, -2}, {-4.02, -3.85}, {-6.79, -3.85}, {-6.79, -1.42}})
    walk({{4.02, -2}, {4.02, -4.37}, {-0.69, -4.37}, {3.95, -4.37}, {3.95, -3.12}, {16.78, -3.12}})
    for _, spot in ipairs({{2.95, 2.87}, {4.12, 2.85}, {0, -3.4}, {6, 0}, {-8.66, -4}, {8.66, -6.3},
                           {0, -9}, {4.4, -12.2}, {-4.87, -9.78}, {-3.35, -9.29}, {4.43, -10.55},
                           {2.3, -10.57}, {6.56, -10.57}, {-7.84, -2.28}, {-5.73, -10.81},
                           {14.26, -5.3}, {11.6, -7.27}, {11.6, 1.03}, {12.09, -6.1}, {9.52, -6},
                           {10.22, .544}, {13.61, .16}, {10.73, 1.79}}) do
        local p = point(unpack(spot))
        assert(world:blocked(p.x, p.z, radius), "Missing collision at " .. table.concat(spot, ", "))
    end
    for _, gap in ipairs({{0, 0, 1, 0}, {-4.02, -6.1, 1, 0}, {4.02, -6.1, 1, 0},
                          {8.66, -3.12, 0, 1}, {14.26, -3.12, 0, 1}}) do
        local x, z, u, v = unpack(gap)
        for i = -5, 5 do
            local p = point(x + .1 * i * u, z + .1 * i * v)
            assert(not world:blocked(p.x, p.z, radius))
        end
        local function through(y)
            return world:trace(point(x - v, z - u, y), point(x + v, z + u, y))
        end
        assert(through(2.08) == 1 and through(3.2) < 1, "Opening or lintel missing")
    end
    assert(world:trace(point(0, -1), point(0, -1, 4)) < 1, "Camera passes through ceiling")
    assert(world:trace(point(0, 2), point(0, 2, 4)) < 1, "Camera passes through canopy")
    assert(world:trace(point(12, -3), point(12, -3, 4)) < 1, "Camera passes through annex roof")
end

-- Flood from the forecourt in 10 cm steps. Disconnected standing spots are unusable.
local function reachable(world, site)
    local queue, seen, first = {}, {}, 1
    local function key(i, j) return i + 512 * j end
    local function visit(i, j)
        if i < -105 or i > 167 or j < -125 or j > 60 then return end
        local id = key(i, j)
        if seen[id] ~= nil then return end
        local p = localPoint(site, i * .1, j * .1)
        seen[id] = not world:blocked(p.x, p.z, radius)
        if seen[id] then queue[#queue + 1] = {i, j} end
    end
    visit(0, 50)
    while first <= #queue do
        local i, j = unpack(queue[first])
        first = first + 1
        visit(i - 1, j)
        visit(i + 1, j)
        visit(i, j - 1)
        visit(i, j + 1)
    end
    return function(x, z)
        local dx, dz = x - site.x, z - site.z
        local i = math.floor((site.c * dx - site.s * dz) * 10 + .5)
        local j = math.floor((site.s * dx + site.c * dz) * 10 + .5)
        return seen[key(i, j)]
    end
end

local function seats(world, site)
    local p, other = Game.spawn(1, "Mira"), Game.spawn(2, "Jo")
    local canReach = reachable(world, site)
    local people, checked = {p, other}, 0
    world.grid:visit(site.x - 16, site.z - 16, site.x + 16, site.z + 16, function(cell)
        for _, seat in ipairs(cell.seats) do
            if (seat.x - site.x)^2 + (seat.z - site.z)^2 < 15^2 then
                local x, z = seat.x - math.sin(seat.yaw), seat.z - math.cos(seat.yaw)
                -- Approach both desk chairs from the aisle along the south wall.
                local dx, dz = seat.x - site.x, seat.z - site.z
                if dx * site.c - dz * site.s > 9 and dx * site.s + dz * site.c < -4.4 then
                    x, z = seat.x + site.s, seat.z + site.c
                end
                assert(not world:blocked(x, z, radius), "Blocked seat approach")
                assert(canReach(x, z), ("No path to seat near %.3f, %.3f (yaw %.1f)"):format(x, z, math.deg(site.yaw)))
                p.x, p.z, other.x, other.z = x, z, x, z
                assert(Game.action(world, p, people, "use") and p.state.sitting)
                assert(p.x == seat.x and p.z == seat.z and p.yaw == seat.yaw)
                local _, target = Game.interaction(world, other, people)
                assert(target ~= seat, "Double occupancy")
                Game.step(world, p, {x = 1, z = 0, run = true}, .5)
                assert(p.x == seat.x and p.z == seat.z and p.speed == 0)
                other.x = other.x + 2
                assert(Game.action(world, p, people, "use") and not p.state.sitting)
                assert(p.x == x and p.z == z)
                checked = checked + 1
            end
        end
    end)
    assert(checked == 20, "Expected 20 seats, got " .. checked)
end

-- Klint uses the same counter on six floors, each with a different world height.
local function klintDesks(objects)
    local site = require("games.linden.klint.hospital.site")
    local tiers = {krankenhaus_klingel = 1.083, krankenhaus_blumen = 1.083,
                   krankenhaus_bildschirm_en = .805, krankenhaus_tastatur_en = .805, krankenhaus_klemmbrett_en = .805}
    local desks, parts = {}, {}
    for _, item in ipairs(objects.all) do
        local id = item.shape.id
        if (tiers[id] or id == "krankenhaus_empfang") and site.height(0, item.x, item.z) then
            local list = tiers[id] and parts or desks
            list[#list + 1] = item
        end
    end
    assert(#desks == 12)
    for _, desk in ipairs(desks) do
        local seen = {}
        for _, part in ipairs(parts) do
            local id = part.shape.id
            local x, z = part.x - desk.x, part.z - desk.z
            if math.abs(x) < 2.11 and math.abs(z) < .52 and math.abs(part.y - desk.y) < 1.2 then
                local box = Objects.volume(part, part.shape.bounds)
                assert(not seen[id] and close(box.y - desk.y, tiers[id]), id)
                if tiers[id] == 1.083 then assert(z - box.rz > .04, id) end
                if id == "krankenhaus_klemmbrett_en" then assert(x - box.rx > 1.19 and z > 0 and z + box.rz < .475) end
                seen[id] = true
            end
        end
        for id in pairs(tiers) do assert(seen[id], id) end
    end
end

local separate = Objects.new(48, function() return 0 end)
local register = require("games.linden.placements.seating")
separate:define("krankenhaus_wartestuhl", {})
for _ = 1, 2 do register(separate, {"krankenhaus_wartestuhl", "krankenhaus_hocker"}) end
separate:place("krankenhaus_hocker", {x = 2, z = 1})
separate:place("krankenhaus_wartestuhl", {x = 3, z = 1, yaw = 90})
local cell = {x = 0, z = 0, solids = {}, seats = {}}
separate:populate(cell)
assert(#cell.seats == 2 and close(cell.seats[2].x, 3.043) and close(cell.seats[2].yaw, -math.pi / 2))
assert(not separate.library.bank and #separate.all == 2)

local objects = Objects.new(48, function() return 0 end)
objects:define("bank", {})
local first, lights = clinic(objects, {x = 24, z = -24, yaw = 37})
local count = #objects.all
local reception = {
    krankenhaus_empfang = {x = 0, z = -3.4, height = 0.012},
    krankenhaus_kartenhalter = {x = 0.84, z = -3.09, height = 1.095},
    krankenhaus_tuchbox = {x = 1.86, z = -3.20, height = 0.817},
}
local models, own, boxes = {}, 0, 0
for _, item in ipairs(objects.all) do
    local id = item.shape.id
    if not models[id] and id:match("^krankenhaus_") then own = own + 1 end
    models[id] = (models[id] or 0) + 1
    boxes = boxes + #item.shape.colliders
    local spot = reception[id]
    if spot then
        local point = localPoint(first, spot.x, spot.z)
        assert(item.scale == 1 and close(item.x, point.x) and close(item.z, point.z), id)
        assert(close(Objects.volume(item, item.shape.bounds).y, spot.height), id)
    end
end
assert(own == 54 and count == 152 and boxes == 98)
for id in pairs(reception) do assert(models[id] == 1, id) end
for _, key in ipairs({"bild", "bildschirm", "blumen", "becher", "emblem", "kissen", "klemmbrett", "klingel",
                      "leuchte", "monitor", "schale", "schriftzug", "spender", "tastatur", "uhr", "versorgung",
                      "vorplatz", "zeitschrift", "schild_ausgang", "schild_zimmer", "schild_empfang",
                      "schild_untersuchung", "schild_warten", "haltegriff", "ostweg",
                      "schild_ost", "schild_wc", "schild_buero", "aufnahmemappe", "kartenhalter", "tuchbox"}) do
    assert(#objects.library["krankenhaus_" .. key].colliders == 0, "Decoration blocks movement: " .. key)
end

local second = clinic(objects, {x = -49, z = 28, yaw = 90})
assert(#objects.all == 2 * count)
for i = 1, count do
    local a, b = objects.all[i], objects.all[i + count]
    assert(a.shape == b.shape and close(a.yaw - first.yaw, b.yaw - second.yaw))
end
local function workshop(items)
    return World.new({size = 48, extent = 5, objects = items, clearance = Game.layout.clearance,
        generate = function(cell)
            cell.seats, cell.shops = {}, {}
            items:populate(cell)
        end})
end
local world = workshop(objects)
local lamps = {}
for i = 1, count do
    local item = objects.all[i]
    if item.shape.id == "krankenhaus_leuchte" then lamps[#lamps + 1] = item end
end
assert(#lamps == 10)
local lit = 0
lights({light = function(_, x, y, z)
    lit = lit + 1
    local lamp = lamps[lit]
    assert(x == lamp.x and z == lamp.z and close(y, lamp.y - .61))
end})
assert(lit == #lamps)
local demo = require("games.linden.placements")({})
klintDesks(demo)
local third = clinic(demo, {x = -255, z = 62})
local island = World.new(Game.layout.withObjects(demo))
local venue = demo:group(require("games.linden.island.atlas").targets.krankenhaus.origin)
local Wing = require("tests.krankenhaus_ostfluegel")
for _, pair in ipairs({{world, first}, {world, second}, {island, third}, {island, venue}}) do
    routes(unpack(pair))
    Wing.check(unpack(pair))
    seats(unpack(pair))
end

-- A turn changes both cell assignments and the order of the axis-separated collision checks.
for yaw = 0, 359 do
    local items = Objects.new(48, function() return 0 end)
    local site = clinic(items, {x = 22.65, z = -24.25, yaw = yaw})
    Wing.check(workshop(items), site)
end
Wing.replicate(island, venue)
print(("PASS clinic: %d clinic models, %d instances, %d boxes, 4 sites, 20 seats, replicated doors, " ..
       "360 rotations, 12 Klint desks")
    :format(own, count, boxes))
