-- Exercise the isolated demo controller and the plain static placement separately.
local Demo = require("games.polizei")
local Doors = require("games.linden.placements.polizei.tueren")
local Walk = require("tests.polizei_walk")
local Custody = {}

local function point(site, x, z)
    return site.x + site.c*x + site.s*z, site.z - site.s*x + site.c*z
end

function Custody.perimeter(world, site)
    local function blocked(x, z)
        local a, b = point(site, x, z)
        assert(world:blocked(a, b, .025), "Gap in custody wing")
    end
    for x = -2.29, 8, .12 do blocked(x, -17.72) end
    for z = -11.33, -17.62, -.12 do
        blocked(-2.2, z)
        if math.abs(z + 12.5) > .80 then blocked(7.88, z) end
        if z < -13.69 then
            blocked(1.18, z)
            blocked(4.5, z)
        end
    end
end

function Custody.openings(world, site)
    local x, z = point(site, 7.88, -12.50)
    local entry = world.objects:group({x = x, z = z, yaw = math.deg(site.yaw) + 90})
    Walk.door(world, entry, 0, 0, 1.60, 2.38)
    for i = -1, 1 do
        Walk.door(world, site, 2.14 + i*3.32, -13.74, 1.32, 2.32)
    end
end

-- This route never enters reception or the duty room.
local function outside(world, site)
    local actor = Demo.spawn(1, "Nora")
    actor.x, actor.z = point(site, 0, 2.5)
    local function go(x, z) Walk.to(world, site, actor, x, z) end
    go(9.2, 2.5)
    go(9.2, -12.5)
    go(6.96, -12.5)
    for i = 1, -1, -1 do
        local x = 2.14 + i*3.32
        go(x, -12.5)
        go(x, -14.91)
        go(x + .55, -14.91)
        go(x + .55, -16.35)
        assert(Demo.action(world, actor, {actor}, "use") and actor.state.sitting)
        assert(Demo.action(world, actor, {actor}, "use") and not actor.state.sitting)
        go(x + .55, -14.91)
        go(x, -14.91)
        go(x, -12.5)
    end
    go(9.2, -12.5)
    go(9.2, 2.5)
    go(0, 2.5)
end

local function crossing(world, door, actor, other)
    local players = {actor, other}
    local x, z = door.x, door.z
    local function use(verb)
        local action, nearest = Demo.interaction(world, actor, players)
        assert(action == verb and nearest == door, "Wrong door interaction")
        return Demo.action(world, actor, players, "use")
    end
    for _, sign in ipairs({1, -1}) do
        local dx, dz = door.sin * sign, door.cos * sign
        actor.x, actor.z = x + dx, z + dz
        other.x, other.z = x - dx, z - dz
        assert(world:blocked(x, z, Demo.radius))
        world:move(actor, -2*dx, -2*dz, Demo.radius)
        assert((actor.x-x)*dx + (actor.z-z)*dz > 0, "Passed a closed grille")
        assert(use("open"))
        assert(not world:blocked(x, z, Demo.radius))
        other.x, other.z = x, z
        assert(not use("close") and world.open[door.id], "Door closed onto another player")
        other.x, other.z = x + dx, z + dz
        actor.x, actor.z = x, z
        assert(not use("close"), "Door closed onto its operator")
        world:move(actor, -dx, -dz, Demo.radius)
        assert(math.abs(actor.x-x+dx) + math.abs(actor.z-z+dz) < .001)
        assert(use("close") and not world.open[door.id])
    end
    assert(use("open"))
    Doors.display(world)
    local dx, dz = door.object.x - x, door.object.z - z
    assert(dx*door.cos - dz*door.sin > door.w and math.abs(dx*door.sin + dz*door.cos) < .001)
end

function Custody.exercise(world, site)
    local doors = world.objects.polizeiDoors
    assert(#doors == 6 and doors[4].object.shape.id == "polizei_aussentuer")
    local actor, other = Demo.spawn(1, "Nora"), Demo.spawn(2, "Emil")
    local queue = Walk.from(world, site, 0, 18)
    Walk.seats(world, queue, 12, Demo)
    for i = 1, 4 do
        local door = doors[i]
        assert(door.id == doors.first + i)
        Walk.access(queue, door.object, .96)
        crossing(world, door, actor, other)
    end
    Custody.openings(world, site)
    outside(world, site)
    queue = Walk.from(world, site, 0, 18)
    Walk.seats(world, queue, 15, Demo)
    for _, item in ipairs(world.objects.all) do
        if item.shape.id == "polizei_sanitaermodul" then Walk.access(queue, item, 1) end
    end
    world.grid:prune({}, 0)
    for i = 1, 4 do
        local door = doors[i]
        assert(not world:blocked(door.x, door.z, Demo.radius))
        assert(world:toggle(door, {}, Demo.radius))
    end
    Doors.display(world)
    assert(not next(world.open))
end

return Custody
