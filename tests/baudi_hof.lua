package.path = "./?.lua;./?/init.lua;" .. package.path

local Objects = require("engine.world.objects")
local World = require("engine.world")
local Seats = require("games.linden.seats")
local Placement = require("games.linden.workshop.placement")
local assemble = require("games.linden.placements.baudi.hof")

local function flat() return 0 end
local function close(a, b) return math.abs(a - b) < 0.0001 end

-- A private patch beyond the island roads keeps workshop overlap checks deterministic.
local function sandbox(objects)
    return World.new({
        size = objects.size, extent = 512, objects = objects, clearance = 2.08,
        terrain = {height = flat, blocked = function() return false end},
        generate = function(cell)
            cell.seats = {}
            objects:populate(cell)
        end,
    })
end

local function point(site, x, z, y)
    return {x = site.x + x * site.c + z * site.s, z = site.z - x * site.s + z * site.c, y = y or 0}
end

local function routes(world, site)
    local function clear(x, z, radius)
        local p = point(site, x, z)
        assert(not world:blocked(p.x, p.z, radius), ("Blocked at %.2f / %.2f"):format(x, z))
        return p
    end

    local function travel(x, z, u, v, radius)
        radius = radius or 0.32
        local a, b = clear(x, z, radius), clear(u, v, radius)
        world:move(a, b.x - a.x, b.z - a.z, radius)
        assert(close(a.x, b.x) and close(a.z, b.z),
               ("Blocked route to %.2f / %.2f at %.0f degrees"):format(u, v, math.deg(site.yaw)))
    end

    for _, x in ipairs({-2.5, 0, 2.5}) do travel(x, 31, x, 0) end
    clear(0, 8, 2.75)
    travel(-27.5, 1.56, 27.5, 1.56)
    travel(24.22, 31, 24.22, 13, 1.48)
    travel(24.22, 13, -24.22, 13, 1.48)
    travel(-24.22, 13, -24.22, 31, 1.48)
    travel(-7.49, 26.42, 7.49, 26.42)
    for _, z in ipairs({-14, -12, -10}) do travel(28, z, 44.3, z) end
    travel(36.5, -2, 36.5, -30.9)
    for _, x in ipairs({32.55, 40.45}) do
        travel(x, -23.1, x, -29.04)
        travel(36.5, -6.54, x, -6.54)
        travel(36.5, -18.58, x, -18.58)
    end
    for _, x in ipairs({-42.45, -37.5, -32.25}) do travel(x, 31, x, -32, 1.5) end
    for _, z in ipairs({-43.9, -41, -38.1}) do travel(-43.8, z, -28, z) end
    for _, p in ipairs({{44.77, -12}, {36.46, -1.3}, {32.55, -4.92}, {40.45, -16.72},
                        {-13.875, 6.75}, {16.625, 19.25}, {3.12, 9.02}, {-29.28, 28.5}}) do
        local hit = point(site, p[1], p[2])
        assert(world:blocked(hit.x, hit.z, 0.32), "Missing solid at " .. table.concat(p, ", "))
    end
end

-- Check the width and overhang of a rigid truck along the painted 9.5 m radius.
local function turn(world, site)
    local function sweep(x, z, a)
        for offset = -3, 5, 0.5 do
            local p = point(site, x + offset * math.sin(a), z - offset * math.cos(a))
            assert(not world:blocked(p.x, p.z, 1.4), "Obstructed turn into gate 01")
        end
    end
    for i = 0, 32 do
        local t = i / 32
        sweep(-33.5 - 4 * (3*t^2 - 2*t^3), -17.5 - 14*t, math.atan(24 * (t^2 - t) / 14))
    end
    for i = 0, 90 do
        local a = math.rad(i)
        sweep(-28 - 9.5 * math.cos(a), -31.5 - 9.5 * math.sin(a), a)
    end
end

