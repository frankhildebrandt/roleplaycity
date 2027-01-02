local Game = require("games.linden")
local Pace = require("tests.pace")
local Levels = require("games.linden.levels")
local Scenery = require("games.linden.scenery")
local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local World = require("engine.world")
local sim = Simulation.new(Game)
local world, walker = sim.world, sim:join(1, "Anna")

local function ticks(n, move)
    for _ = 1, n do
        sim:input(walker, move)
        sim:step()
    end
end

local function stand(door, u, v)
    walker.state.floor = door.floor or 0
    walker.x, walker.z = door.x + u*door.cos + v*door.sin, door.z - u*door.sin + v*door.cos
end

-- Cross the actual geometry in both directions. A sprint may briefly wait for an oncoming leaf.
local function cross(door, side)
    walker.teamRoles = (door.teamOnly or door.access=="staff" or door.access=="station" or door.access=="clinic" or door.access=="townhall") and {team=true}
        or door.access and {whitelist=true} or nil
    local range = door.travel and 0.73 or 1.65
    if door.automatic then range = math.max(2, door.depth + Game.radius + door.d / 2 + 0.1) end
    if door.cubicle then range = 0.91 end
    local finish = range
    -- A manual stall needs room for the door to swing outside and for the seat inside.
    if door.cubicle and door.single then
        range, finish = 0.5, 1.32
        if side == door.swing then range, finish = finish, range end
    end
    if door.teamOnly and door.single then
        if side == door.swing then range = 2.1 else finish = 2.1 end
    end
    stand(door, 0, side * range)
    local layer = Levels.view(world, walker.state.floor)
    local function clear()
        assert(not layer:blocked(walker.x, walker.z, Game.radius), "Door hit a player " .. door.id)
    end
    local function sight(v)
        return {x = door.x + v*door.sin, y = door.y + 1.6, z = door.z + v*door.cos}
    end
    clear()
    assert(layer:blocked(door.x, door.z, Game.radius), "Missing closed leaf " .. door.id)
    assert(layer:trace(sight(0.5), sight(-0.5)) < 1, "Closed seam leaked " .. door.id)
    if not door.automatic then
        if door.single and not door.cubicle and side == door.swing then
            stand(door, 0, side * 2.1)
            assert(select(2, Game.interaction(world, walker, sim.players)) == door)
            stand(door, 0, side * range)
        end
        assert(select(2, Game.interaction(world, walker, sim.players)) == door)
        assert(sim:action(walker, "use"))
    end
    local move = {x = -side * door.sin, z = -side * door.cos, run = side < 0}
    local v, crossed = nil, 0
    for _ = 1, Pace.ticks(range+finish, 0, move.run) do
        ticks(1, move)
        clear()
        v = (walker.x - door.x)*door.sin + (walker.z - door.z)*door.cos
        if side*v <= 0 then crossed = crossed + 1 end
        if -side*v >= finish - 0.06 then break end
    end
    assert(-side*v >= finish - 0.06 and world.open[door.id], "Blocked passage " .. door.id .. " at " .. walker.x .. " " .. walker.z .. " side " .. side)
    -- Measure from crossing the threshold. Walking to the end of the approach takes longer than jogging.
    ticks(math.max(0, 96 - crossed))
    assert(world.open[door.id], "Door closed too early " .. door.id)
    assert(layer:trace(sight(0.5), sight(-0.5)) == 1, "Open passage obstructed " .. door.id)
    ticks(120)
    if not door.automatic then
        assert(world.open[door.id] and sim:action(walker, "use"), "Lost manual control " .. door.id)
        ticks(45)
    end
    assert(not world.open[door.id] and layer:blocked(door.x, door.z, Game.radius))
end

-- Stream both shopping streets before counting the island's fixed, independently numbered doors.
local cafe = world.grid:at(0, 0).shops[2].door
world.grid:at(-48, 0)
ticks(1)
local seen, automatic, manual = {}, 0, 0
for _, list in ipairs({world.objects.entrances, world.objects.slidingDoors, world.objects.polizeiDoors, world.objects.motelDoors}) do
    for _, door in pairs(list) do
        if type(door) == "table" then
            assert(not seen[door.id], "Duplicated door ID")
            seen[door.id] = true
            for _, leaf in ipairs(door.leaves) do
                assert(not leaf.object or leaf.object.door, "Moving door entered a static draw group")
            end
            if door.automatic then automatic = automatic + 1 else manual = manual + 1 end
            cross(door, 1)
            cross(door, -1)
        end
    end
