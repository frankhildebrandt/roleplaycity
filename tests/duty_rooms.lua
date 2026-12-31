package.path = "./?.lua;./?/init.lua"

local Game = require("games.linden")
local Pace = require("tests.pace")
local Levels = require("games.linden.levels")
local Placement = require("games.linden.workshop.placement")
local Rooms = require("games.linden.duty.rooms")
local Simulation = require("engine.simulation")
local targets = require("games.linden.island.atlas").targets

-- Check the absolute wall planes, both sides of each plane, and all five storey codes.
local function bounds(id, floor, left, right, back, front)
    local pose = Rooms.center(id)
    local function at(x, z, level)
        return Rooms.at({x = x, z = z, state = {floor = level or floor}})
    end
    assert(pose.floor == floor and Rooms.at(pose) == id)
    for level = 0, 4 do
        assert(at(pose.x, pose.z, level) == (level == floor and id or nil))
    end
    for _, delta in ipairs({-.01, 0, .01}) do
        local expected = delta > 0 and id or nil
        assert(at(left + delta, pose.z) == expected and at(right - delta, pose.z) == expected)
        assert(at(pose.x, back + delta) == expected and at(pose.x, front - delta) == expected)
    end
    pose.x = 0
    assert(Rooms.at(Rooms.center(id)) == id)
end

bounds(1, 1, 135.24, 142.21, -70.08, -65.15)
bounds(2, 0, -134.16, -131.525, -123.96, -122.185)
bounds(3, 0, 930.6, 941.4, 12219.5, 12228.4)
assert(not Rooms.center(0) and not Rooms.center(4))

local sim = Simulation.new(Game)
local world, player = sim.world, assert(sim:join(1, "Mira"))

-- Let the normal door and stair simulation move the player.
local function walk(venue, origin, steps)
    for _, step in ipairs(steps) do
        local x, z, floor, room = unpack(step)
        local tx, tz = origin.x + x, origin.z + z
        for _ = 1, Pace.ticks(tx-player.x, tz-player.z) do
            local dx, dz = tx - player.x, tz - player.z
            local distance = math.sqrt(dx*dx + dz*dz)
            if distance < .0001 then break end
            local length = math.max(distance, Pace.walk * sim.dt)
            sim:input(player, {x = dx / length, z = dz / length})
            sim:step()
        end
        local label = venue .. " " .. table.concat(step, ", ")
        assert(math.abs(player.x - tx) + math.abs(player.z - tz) < .001, "Blocked on the way to " .. label)
        assert(player.state.floor == floor and Rooms.at(player) == room, "Unexpected room at " .. label)
    end
end

local function route(venue, steps)
    assert(sim:action(player, "travel:" .. venue) and not Rooms.at(player))
    walk(venue, targets[venue].origin, steps)
end

-- Pass both banks of lockers, then visit the kitchen and the office directly above.
route("stadt", {
    {0, -.92, 0}, {-5.18, -.92, 0}, {-5.18, -5.18, 3}, {-6.90, -5.18, 3}, {-6.90, -.92, 1},
    {-3.10, -.92, 1}, {-3.10, -6.05, 1}, {-3.10, -7.52, 1, 1}, {-4.12, -7.52, 1, 1},
    {-1.42, -7.52, 1, 1}, {-1.42, -9.66, 1, 1}, {-6.64, -9.66, 1, 1}, {-6.64, -6.78, 1, 1},
    {-6.64, -7.52, 1, 1}, {-3.10, -7.52, 1, 1}, {-3.10, -5.07, 1}, {1.74, -5.07, 1},
    {1.74, -7.52, 1}, {1.74, -5.07, 1}, {-3.10, -5.07, 1}, {-3.10, -.92, 1},
    {-5.18, -.92, 1}, {-5.18, -5.18, 4}, {-6.90, -5.18, 4}, {-6.90, -.92, 2},
    {-3.27, -.92, 2}, {-3.27, -7.52, 2}, {-4.12, -7.52, 2},
})

-- Approach the clinic lockers around the planter and continue through the east exit.
route("krankenhaus", {
    {0, -2, 0}, {4.02, -2, 0}, {5.38, -1.43, 0}, {5.78, -1.16, 0}, {6.82, -1.16, 0, 2},
    {7.44, -.625, 0, 2}, {7.44, -1.625, 0, 2}, {7.44, -1.125, 0, 2}, {5.78, -1.16, 0},
    {5.38, -1.43, 0}, {4.85, -2.20, 0}, {4.85, -3.12, 0}, {8.66, -3.12, 0}, {16.78, -3.12, 0},
})

-- From the pavement through the entrance of Tiefgang 12 and the hall into its office, and back out again.
local shop = {x = 936, z = 12253}
player.x, player.z, player.state.floor = shop.x, shop.z - 1, 0
sim.interest:update(player)
walk("Tiefgang 12", shop, {{0, -11, 0}, {0, -15, 0}, {0, -24, 0}, {0, -27, 0, 3}, {0, -30, 0, 3}, {0, -15, 0}, {0, -8, 0}})

-- Check the clinic, Stadtwache and KCPD headquarters separately, even with a shared department ID.
local function lockers(id, expected, pose)
    pose = pose or Rooms.center(id)
    local layer, count = Levels.view(world, pose.floor), 0
    assert(not layer:blocked(pose.x, pose.z, Game.radius))
    for _, item in ipairs(world.objects.all) do
        if item.shape.id == "polizei_schliessfach" and math.abs(item.z - pose.z) < 10
            and math.abs(item.y - layer:height(item.x, item.z)) < .04
            and Rooms.at({x = item.x, z = item.z, floor = pose.floor}) == id then
            local x, z = item.x + .75 * math.sin(item.yaw), item.z + .75 * math.cos(item.yaw)
            assert(layer:blocked(item.x, item.z, Game.radius) and not layer:blocked(x, z, Game.radius))
            assert(Rooms.at({x = x, z = z, floor = pose.floor}) == id)
            count = count + 1
        end
    end
    assert(count == expected, ("Expected %d lockers, found %d"):format(expected, count))
end

lockers(1, 15)
lockers(2, 3)
lockers(1, 18, {x = 620, z = 12008.5, floor = 1})
local partition
for _, item in ipairs(world.objects.all) do
    if item.shape.id == "klinik_umkleidewand" then partition = item end
end
assert(partition and not Placement.check(world, partition, partition))
for _, side in ipairs({-1, 1}) do
    local edge = partition.z + side * (.64 - Game.radius)
    assert(not world:blocked(partition.x, edge - side * .01, Game.radius))
    assert(world:blocked(partition.x, edge + side * .01, Game.radius))
end
print("PASS duty rooms, wall boundaries, floors, 36 locker approaches and the workshop")
