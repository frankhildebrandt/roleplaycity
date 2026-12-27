local Game = require("games.linden")
local Scenery = require("games.linden.scenery")
local Protocol = require("engine.protocol")
local Simulation = require("engine.simulation")
local Wing = {}

-- Run the real action, replicated door set and visual update on both sides of each threshold.
local function doorway(world, site, x, direction, id)
    local p, guest = Game.spawn(1, "Nora"), Game.spawn(2, "Tom")
    local people = {p, guest}
    local function point(u, v, height)
        local z = -3.12 + direction * v
        local px, pz = site.x + site.c * u + site.s * z, site.z - site.s * u + site.c * z
        return {x = px, y = world:height(px, pz) + (height or 1.65), z = pz}
    end
    local function walk(u, v)
        local target = point(u, v)
        world:move(p, target.x - p.x, target.z - p.z, Game.radius)
        assert(math.abs(target.x - p.x) + math.abs(target.z - p.z) < .001,
               ("%s blocked near %.2f, %.2f at %.1f°"):format(id, u, v, math.deg(site.yaw)))
    end
    local hall, inside = point(x, 0), point(x, 1.70)
    p.x, p.z = hall.x, hall.z
    local verb, door = Game.interaction(world, p, people)
    assert(verb == "open" and door.object.shape.id == id)
    local function use()
        local ok = Game.action(world, p, people, "use")
        Scenery.update(world)
        return ok
    end
    local function check(open)
        local leaf = door.object
        assert(world:blocked(door.x, door.z, Game.radius) == not open)
        assert((world:trace(hall, inside) == 1) == open)
        local travel = open and 1.289 or 0
        assert(math.abs(leaf.x - door.x - leaf.c * travel) < .001)
        assert(math.abs(leaf.z - door.z + leaf.s * travel) < .001)
        local found = 0
        world:openDoorsNear(hall, 1.4, function(number)
            assert(number == door.id)
            found = found + 1
        end)
        assert(found == (open and 1 or 0))
    end
    check(false)
    assert(use())
    check(true)
    guest.x, guest.z = door.x, door.z
    assert(not use(), "Door closed on another player")
    guest.x, guest.z = hall.x, hall.z
    assert(world:trace(point(x, 0, 3), point(x, 1.70, 3)) < 1)
    for _, offset in ipairs({-.25, .25}) do
        local gap = point(x + offset, 1.12)
        local frame = point(x + 1.24 * offset, 1.12)
        assert(not world:blocked(gap.x, gap.z, Game.radius))
        assert(world:blocked(frame.x, frame.z, Game.radius))
    end
    walk(x, 1.75)
    assert(use())
    check(false)
    assert(use())
    check(true)
    if direction < 0 then
        walk(11.13, 1.75)
        walk(13.11, 1.75)
        walk(13.11, 1.94)
    else
        walk(12.31, 3.28)
        walk(12.49, 3.28)
    end
    assert(use() and p.state.sitting)
    assert(Game.voice.gain(world, p, guest) > 0 and Game.voice.gain(world, guest, p) > 0)
    assert(use() and not p.state.sitting)
    return door.id
end

function Wing.check(world, site)
    local office = doorway(world, site, 10.35, -1, "krankenhaus_buerotuer")
    local washroom = doorway(world, site, 12.31, 1, "polizei_wc_tuer")
    assert(office ~= washroom and world.open[office] and world.open[washroom])
    for _, door in ipairs(world.objects.polizeiDoors or {}) do
        assert(door.id ~= office and door.id ~= washroom)
    end
end

-- The server uses the island plan. The client also has the independent B05 copy.
function Wing.replicate(client, site)
    local sim = Simulation.new(Game)
    local p = sim:join(1, "Nora")
    for _, x in ipairs({10.35, 12.31}) do
        p.x = site.x + site.c * x - site.s * 3.12
        p.z = site.z - site.s * x - site.c * 3.12
        local door = client:nearDoor(p, Game.reach)
        for _, open in ipairs({true, false}) do
            for _ = 1, 8 do sim:step() end
            assert(sim:action(p, "use"))
            local snapshot = Protocol.readSnapshot(Protocol.snapshot(sim, p), Game)
            client.open = snapshot.open
            Scenery.update(client)
            assert(client:blocked(door.x, door.z, Game.radius) == not open)
            local dx, dz = door.object.x - door.x, door.object.z - door.z
            assert((dx * dx + dz * dz > 1) == open)
        end
    end
end

return Wing