end
assert(automatic >= 50 and manual >= 128)

-- Passing, standing and aiming at the frame leave a shop shut. A cell never responds to approach.
stand(cafe, -1, 1)
ticks(36, {x = 1, z = 0})
stand(cafe, 0, 1)
ticks(10, {x = 0, z = 1})
stand(cafe, 0.62, 1)
ticks(8, {x = 0, z = -1})
assert(not world.open[cafe.id])
local cell = world.objects.polizeiDoors[1]
stand(cell, 0, 0.8)
ticks(45, {x = -cell.sin, z = -cell.cos})
assert(not world.open[cell.id])

local other = sim:join(2, "Emil")
local far = sim:join(3, "Fern")
far.x, far.z = 1303, -2413
local function snapshot(player)
    return assert(Protocol.readSnapshot(Protocol.snapshot(sim, player), Game)).open
end

-- A manual opening lasts while the operator waits. A bystander can prevent opening or closing.
stand(cafe, 0, 1.5)
other.x, other.z = 0.55, -0.7
ticks(1)
assert(not sim:action(walker, "use"))
other.x, other.z = 0, -2
local shut = Game.voice.gain(world, walker, other)
assert(shut > 0)
assert(sim:action(walker, "use"))
ticks(300)
assert(world.open[cafe.id] and Game.voice.gain(world, walker, other) > 2 * shut)
assert(snapshot(other)[cafe.id] and not snapshot(far)[cafe.id])
other.x, other.z = 0, -0.12
assert(not sim:action(walker, "use"))
stand(cafe, 0, 3)
ticks(200)
assert(world.open[cafe.id], "Occupied threshold closed")
other.z = -2
ticks(120)
assert(not snapshot(other)[cafe.id])
walker.state.mode = 1
assert(Game.voice.gain(world, walker, other) == 0)
walker.state.mode = 2

-- A new arrival reverses the closer. Eviction must not invalidate a moving collider.
stand(cafe, 0, 1.18)
ticks(1, {x = 0, z = -1})
assert(world.open[cafe.id] and world.doorState[cafe.id].phase < 1)
world.grid:prune({}, 0)
assert(world.grid:at(0, 0).shops[2].door == cafe)
ticks(20)
assert(not world:blocked(0, 0, Game.radius))

-- Render interpolation and camera traces use the same hinge without modifying server collision.
local view = World.new(Game.layout)
local function point(x, z) return {x = x, y = 1.6, z = z} end
local function through() return view:trace(point(0, 1), point(0, -1)) end
Scenery.update(view, 1)
assert(through() < 0.5)
view.open = snapshot(other)
Scenery.update(view, 1.16)
local left = cafe.leaves[1].box
local p = view.poses[left]
assert(math.abs(p.yaw - math.pi/4) < 0.001 and p.z < 0)
assert(math.abs((p.x + 0.92)^2 + p.z^2 - 0.46^2) < 0.001)
assert(view:trace(point(p.x, 0.5), point(p.x, -1)) < 1)
Scenery.update(view, 1.33)
assert(through() == 1 and view:trace(point(-1.3, -0.6), point(0, -0.6)) < 1)
view.open = {}
Scenery.update(view, 1.67)
assert(math.abs(view.poses[left].yaw - math.pi/4) < 0.001)
Scenery.update(view, 2.02)
assert(through() < 0.5 and not world:blocked(0, 0, Game.radius))

-- A manual close wins over the same uninterrupted approach, even if the player keeps walking.
ticks(1, {x = 0, z = -1})
assert(sim:action(walker, "use"))
ticks(5, {x = 0, z = -1})
assert(not world.open[cafe.id])
ticks(45)
assert(sim:action(walker, "use"))
other.x = 2 -- Keep the observer clear of the doorway.
ticks(math.ceil(3 / (Pace.walk * sim.dt)), {x = 0, z = -1})
assert(walker.z < -1.6 and world.open[cafe.id])
ticks(160)
assert(not world.open[cafe.id])

-- The original grille model and its physical box travel together on a timed client.
view.open[cell.id] = true
Scenery.update(view, 2.18)
local pose = view.poses[cell]
assert(math.abs((pose.x-cell.x)*cell.cos - (pose.z-cell.z)*cell.sin - cell.travel/2) < 0.001)
assert(math.abs(cell.object.x - pose.x) + math.abs(cell.object.z - pose.z) < 0.001)
assert(world:blocked(cell.x, cell.z, Game.radius))
view.open[cell.id] = nil
Scenery.update(view, 3)
