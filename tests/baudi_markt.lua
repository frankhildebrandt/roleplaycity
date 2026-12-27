package.path = "./?.lua;./?/init.lua;" .. package.path

local Objects = require("engine.world.objects")
local World = require("engine.world")
local Seats = require("games.linden.seats")
local Placement = require("games.linden.workshop.placement")
local assemble = require("games.linden.placements.baudi.markt")
local radius = 0.32

local function close(a, b) return math.abs(a - b) < 0.0001 end

local function point(base, x, z, y)
    return {x = base.x + x * base.c + z * base.s, z = base.z - x * base.s + z * base.c, y = y or 1.6}
end

-- Keep the isolated floor clear of island roads. Put the threshold on two cell boundaries.
local function sandbox(yaw)
    local objects = Objects.new(48, function() return 0 end)
    if yaw % 2 == 0 then objects:define("baudi_markt_stuhl", {}) end
    local site, lamps = assemble(objects, {x = 12024, z = -12024, yaw = yaw})
    if yaw == 37 then
        local n = #objects.all
        assemble(objects, {x = 12144, z = -12024, yaw = -90})
        assert(#objects.all == 2 * n)
        for i = 1, n do assert(objects.all[i].shape == objects.all[i + n].shape) end
    end
    local world = World.new({
        objects = objects, size = 48, extent = 260, clearance = 2.08,
        terrain = {height = objects.height, blocked = function() return false end},
        generate = function(cell)
            cell.seats = {}
            objects:populate(cell)
        end,
    })
    return world, site, lamps
end

local function visit(world, site)
    local function walk(x, z, ...)
        local p, path = point(site, x, z), {...}
        assert(not world:blocked(p.x, p.z, radius), "Blocked start " .. x .. ", " .. z)
        for i = 1, #path, 2 do
            local dest = point(site, path[i], path[i + 1])
            world:move(p, dest.x - p.x, dest.z - p.z, radius)
            assert(close(p.x, dest.x) and close(p.z, dest.z),
                   ("Blocked at %.2f / %.2f for yaw %.0f"):format(path[i], path[i + 1], math.deg(site.yaw)))
        end
    end

    for _, x in ipairs({-2.5, 0, 2.5}) do walk(x, 1, x, -33, x, 0) end
    for _, z in ipairs({-10, -12, -14, -21.68, -29, -32}) do walk(-27, z, 28, z) end
    for _, s in ipairs({-1, 1}) do
        for _, x in ipairs({7.65, 12.3, 17.1, 21.9, 26.65}) do
            walk(0, -12, x * s, -12, x * s, -30.5, 0, -30.5)
        end
        walk(0, -17.5, 5.3 * s, -17.5, 7.65 * s, -17.5)
    end
    walk(-21.9, -12, -21.9, -25.57, -23.16, -25.57)
    for _, x in ipairs({5.56, 9.82, 14.08, 18.34}) do
        walk(x - 1.16, -12, x - 1.16, -2.7, 0, -2.7)
        walk(x + 1.06, -12, x + 1.06, -7.88)
    end
    walk(0, -2.7, 23.4, -2.7, 23.4, -4.25)
    walk(20.64, -12, 20.64, -7.37, 24.9, -7.37)
    walk(0, -4.11, -14.67, -4.11, -14.67, -7.35, -6.31, -7.35, -6.31, -4.11)
    walk(0, -1.32, -22.54, -1.32, -22.54, -4.76, -25.38, -4.76)
    walk(-15.27, -4.25, -15.27, -6.44, -21.25, -6.44, -21.25, -8.87, -24.44, -8.87)
    for _, p in ipairs({{5.56, -6.54}, {-11.7, -5.985}, {5.3, -15.85}, {-5.3, -19.29},
                         {9.9, -16.43}, {-24.3, -25.57}, {23.425, -8.68}, {-4.48, -8.664}}) do
        local q = point(site, unpack(p))
        assert(world:blocked(q.x, q.z, radius), "Missing collision at " .. table.concat(p, ", "))
    end
    assert(world:trace(point(site, -8.75, -4.7), point(site, -8.75, -7.4)) == 1)
    assert(world:trace(point(site, 7.7, -16.43), point(site, 12, -16.43)) < 1)
end

-- Occupy the whole bakery, all four checkouts and returns simultaneously.
local function seats(world, count)
    local players = {}
    for _, item in ipairs(world.objects.all) do
        for _, seat in ipairs(item.shape.seats or {}) do
            local start = point(item, 0, -.87)
            local target = point(item, 0, seat.z)
            local player = {x = start.x, z = start.z, state = {}, yaw = 0}
            assert(not world:blocked(start.x, start.z, radius), item.shape.id)
            Seats.sit(player, assert(Seats.nearest(world, player, players)))
            assert(close(player.x, target.x) and close(player.z, target.z))
            assert(close(math.cos(player.yaw - item.yaw), -1))
            players[#players + 1] = player
        end
    end
    assert(#players == count)
    for _, p in ipairs(players) do assert(not Seats.nearest(world, p.standing, players)) end
    for _, p in ipairs(players) do
        local from = p.standing
        Seats.stand(p)
        assert(not p.state.sitting and close(from.x, p.x) and close(from.z, p.z))
    end
end

local function check(world, site, lamps)
    for _, item in ipairs(world.objects.all) do
        local reason = Placement.check(world, item, item)
        assert(not reason, item.shape.id .. " " .. tostring(reason))
        local b = Objects.volume(item, item.shape.bounds)
        assert(b.y >= 0 and b.y + b.h <= 5, item.shape.id)
        if site.yaw == 0 then
            local x, z = math.abs(b.x - site.x), b.z - site.z
            assert(x + b.rx <= 27 and x - b.rx >= 2.5 and z - b.rz >= -29 and z + b.rz <= -1, item.shape.id)
            assert(z - b.rz >= -10 or z + b.rz <= -14, item.shape.id)
        end
    end
    local count = 0
    local renderer = {light = function(_, x, y, z, r)
        local centre = point(site, -10.64, -5.985)
        assert(y > 2.08 and y < 2.4 and (centre.x - x)^2 + (centre.z - z)^2 < r*r)
        count = count + 1
    end}
    lamps(renderer, nil, point(site, -10.64, -5.985))
    lamps(renderer, nil, point(site, 0, -12))
    assert(count == 3)
end

for yaw = 0, 359 do
    local world, site, lamps = sandbox(yaw)
    visit(world, site)
    seats(world, yaw == 37 and 30 or 15)
    if yaw == 0 or yaw == 37 then check(world, site, lamps) end
end
print("PASS Baudi · 360 Drehwinkel, acht Gänge, vier Kassen, Bäckerei, 15 Sitze und Doppelplatzierung")
