local loaded = package.loaded["games.linden"]
local Studios = require("games.linden.tattoos.studios")
assert(package.loaded["games.linden"] == loaded, "Studio lookup must be independent of game startup")

local Game = require("games.linden")
local Pace = require("tests.pace")
local Atlas = require("games.linden.island.atlas")
local world = require("engine.world").new(Game.layout)
local player = Game.spawn(1, "Mira")
local players = {player}
Game.prepare(world)
Game.updateDoors(world, players, 0, Game.radius)

-- Check the imported assets and lights from the island layout, including the rotated shop.
for name, shape in pairs(world.objects.library) do
    if name:match("^tattoo_") then
        local levels = shape.levels
        assert(#levels == 3 and levels[1].triangles > levels[2].triangles
            and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, name)
        for _, level in ipairs(levels) do assert(level.batches <= 4, name) end
    end
end
for _, site in ipairs(world.objects.venues) do
    if site.target.service == "tattoo" then
        local count = 0
        site.lights({light = function(_, x, y, z, range, colour, power)
            assert(math.abs(x-site.x) < site.rx and math.abs(z-site.z) < site.rz)
            assert(y > world:height(x, z) and range > 0 and colour and power > 0)
            count = count + 1
        end})
        assert(count == 8)
    end
end

local function use(verb)
    assert(Game.interaction(world, player, players) == verb, verb)
    assert(Game.action(world, player, players, "use"))
end

-- Flood the actual walkable floor from the two doors, with both panels shut. Every usable
-- point must belong to one room, and every seat must have a reachable standing position.
local function rooms(studio, id)
    local free, seats = {}, {}
    local other = Game.spawn(2, "Emil")
    local width = math.ceil(studio.halfWidth * 10)
    local stride = 2*width + 3
    for j = 1, 101 do
        for i = -width, width do
            local x, z = studio.x + i/10, studio.z - studio.side*j/10
            if not world:blocked(x, z, Game.radius) then
                free[j*stride + i] = {x = x, z = z}
            end
        end
    end
    local function walk(start, service)
        local queue, head = {}, 1
        local function visit(index)
            local p = free[index]
            if not p then return end
            queue[#queue+1], free[index] = index, nil
            assert(Studios.at(p) == service, "Access through a closed partition")
            player.x, player.z = p.x, p.z
            local verb, seat = Game.interaction(world, player, players)
            if verb == "sit" and not seats[seat] then
                seats[seat] = true
                use("sit")
                assert(player.seatObject == seat.object and Studios.at(player) == service)
                assert(math.cos(player.yaw - player.seatObject.yaw) < -.999)
                other.x, other.z = p.x, p.z
                assert(select(2, Game.interaction(world, other, {player, other})) ~= seat)
                use("stand")
                assert(player.x == p.x and player.z == p.z)
            end
        end
        assert(free[start], "Blocked doorway")
        visit(start)
        while head <= #queue do
            local index = queue[head]
            visit(index - 1)
            visit(index + 1)
            visit(index - stride)
            visit(index + stride)
            head = head + 1
        end
    end
    walk(10*stride, id)
    walk(80*stride + width - 27, nil)
    assert(not next(free), "Isolated pocket inside " .. studio.name)
    local count, chairs, toilets = 0, 0, 0
    for seat in pairs(seats) do
        count = count + 1
        if seat.object.shape.id == "tattoo_stuhl_" .. studio.id then chairs = chairs + 1 end
        if seat.object.shape.id == "polizei_wc" then toilets = toilets + 1 end
    end
    assert(chairs == (id == 1 and 2 or 1) and toilets == 1 and count == chairs + 4)
end

local function visit(studio, id)
    local s, w = studio.side, studio.halfWidth
    local target = assert(Atlas.targets[studio.id])
    assert(target.service == "tattoo" and target.name == studio.name)
    local centre = Studios.center(id)
    assert(Studios.at(centre) == id and not world:blocked(centre.x, centre.z, Game.radius))
    assert(Game.location(world, centre) == studio.name and math.cos(centre.yaw) == s)
    centre.floor = 1
    assert(not Studios.at(centre) and Studios.center(id).floor == 0)
    local function point(x, depth, y)
        return {x = studio.x + x, y = world:height(studio.x, studio.z) + (y or 1.6), z = studio.z - s*depth}
    end
    local function solid(x, depth)
        local p = point(x, depth)
        assert(world:blocked(p.x, p.z, Game.radius), studio.id .. " gap " .. x .. "/" .. depth)
    end
    assert(not Studios.at(point(0, .3)) and not Studios.at(point(0, 10.1)))
    assert(not Studios.at(point(-w, 3)) and not Studios.at(point(w, 3)))
    assert(not Studios.at(point(w-3.8, 6.94)) and Studios.at(point(w-3.81, 6.94)) == id)
    for i = -math.floor(w*10), math.floor(w*10) do
        solid(i/10, .15)
        solid(i/10, 10.25)
    end
    for i = 0, 104 do
        solid(-w-.15, i/10)
        solid(w+.15, i/10)
    end
    assert(world:trace(point(0, 4.8), point(0, 4.8, 4)) < 1)
    assert(world:trace(point(0, -1), point(0, 1)) < 1)
    assert(Game.action(world, player, players, "travel:" .. studio.id))
    assert(not Studios.at(player) and Game.location(world, player) == studio.name)
    player.move = {x = 0, z = -s}
    for _ = 1, Pace.ticks(0, studio.z - player.z - 2.2*s) do
        Game.updateDoors(world, players, 1/60, Game.radius)
        Game.step(world, player, player.move, 1/60)
        if (studio.z - player.z)*s >= 2.2 then break end
    end
    assert(Studios.at(player) == id and world:trace(point(0, -1), point(0, 1)) == 1)
    player.move = nil
    Game.updateDoors(world, players, 3, Game.radius)
    solid(0, .15)

    local x = w - 2.68
    local a, b = point(x, 6.36), point(x, 7.82)
    player.x, player.z = a.x, a.z
    assert(Studios.at(player) == id and world:trace(a, b) < 1)
    use("open")
    Game.updateDoors(world, players, 1, Game.radius)
    assert(world:trace(a, b) == 1)
    world:move(player, 0, b.z - a.z, Game.radius)
    assert(math.abs(player.z - b.z) < .001 and not Studios.at(player))
    use("close")
    Game.updateDoors(world, players, 1, Game.radius)
    assert(world:trace(a, b) < 1)
    rooms(studio, id)
end

for id, studio in ipairs(Studios) do visit(studio, id) end
assert(#Studios == 2 and not Studios.center(3))
print("Checked both tattoo studios, doors, walkable rooms and eleven usable seats")

-- Walk straight in from the island destination, ending on the public side of the counter.
assert(Game.action(world, player, players, "travel:krankenhaus"))
assert(not Studios.clinic(player))
player.move = {x=0,z=-1}
for tick = 1, 420 do
    Game.updateDoors(world, players, 1/60, Game.radius)
    Game.step(world, player, player.move, 1/60, Game.radius)
    if Studios.clinic(player) then break end
end
assert(Studios.clinic(player) and Studios.ready(player))
assert(not Studios.at(player) and not world:blocked(player.x,player.z,Game.radius))
for _, point in ipairs({{-140,-122,0}, {-140,-124,1}, {-140,-126,0}, {-138,-124,0}}) do
    assert(not Studios.clinic({x=point[1],z=point[2],state={floor=point[3]}}))
end
