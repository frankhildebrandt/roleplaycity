local Game = require("games.linden")
local target = assert(require("games.linden.island.atlas").targets.speicher)
local world = require("engine.world").new(Game.layout)
local player, guest = Game.spawn(1, "Mira"), Game.spawn(2, "Emil")
local players = {player}
local origin = target.origin
local angle = math.rad(origin.yaw)
local c, s = math.cos(angle), math.sin(angle)
local floor = world:height(origin.x, origin.z)
Game.prepare(world)
Game.updateDoors(world, players, 0, Game.radius)

-- Use positive interior depth in the test plan regardless of the island orientation.
local function point(x, depth, y)
    return {x = origin.x + c*x - s*depth, z = origin.z - s*x - c*depth, y = floor + (y or 1.61)}
end

local function solid(x, depth)
    local p = point(x, depth)
    assert(world:blocked(p.x, p.z, Game.radius), ("Gap at %.2f / %.2f"):format(x, depth))
end

local function use(verb)
    local actual, item = Game.interaction(world, player, players)
    assert(actual == verb, ("Expected %s, got %s"):format(verb, tostring(actual)))
    assert(Game.action(world, player, players, "use"))
    return item
end

local function assets()
    local count, lights, missing = 0, 0, {}
    for name, shape in pairs(world.objects.library) do
        if name:match("^speicher_") then
            local levels = shape.levels
            assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, name)
            for _, level in ipairs(levels) do assert(level.batches <= 3, name) end
            count = count + 1
            missing[name] = true
        end
    end
    for _, site in ipairs(world.objects.venues) do
        if site.target == target then
            site.lights({light = function(_, x, y, z, range, colour, power)
                assert(math.abs(x-site.x) < site.rx and math.abs(z-site.z) < site.rz)
                assert(y > floor and range > 0 and colour and power > 0)
                lights = lights + 1
            end})
        end
    end
    assert(count == 18 and lights == 30)
    for _, id in ipairs({"regie", "mix", "mikro", "drums", "keys", "amp", "gitarre", "rack", "kamera", "softbox"}) do
        missing["ton_" .. id] = true
    end
    for _, item in ipairs(world.objects.all) do
        local x, z = item.x-origin.x, item.z-origin.z
        local depth = -s*x-c*z
        if math.abs(c*x-s*z) < 13 and depth > -1.8 and depth < 22 then missing[item.shape.id] = nil end
    end
    assert(not next(missing), next(missing))
end

local function entrance()
    for i = -124, 124 do
        solid(i/10, 0)
        solid(i/10, 21.46)
    end
    for j = 0, 215 do
        solid(-12.48, j/10)
        solid(12.48, j/10)
    end
    assert(world:trace(point(0, 4), point(0, 4, 5)) < 1)
    assert(world:trace(point(0, -1), point(0, 1)) < 1)
    assert(Game.action(world, player, players, "travel:speicher"))
    player.move = {x = -s, z = -c}
    for _ = 1, 420 do
        Game.updateDoors(world, players, 1/60, Game.radius)
        Game.step(world, player, player.move, 1/60)
        if -s*(player.x-origin.x)-c*(player.z-origin.z) >= 2.4 then break end
    end
    player.move = nil
    assert(-s*(player.x-origin.x)-c*(player.z-origin.z) >= 2.4, "Automatic entrance blocked")
    assert(world:trace(point(0, -1), point(0, 1)) == 1)
    Game.updateDoors(world, players, 3, Game.radius)
    solid(0, 0)
end

-- Real sightlines between control, live floor and booth, with solid sills and lintels.
local function window(x, d, dx, dd)
    solid(x, d)
    for _, y in ipairs({.6, 1.6, 3.04}) do
        local clear = world:trace(point(x-dx, d-dd, y), point(x+dx, d+dd, y)) == 1
        assert(clear == (y == 1.6), "Invalid studio sightline")
    end
end

-- Follow the door from the hall, step across and close from the other side.
local function cross(front, back)
    assert(world:trace(front, back) < 1)
    player.x, player.z = front.x, front.z
    assert(not world:blocked(player.x, player.z, Game.radius))
    local door = use("open")
    assert(door.object.shape.id == "speicher_tuer")
    Game.updateDoors(world, players, .16, Game.radius)
    assert(world.doorState[door.id].phase > 0 and world.doorState[door.id].phase < 1)
    Game.updateDoors(world, players, .5, Game.radius)
    assert(world:trace(front, back) == 1)
    world:move(player, back.x-front.x, back.z-front.z, Game.radius)
    assert(math.abs(player.x-back.x) + math.abs(player.z-back.z) < .001)
    assert(use("close") == door)
    Game.updateDoors(world, players, 1, Game.radius)
    assert(world:trace(front, back) < 1)
end

-- Flood from both sides of the ten actual doorways. A leak joins two seeds, a pocket leaves a cell.
local function rooms()
    local stride, free, seats = 248, {}, {}
    for j = 1, 212 do
        for i = -123, 123 do
            local p = point(i/10, j/10)
            if not world:blocked(p.x, p.z, Game.radius) then free[j*stride+i] = p end
        end
    end
    local function fill(seed)
        local head, queue = 1, {}
        local function visit(index)
            local p = free[index]
            if not p then return end
            queue[#queue+1], free[index] = index, nil
            player.x, player.z = p.x, p.z
            local verb, seat = Game.interaction(world, player, players)
            if verb == "sit" and not seats[seat] then
                seats[seat] = true
                use("sit")
                assert(player.seatObject == seat.object and math.cos(player.yaw-seat.object.yaw) < -.999)
                guest.x, guest.z = p.x, p.z
                assert(select(2, Game.interaction(world, guest, {player, guest})) ~= seat)
                use("stand")
                assert(player.x == p.x and player.z == p.z)
            end
        end
        assert(free[seed], "Blocked threshold or leaking partition")
        visit(seed)
        while head <= #queue do
            local index = queue[head]
            visit(index-1)
            visit(index+1)
            visit(index-stride)
            visit(index+stride)
            head = head+1
        end
    end
    local function cell(x, depth)
        return math.floor(10*x+.5) + stride*math.floor(10*depth+.5)
    end
    fill(cell(0, 1))
    local function door(x, depth, dx, dd)
        assert(not free[cell(x-dx, depth-dd)], "Unreachable door")
        cross(point(x-dx, depth-dd), point(x+dx, depth+dd))
        fill(cell(x+dx, depth+dd))
    end
    for _, x in ipairs({-10.3, -5.3, 7.12, 10.22}) do door(x, 5.5, 0, -.7) end
    for _, x in ipairs({-10.92, -3.22, 3.22, 9.32}) do door(x, 8.2, 0, .7) end
    for _, sign in ipairs({-1, 1}) do door(1.45*sign, 15.25, .7*sign, 0) end
    assert(not next(free), "Isolated floor area")
    local count, toilets = 0, 0
    for seat in pairs(seats) do
        count = count+1
        if seat.object.shape.id == "polizei_wc" then toilets = toilets+1 end
    end
    assert(count == 21 and toilets == 2)
end

assets()
entrance()
window(-5, 13.9, 0, .57)
window(-10, 13.9, 0, .57)
window(-8.45, 11.1, .57, 0)
rooms()
print("Checked Speicher 7, ten rooms, three sight windows and twenty-one usable seats")
