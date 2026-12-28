local Game = require("games.linden")
local Pace = require("tests.pace")
local Atlas = require("games.linden.island.atlas")
local Motion = require("games.linden.doors.motion")
local world = require("engine.world").new(Game.layout)
local player = Game.spawn(1, "Mira")
local players = {player}
local target = assert(Atlas.targets.lichtflut)
local origin = target.origin
local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
local base = world:height(origin.x, origin.z)
Game.prepare(world)
Game.updateDoors(world, players, 0, Game.radius)

local function point(x, z, y)
    return {x = origin.x+c*x+s*z, y = base+(y or 1.6), z = origin.z-s*x+c*z}
end

local function use(verb, item)
    local action, selected = Game.interaction(world, player, players)
    assert(action == verb and selected == item, verb)
    assert(Game.action(world, player, players, "use"))
end

local function checkModels()
    local count = 0
    for id, shape in pairs(world.objects.library) do
        if id:match("^lichtflut_") then
            local levels = shape.levels
            assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, id)
            for _, level in ipairs(levels) do assert(level.batches <= 3, id) end
            count = count+1
        end
    end
    assert(count == 14)
    for _, site in ipairs(world.objects.venues) do
        if site.target == target then
            local gear = {}
            for _, item in ipairs(world.objects.all) do
                if math.abs(item.x-site.x) < site.rx and math.abs(item.z-site.z) < site.rz then
                    gear[item.shape.id] = true
                end
            end
            for _, id in ipairs({"regie", "mix", "mikro", "drums", "keys", "amp", "gitarre", "rack", "kamera", "softbox"}) do
                assert(gear["ton_" .. id], id)
            end
            local lights, exterior = 0, 0
            site.lights({light = function(_, x, y, z, range, colour, power, open)
                assert(math.abs(x-site.x) < site.rx and math.abs(z-site.z) < site.rz)
                assert(y > world:height(x, z) and range > 0 and colour and power > 0)
                lights = lights + 1
                if open then exterior = exterior + 1 end
            end})
            assert(lights == 31 and exterior == 2, lights)
            return
        end
    end
    error("Missing Lichtflut venue")
end

local function enter()
    local function solid(x, z)
        local p = point(x, z)
        assert(world:blocked(p.x, p.z, Game.radius), ("Exterior gap at %.2f, %.2f"):format(x, z))
    end
    for i = -128, 128 do
        solid(i/10, -.15)
        solid(i/10, -22.65)
    end
    for j = 0, 227 do
        solid(-12.85, -j/10)
        solid(12.85, -j/10)
    end
    assert(Game.action(world, player, players, "travel:lichtflut"))
    assert(Game.location(world, player) == target.name)
    local a, b = point(0, 1), point(0, -1)
    assert(world:trace(a, b) < 1)
    player.move = {x = -s, z = -c}
    for _ = 1, Pace.ticks(origin.x - player.x - 2.2*s, origin.z - player.z - 2.2*c) do
        Game.updateDoors(world, players, 1/60, Game.radius)
        Game.step(world, player, player.move, 1/60)
        if (origin.x-player.x)*s + (origin.z-player.z)*c >= 2.2 then break end
    end
    player.move = nil
    assert((origin.x-player.x)*s + (origin.z-player.z)*c >= 2.2 and world:trace(a, b) == 1)
    Game.updateDoors(world, players, 3, Game.radius)
    assert(world:trace(a, b) < 1)
end

-- Toggle from both sides of each interior pocket, then leave all eleven open for the walk.
local function doorway(door)
    local function side(k)
        return {x = door.x+k*door.sin, y = base+1.6, z = door.z+k*door.cos}
    end
    local a, b = side(.74), side(-.74)
    assert(not world:blocked(a.x, a.z, Game.radius) and not world:blocked(b.x, b.z, Game.radius))
    player.x, player.z = a.x, a.z
    assert(world:trace(a, b) < 1)
    use("open", door)
    Game.updateDoors(world, players, Motion.opening/2, Game.radius)
    local pose = assert(world.poses[door])
    assert(math.abs((pose.x-door.x)^2+(pose.z-door.z)^2 - (.5*door.travel)^2) < .001)
    Game.updateDoors(world, players, 1, Game.radius)
    assert(world:trace(a, b) == 1)
    world:move(player, b.x-a.x, b.z-a.z, Game.radius)
    assert(math.abs(player.x-b.x) + math.abs(player.z-b.z) < .001)
    use("close", door)
    Game.updateDoors(world, players, 1, Game.radius)
    assert(world:trace(a, b) < 1)
    use("open", door)
    Game.updateDoors(world, players, 1, Game.radius)
end

-- A ten-centimetre search visits every free position from reception, including all seat approaches.
local function walk()
    local stride, free, seats = 257, {}, {}
    local other = Game.spawn(2, "Emil")
    for j = 1, 225 do
        for i = -127, 127 do
            local p = point(i/10, -j/10)
            if not world:blocked(p.x, p.z, Game.radius) then free[j*stride+i] = p end
        end
    end
    local count, queue, head = 0, {}, 1
    local function visit(index)
        local p = free[index]
        if not p then return end
        queue[#queue+1], free[index] = index, nil
        player.x, player.z = p.x, p.z
        local verb, seat = Game.interaction(world, player, players)
        if verb == "sit" and not seats[seat] then
            seats[seat], count = true, count+1
            use("sit", seat)
            assert(player.seatObject == seat.object and math.cos(player.yaw-seat.object.yaw) < -.999)
            other.x, other.z = p.x, p.z
            assert(select(2, Game.interaction(world, other, {player, other})) ~= seat)
            use("stand")
            assert(player.x == p.x and player.z == p.z)
        end
    end
    visit(10*stride)
    while head <= #queue do
        local index = queue[head]
        visit(index-1)
        visit(index+1)
        visit(index-stride)
        visit(index+stride)
        head = head+1
    end
    local _, pocket = next(free)
    if pocket then error(("Isolated floor at %.2f, %.2f"):format(pocket.x, pocket.z)) end
    assert(count == 25, count)
end

checkModels()
enter()
for _, x in ipairs({-8.75, -3.2}) do
    assert(world:trace(point(x, -13), point(x, -14.6)) == 1)
    assert(world:trace(point(x, -13, .52), point(x, -14.6, .52)) < 1)
end
assert(world:trace(point(-5.4, -11.9), point(-4.2, -11.9)) == 1)
assert(world:trace(point(7, -18), point(7, -18, 5)) == 1)
assert(world:trace(point(7, -18), point(7, -18, 6)) < 1)
local doors = 0
for _, door in ipairs(world.objects.slidingDoors) do
    if door.object.shape.id == "lichtflut_tuer" then
        doorway(door)
        doors = doors + 1
    end
end
assert(doors == 11)
walk()
print("Checked Lichtflut entrance, eleven interior doors, studio sightlines and all seats")
