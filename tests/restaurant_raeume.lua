-- Visit both rooms through the main entrance with the game's actual movement and use action.
local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Scenery = require("games.linden.scenery")
local Placement = require("games.linden.workshop.placement")
local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local Rooms = {}

local function at(player, target)
    assert(math.abs(player.x - target.x) + math.abs(player.z - target.z) < 0.001,
           ("Expected %.3f / %.3f, got %.3f / %.3f"):format(target.x, target.z, player.x, player.z))
end

local function line(world, start, finish, y)
    start.y = world:height(start.x, start.z) + y
    finish.y = world:height(finish.x, finish.z) + y
    return world:trace(start, finish)
end

local function seat(world, guest, target, toward)
    local spot = {x = guest.x, z = guest.z}
    assert(Game.action(world, guest, {guest}, "use") and guest.state.sitting)
    at(guest, target)
    local dx, dz = toward.x - guest.x, toward.z - guest.z
    assert(-dx * math.sin(guest.yaw) - dz * math.cos(guest.yaw) > 0.45)
    local other = Game.spawn(2, "Wartend")
    other.x, other.z = spot.x, spot.z
    assert(not Game.action(world, other, {guest, other}, "use"))
    assert(Game.voice.gain(world, guest, other) > 0 and Game.voice.gain(world, other, guest) > 0)
    assert(Game.action(world, guest, {guest}, "use") and not guest.state.sitting)
    at(guest, spot)
    assert(not world:blocked(guest.x, guest.z, Game.radius))
end

function Rooms.walk(world, point)
    local guest = Game.spawn(1, "Gast")
    local start = point(0, 3)
    guest.x, guest.z = start.x, start.z
    local function go(x, z)
        local p = point(x, z)
        world:move(guest, p.x - guest.x, p.z - guest.z, Game.radius)
        at(guest, p)
    end
    go(0, -3.09)
    go(-4.03, -3.09)
    go(-4.03, -5.1)
    go(-9.05, -5.1)
    assert(not Game.interaction(world, guest, {guest}))
    assert(line(world, point(-7, -5.1), point(-8.6, -5.1), 2.08) == 1)
    assert(line(world, point(-7, -5.1), point(-8.6, -5.1), 2.69) < 1)

    local function visit(z, side)
        local x = -9.05
        local outside, inside = z - side * 0.69, z + side * 0.69
        go(x, outside)
        local verb, door = Game.interaction(world, guest, {guest})
        assert(verb == "open" and door.object.shape.id == "restaurant_schiebetuer")
        at(door, point(x, z))
        assert(world:blocked(door.x, door.z, Game.radius))
        assert(line(world, point(x, outside), point(x, inside), 1.65) < 1)
        assert(Game.action(world, guest, {guest}, "use") and world.open[door.id])
        Scenery.update(world)
        at(door.object, point(x - 1.29, z))
        for _, other in ipairs(world.objects.slidingDoors) do
            if other ~= door then
                at(other.object, other)
                assert(world:blocked(other.x, other.z, Game.radius))
            end
        end
        assert(line(world, point(x, outside), point(x, inside), 2.08) == 1)
        assert(line(world, point(x, outside), point(x, inside), 2.46) < 1)
        go(x, z)
        assert(not Game.action(world, guest, {guest}, "use") and world.open[door.id])
        go(x, inside)
        assert(Game.action(world, guest, {guest}, "use") and not world.open[door.id])
        Scenery.update(world)
        at(door.object, door)
        if side > 0 then
            go(x, -2.29)
            seat(world, guest, point(-9.9125, -2.29), point(-10.78, -2.29))
            go(x, -1.41)
        else
            go(x, -8.372)
            go(-8.85, -8.372)
            go(-8.85, -7.86)
            go(-10.578, -7.86)
            seat(world, guest, point(-10.578, -8.927), point(-10.578, -7.86))
            go(x, -7.86)
        end
        assert(world:blocked(door.x, door.z, Game.radius))
        go(x, inside)
        assert(Game.action(world, guest, {guest}, "use") and world.open[door.id])
        go(x, outside)
        assert(Game.action(world, guest, {guest}, "use") and not world.open[door.id])
        go(x, -5.1)
    end
    visit(-3.96, 1)
    visit(-6.24, -1)
    go(-4.03, -5.1)
    go(-4.03, -8.97)
    go(0, -8.97)
    go(0, 3)
end

-- Check the complete kit against roads, travel points and other market fixtures.
local function checkSite(world)
    for _, site in ipairs(world.objects.venues) do
        if site.target.id == "restaurant" then
            for _, item in ipairs(world.objects.all) do
                if math.abs(item.x - site.x) < site.rx and math.abs(item.z - site.z) < site.rz then
                    local issue = Placement.check(world, item, item)
                    assert(not issue, item.shape.id .. " " .. tostring(issue))
                end
            end
            return
        end
    end
    error("Restaurant missing from the market")
end

-- Keep the market bench accessible. Send the open WC door through a real snapshot.
function Rooms.market()
    local sim = Simulation.new(Game)
    local origin = Atlas.targets.restaurant.origin
    local function point(x, z) return {x = origin.x + x, z = origin.z + z} end
    checkSite(sim.world)
    Rooms.walk(sim.world, point)
    local guest = sim:join(1, "Lina")
    local p, q = point(-12, -3.11), point(-12, -5.31)
    guest.x, guest.z = p.x, p.z
    sim.world:move(guest, q.x - p.x, q.z - p.z, Game.radius)
    at(guest, q)
    local entry = point(-9.05, -5.55)
    guest.x, guest.z = entry.x, entry.z
    local verb, door = Game.interaction(sim.world, guest, {guest})
    assert(verb == "open" and sim:action(guest, "use"))
    local snapshot = assert(Protocol.readSnapshot(Protocol.snapshot(sim, guest), Game))
    assert(snapshot.open[door.id])
    for _, station in ipairs(sim.world.objects.polizeiDoors) do assert(not snapshot.open[station.id]) end
end

return Rooms
