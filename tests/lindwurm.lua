local Game = require("games.linden")
local Alleys = require("games.linden.island.alleys")
local Holdings = require("tests.holdings")
local Look = require("games.linden.character.look")
local Places = require("games.linden.economy.places")
local target = assert(require("games.linden.island.atlas").targets.lindwurm)
local sim = require("engine.simulation").new(Game)
local world, house, radius = sim.world, target.house, Game.radius
assert(sim:join(1, "Mira"))
assert(Holdings.start(sim, sim.players[1], "start 29 " .. Look.encode(Look.neutral()) .. " Mira West") == "saved")
local player = sim.players[1]

-- X runs along Nordwall and depth leads into the house, as in the building plan.
local function spot(x, depth) return house.x - x, house.z + depth end

-- With all doors closed, every standing position belongs to exactly one of the four rooms.
local free, stride = {}, 400
for i = -97, 97 do
    for j = 3, 101 do
        local x, z = spot(i/10, j/10)
        -- The pavement in front of the slanted corner is not part of the plan.
        if i/10 + 10 + j/10 > 3.9 and not world:blocked(x, z, radius) then free[i + j*stride] = true end
    end
end
for name, seed in pairs({sales = {-3, 3}, dispensary = {4.2, 2}, night = {-6, 8.2}, store = {1.5, 8.5}}) do
    local first = seed[1]*10 + seed[2]*10*stride
    assert(free[first], "Blocked room or leaking divider: " .. name)
    local queue, head = {first}, 1
    free[first] = nil
    while head <= #queue do
        local index = queue[head]
        for _, step in ipairs({-1, 1, -stride, stride}) do
            if free[index+step] then queue[#queue+1], free[index+step] = index+step, nil end
        end
        head = head + 1
    end
    assert(#queue > 200, name)
end
local last = next(free)
if last then
    local x = (last+200) % stride - 200
    error(("Isolated floor at %.1f / %.1f"):format(x/10, (last-x)/stride/10))
end

-- Walk the whole route through the actual colliders.
local function walk(x, depth, paved)
    local tx, tz = spot(x, depth)
    local dx, dz = tx-player.x, tz-player.z
    if paved then
        local n = math.ceil(math.sqrt(dx*dx+dz*dz)*5)
        for i = 0, n do assert(Alleys.near(player.x+dx*i/n, player.z+dz*i/n), "Gap in the pavement") end
    end
    world:move(player, dx, dz, radius)
    assert(math.abs(player.x-tx)+math.abs(player.z-tz) < .001, ("Blocked en route to %.2f / %.2f at %.2f / %.2f")
        :format(x, depth, house.x-player.x, player.z-house.z))
end

local function use(action)
    local kind, object = Game.interaction(world, player, sim.players)
    assert(kind == action, ("Expected %s, got %s"):format(action, tostring(kind)))
    assert(Game.action(world, player, sim.players, "use"))
    Game.updateDoors(world, sim.players, 1, radius)
    return object
end

local function sit(id)
    use("sit")
    assert(player.seatObject.shape.id == id)
    use("stand")
    assert(not world:blocked(player.x, player.z, radius))
end

-- Open a divider, pass it and close it again from the other side.
local function cross(x, depth, u, v)
    walk(x, depth)
    use("open")
    walk(u, v)
    use("close")
end

-- New residents arrive at the airport, so begin at the Lindenkai meeting point.
local start = Game.spawn(1, "Mira")
player.x, player.z = start.x, start.z
world.occupants:update(player)
assert(Game.action(world, player, sim.players, "travel:lindwurm"))
assert(Game.location(world, player) == target.name)
player.x, player.z = spot(5, -2.4)
walk(-11.6, -2.4, true)
walk(-9.4, .6, true)
use("open")
walk(-6.9, 3)
walk(-8.5, 5.05)
sit("mode_haus_bank")
walk(-6.9, 3.3)
walk(-4.35, 3.25)
assert(Places.at(world, player) == "lindwurm")
-- The dispenser stands behind the counter and sees the customer across it.
walk(.5, 3.25)
walk(.5, 5.45)
cross(1.85, 5.5, 3.35, 5.5)
walk(6.1, 5)
sit("krankenhaus_hocker")
walk(3.35, 5)
cross(3.35, 5.5, 1.85, 5.5)
cross(1.5, 6.1, 1.5, 7.6)
walk(1.5, 8.6)
walk(-2.3, 8.3)
cross(-2.3, 7.85, -3.8, 7.85)
walk(-7.6, 8.1)
sit("polizei_drehstuhl")
walk(-3.8, 7.85)
cross(-3.8, 7.85, -2.3, 7.85)
walk(-2.3, 8.35)
walk(7.26, 8.35)
walk(7.26, 9.5)
use("open")
walk(7.26, 11.6)
walk(7.26, 12, true)

local shapes, count, triangles = {}, 0, {0, 0, 0}
for _, item in ipairs(world.objects.all) do
    if item.shape.id:match("^lindwurm_") then
        assert(item.fixed and not item.index, item.shape.id)
        local levels = item.shape.levels
        assert(#levels == 3 and levels[1].triangles > levels[2].triangles
            and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, item.shape.id)
        for i, level in ipairs(levels) do triangles[i] = triangles[i] + level.triangles end
        if not shapes[item.shape] then count, shapes[item.shape] = count + 1, true end
    end
end
assert(count == 18, count)
print(("Lindwurm · %d models, placed triangles %d / %d / %d"):format(count, unpack(triangles)))
