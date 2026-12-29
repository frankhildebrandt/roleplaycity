local Game = require("games.linden")
local Objects = require("engine.world.objects")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Store = require("games.linden.scenery.buildings.coastline.store")
local houses = require("games.linden.island.neighbours")
local lanes = require("games.linden.island.lanes")
local sim = require("engine.simulation").new(Game)
local world = sim.world
local terrain = Game.layout.terrain
local streets, stores, streetCount = {}, 0, 0

-- These are scenic frontages. The pavement at each doorway must remain walkable.
for i, house in ipairs(houses) do
    if not streets[house.street] then
        streets[house.street], streetCount = true, streetCount + 1
    end
    if house.name then stores = stores + 1 end
    for j = 1, i - 1 do
        local other = houses[j]
        assert(math.abs(other.x - house.x) >= (house.w + other.w) / 2 - 0.01
            or math.abs(other.z - house.z) >= (house.d + other.d) / 2 - 0.01, house.street)
    end
    for dx = -1, 1 do
        for dz = -1, 1 do
            local y = terrain.height(house.x + dx * house.w / 2, house.z + dz * house.d / 2)
            assert(math.abs(y - house.y) < 0.10, house.street)
        end
    end
    local yaw = math.rad(house.yaw)
    -- Check the sides of each forecourt as well as the centre of its doorway.
    local u, v = house.facing * math.sin(yaw), house.facing * math.cos(yaw)
    for side = -4, 4 do
        for offset = 5, 10, 0.5 do
            local x, z = house.x + offset*u + side*v, house.z + offset*v - side*u
            local h = terrain.height(x, z)
            assert(math.abs(terrain.height(x+0.5*u, z+0.5*v) - h) < 0.125, house.name or house.street)
            assert(math.abs(terrain.height(x+0.5*v, z-0.5*u) - h) < 0.125, house.name or house.street)
        end
    end
    if house.name then
        local entry = Store.entrance(house, Frame.size(house))
        for side = -1, 1 do
            local x, z = house.x + (entry+0.55*side)*v, house.z - (entry+0.55*side)*u
            for step = 5.35, 7.6, 0.25 do
                assert(not world:blocked(x + step*u, z + step*v, Game.radius), house.name)
            end
        end
    end
    for _, distance in ipairs({5.35, 6.75, 7.6}) do
        local step = distance * house.facing
        if house.name then
            local _, cover = terrain.sample(house.x + step * math.sin(yaw), house.z + step * math.cos(yaw))
            assert(cover == "town", house.name)
        end
        assert(not world:blocked(house.x + step * math.sin(yaw), house.z + step * math.cos(yaw),
            Game.radius), house.street)
    end
end

-- The old market and public seating groups share streets with the new rows.
local radii = {tree = 1.2, bench = 1.325, pot = 0.49, lamp = 0.18}
require("games.linden.scenery.city.plan")(function(kind, x, z)
    local extent = radii[kind] or 1.65
    for _, house in ipairs(houses) do
        assert(math.abs(x - house.x) >= house.w / 2 + extent
            or math.abs(z - house.z) >= house.d / 2 + extent, kind .. " on " .. house.street)
    end
end)

-- Guests should reach both sides together, even beside signs, trees and cycle racks.
local guests = {sim:join(1, "Anna"), sim:join(2, "Ben")}
local function bench(item)
    for i, guest in ipairs(guests) do
        local side = item.shape.seats[i].x
        for cm = 85, 135, 10 do
            local distance = cm / 100
            guest.x = item.x + side * item.c + distance * item.s
            guest.z = item.z - side * item.s + distance * item.c
            assert(not world:blocked(guest.x, guest.z, Game.radius), item.shape.id)
        end
    end
    sim:step()
    for _, guest in ipairs(guests) do
        assert(sim:action(guest, "use") and guest.seatObject == item)
    end
    for _ = 1, 10 do sim:step() end
    for _, guest in ipairs(guests) do
        local spot = assert(guest.standing)
        assert(sim:action(guest, "use") and not guest.state.sitting)
        assert(guest.x == spot.x and guest.z == spot.z)
    end
    for _ = 1, 10 do sim:step() end
end

local props, seats, bikes = 0, 0, 0
for _, object in ipairs(Game.layout.objects.all) do
    if object.shape.id:match("^inselgut_") then
        props = props + 1
        if object.shape.id:match("^inselgut_rad_") then
            -- Axle offset from the centre of the frame in inselleben/wheels.py.
            for _, dx in ipairs({-0.555, 0.555}) do
                local y = terrain.height(object.x + object.c*dx, object.z - object.s*dx)
                assert(math.abs(y - object.y) < 0.01, ("Bicycle off ground at %.2f, %.2f"):format(object.x, object.z))
            end
            bikes = bikes + 1
        end
        if object.shape.seats and #object.shape.seats > 0 then
            assert(#object.shape.seats == 2)
            bench(object)
            seats = seats + 2
        end
        local box = Objects.volume(object, object.shape.bounds)
        for dx = -1, 1, 2 do
            for dz = -1, 1, 2 do
                assert(lanes.nearest(box.x + dx * box.rx, box.z + dz * box.rz) >= 1.6, object.shape.id)
            end
        end
    end
end
assert(bikes >= 112)
assert(#houses >= 228 and stores >= 115 and streetCount >= 19 and props >= 550 and seats >= 130)
print(("Frontages %d, shops %d, streets %d, props %d, seats %d"):format(#houses, stores, streetCount, props, seats))
