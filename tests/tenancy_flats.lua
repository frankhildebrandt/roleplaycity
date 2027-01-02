-- Whatever flats the city has: everybody can look at each one and sign for it at its door, find its cupboard, and comes
-- back in front of the door after leaving the game inside. New houses need no code of their own.
local Access = require("games.linden.klint.homes.access")
local Cupboard = require("games.linden.tenancy.cupboard")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Spot = require("games.linden.tenancy.spot")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local rent = require("games.linden.tenancy.rent").quote
local settle = require("games.linden.tenancy.threshold")
local Levels = require("games.linden.levels")
local sim = Simulation.new(Game)
local world, radius = sim.world, Game.radius
local people = {sim:join(1, "Anna"), sim:join(2, "Ben"), sim:join(3, "Carla"), sim:join(4, "Dora")}
local crowded = 0

local function put(player, x, z, floor)
    player.x, player.z, player.state.floor = x, z, floor
    sim.interest:update(player)
    world.occupants:update(player)
end

local function door(unit, level)
    for _, other in ipairs(level.doors) do if other.unit == unit and other.closer then return other end end
end

local function entrance(unit, level)
    local d = assert(door(unit, level), unit.id)
    local side = d.swing > 0 and -1 or 1
    local p = people[1]
    local found
    for _, distance in ipairs({1, .7, .5}) do
        put(p, d.x + side*distance*d.sin, d.z + side*distance*d.cos, d.floor)
        assert(not Spot.inside(p), unit.id)
        found = found or Access.flat(world, p) == unit
    end
    assert(found, unit.id .. " has no door for visitors")
    put(p, d.x - side*d.sin, d.z - side*d.cos, d.floor)
    assert(Access.flat(world, p) == unit and Spot.inside(p) == unit, unit.id .. " has no inside")
    return d, side
end

local function cupboard(unit)
    for floor, plan in pairs(unit.building.plans) do
        local level = plan and Storeys.get(world.objects, unit.building, floor)
        for _, item in ipairs(level and level.items or {}) do
            if item.unit == unit then
                local b = item.shape.bounds
                local u, v = b.x, b.z + b.d/2 + .42
                local p = {x = item.x + item.c*u + item.s*v, z = item.z - item.s*u + item.c*v, state = {floor = floor}}
                if Cupboard.near(world, p) == unit and not Levels.view(world, floor):blocked(p.x, p.z, radius) then return true end
            end
        end
    end
end

-- Four people who left the game in the same flat all find a place outside of it.
local function returns(unit, d, side)
    world.leases:sign("Somebody:0", unit, 0)
    local seen = {}
    for _, p in ipairs(people) do put(p, d.x - side*d.sin, d.z - side*d.cos, d.floor) end
    for i, p in ipairs(people) do
        assert(settle(sim, p), unit.id .. " keeps a stranger")
        local space = Spot.space(p.x, p.z, p.state.floor)
        assert(p.state.floor == d.floor and not (space and space.unit), unit.id .. " leads into another flat")
        assert(not Levels.view(world, d.floor):blocked(p.x, p.z, radius), unit.id .. " leads into a wall")
        for j = 1, i - 1 do
            if (seen[j].x - p.x)^2 + (seen[j].z - p.z)^2 < radius^2 then crowded = crowded + 1 end
        end
        seen[i] = {x = p.x, z = p.z}
    end
    local lease = world.leases:of("Somebody:0", unit.id)
    world.leases:finish(lease)
    world.leases:forget(lease)
end

local count = 0
for _, b in ipairs(Stock.all()) do
    for _, unit in ipairs(b.units) do
        count = count + 1
        assert(#unit.id <= 48 and unit.id:match("^[%w/_%-]+$") and rent(unit) > 0, unit.id)
        local d, side = entrance(unit, Storeys.get(world.objects, b, unit.level))
        assert(cupboard(unit), unit.id .. " has no cupboard")
        returns(unit, d, side)
    end
end
-- A category that nobody has thought of yet still has a price.
assert(rent({area = 50, category = "penthouse"}) == rent({area = 50, category = "mittel"}))
print(("%d flats to rent, %d people stand close together after their return"):format(count, crowded))