local function withinPlot(site, item)
    local b = Objects.volume(item, item.shape.bounds)
    local x, z = b.x - site.x, b.z - site.z
    local left, right, back, front = -28, 28, 0, 31
    if x < -28 then left, right, back = -45, -28, -50 end
    if x > 28 then left, right, back, front = 28, 45, -32, -1 end
    assert(x - b.rx >= left - 0.001 and x + b.rx <= right + 0.001, item.shape.id)
    assert(z - b.rz >= back - 0.001 and z + b.rz <= front + 0.001, item.shape.id)
end

local function seats(world)
    local count = 0
    for _, bank in ipairs(world.objects.all) do
        if bank.shape.id == "bank" then
            local players = {}
            for _, x in ipairs({-0.56, 0.56}) do
                local player, target = point(bank, x, 1.06), point(bank, x, 0.0725)
                player.state, player.yaw = {}, 0
                assert(not world:blocked(player.x, player.z, 0.32))
                local seat = assert(Seats.nearest(world, player, players))
                Seats.sit(player, seat)
                players[#players + 1] = player
                assert(close(player.x, target.x) and close(player.z, target.z))
                assert(close(math.cos(player.yaw - bank.yaw), -1))
                assert(Seats.nearest(world, target, players) ~= seat)
                count = count + 1
            end
            assert(not Seats.nearest(world, point(bank, 0, 0.82), players))
            for _, player in ipairs(players) do
                local start = player.standing
                Seats.stand(player)
                assert(player.x == start.x and player.z == start.z and not player.state.sitting)
            end
        end
    end
    assert(count == 14)
end

-- Count the lamp heads that reach a visitor. Every post carries two.
local function checkLights(lights, player, expected)
    local reaching = 0
    local renderer = {light = function(_, x, y, z, radius, _, _, open)
        assert(close(y, 4.639) and open)
        if (x - player.x)^2 + (z - player.z)^2 < radius^2 then reaching = reaching + 1 end
    end}
    lights(renderer)
    assert(reaching == expected, reaching .. " lamp heads")
end

local function boards()
    local objects = Objects.new(48, flat)
    objects:place("baudi_hof_reklame1", {})
    objects:place("baudi_hof_reklame2", {x = 10, yaw = 90})
    local world = sandbox(objects)
    assert(world:blocked(1.94, 0, 0.32) and not world:blocked(0, 0, 0.32))
    assert(world:blocked(10, 0, 0.32) and world:blocked(10, 1.1, 0.32))
    assert(world:trace({x = 0, y = 3, z = 2}, {x = 0, y = 3, z = -2}) < 1)
end

for yaw = 0, 359 do
    local objects = Objects.new(48, flat)
    if yaw % 2 == 0 then objects:define("bank", {}) end
    local site, lights = assemble(objects, {x = 12024, z = -12024, yaw = yaw})
    local world = sandbox(objects)
    routes(world, site)
    seats(world)
    if yaw % 30 == 0 then turn(world, site) end
    if yaw == 0 or yaw == 37 then
        assert(not objects.library.baudi_hof_reklame1 and not objects.library.baudi_hof_reklame2)
        for _, item in ipairs(objects.all) do
            local reason = Placement.check(world, item, item)
            assert(not reason, item.shape.id .. " " .. tostring(reason))
            if yaw == 0 then withinPlot(site, item) end
        end
        local count = #objects.all
        local second = assemble(objects, {x = site.x + 185, z = site.z, yaw = -90})
        assert(#objects.all == 2 * count)
        checkLights(lights, point(second, 0, 19), 0)
        checkLights(lights, point(site, 0, 19), 4)
        checkLights(lights, point(site, 0, 8), 6)
        checkLights(lights, point(site, 36, -12), 8)
    end
end
boards()
print("PASS Baudi-Hof · 360 Drehwinkel, Zufahrten, Garten, 14 Sitzplätze, Beleuchtung und Reklametafeln")
