local Game = require("games.linden")
local Pace = require("tests.pace")
local Atlas = require("games.linden.island.atlas")
local Beds = require("games.linden.rest.beds")
local Motion = require("games.linden.doors.motion")
local world = require("engine.world").new(Game.layout)
local target = assert(Atlas.targets.gaengeviertel)
local origin = target.origin
local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
local base = world:height(origin.x, origin.z)
local player, other = Game.spawn(1, "Mira"), Game.spawn(2, "Emil")
local players = {player}
Game.prepare(world)
Game.updateDoors(world, players, 0, Game.radius)

local function point(x, z, y)
    return {x = origin.x+c*x+s*z, y = base+(y or 1.6), z = origin.z-s*x+c*z}
end

local function localPoint(p)
    local x, z = p.x-origin.x, p.z-origin.z
    return c*x-s*z, s*x+c*z
end

local function use(verb, item)
    local action, selected = Game.interaction(world, player, players)
    assert(action == verb and selected == item, verb .. " at " .. player.x .. ", " .. player.z)
    assert(Game.action(world, player, players, "use"))
end

local function models()
    local count, lamps, outside = 0, 0, 0
    for id, shape in pairs(world.objects.library) do
        if id:match("^ganghof_") then
            local levels = shape.levels
            assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, id)
            for _, level in ipairs(levels) do assert(level.batches <= 4, id) end
            count = count+1
        end
    end
    for _, site in ipairs(world.objects.venues) do
        if site.target == target then
            local x, z = localPoint(site)
            local w, d = math.abs(c)*site.rx+math.abs(s)*site.rz, math.abs(s)*site.rx+math.abs(c)*site.rz
            assert(math.abs(x)+w <= 23 and z-d >= -40 and z+d <= 1.8, "Quartier extends beyond its plot")
            site.lights({light = function(_, u, y, v, radius, colour, power, open)
                assert(math.abs(u-site.x) < site.rx and math.abs(v-site.z) < site.rz)
                assert(y > base and radius > 0 and colour and power > 0)
                lamps = lamps+1
                if open then outside = outside+1 end
            end})
        end
    end
    assert(count == 34 and lamps == 47 and outside == 25)
end

-- Travel, then follow continuous routes. Use the actual swept movement, also across tile boundaries.
local function path(name, ...)
    for _, goal in ipairs({...}) do
        local p = point(goal[1], goal[2])
        world:move(player, p.x-player.x, p.z-player.z, Game.radius)
        assert(math.abs(player.x-p.x)+math.abs(player.z-p.z) < .001,
            ("%s blocked before %.2f, %.2f"):format(name, goal[1], goal[2]))
    end
end

local function lanes()
    assert(Game.action(world, player, players, "travel:gaengeviertel"))
    assert(Game.location(world, player) == target.name)
    path("Torbogen", {0, 2}, {0, -8.67}, {-5.42, -8.67}, {-5.42, -18.52}, {-14.5, -18.52})
    path("Seilerhof", {-14.5, -19.75}, {-14, -19.75}, {-14, -8.24}, {-12.53, -8.24}, {-12.53, 1.51})
    path("Schlotgang", {11.43, 1.51}, {11.43, -8.65}, {17.51, -8.65}, {17.51, -18.5}, {11.4, -18.5})
    path("Zinkhof", {11.4, -24.3}, {6.05, -24.3}, {6.05, -28.49}, {-4.16, -28.49}, {-4.16, -23.92})
    path("Hofverbindung", {-4.16, -18.55}, {5.62, -18.55}, {5.62, -8.72}, {0, -8.72}, {0, 1.5})
    path("Rückweg", {0, -8.67}, {-5.42, -8.67}, {-5.42, -17.9}, {-4.17, -17.9}, {-4.17, -31.63},
        {-12, -31.63}, {-12, -38.64})
    path("Wäschegang", {-12, -31.63}, {-1.19, -31.63}, {-1.19, -38.88}, {-1.19, -28.49})
    path("Zinngang", {11.46, -28.49}, {11.46, -38.64}, {11.46, -18.54}, {22.49, -18.54})
end

-- Solid sills prevent shortcuts through windows. Check every exterior wall while all doors are closed.
local function perimeter(x1, x2, z1, z2)
    local function blocked(x, z)
        local p = point(x, z)
        assert(world:blocked(p.x, p.z, Game.radius), ("Wall gap at %.2f, %.2f"):format(x, z))
    end
    for i = 0, math.floor(10*(x2-x1)) do
        blocked(x1+i/10, z1)
        blocked(x1+i/10, z2)
    end
    for j = 0, math.floor(10*(z1-z2)) do
        blocked(x1, z1-j/10)
        blocked(x2, z1-j/10)
    end
end

-- Sample the centres of substantial fixtures, away from the adjacent shell colliders.
local function furniture()
    for _, spot in ipairs({
        {-16.619, -23.756}, {-19.915, -28.602}, {-12.435, -22.96}, {-11.17, -29.17},
        {16.772, -21.704}, {21.284, -24.663}, {19.838, -20.387}, {15.035, -28.829},
        {10.131, -33.21}, {8.15, -32.668}, {3.28, -37.94}, {8.254, -38.683},
        {8.412, -26.521}, {-9.121, -15.094}, {20.48, -13.56},
    }) do
        local p = point(spot[1], spot[2])
        assert(world:blocked(p.x, p.z, .12), ("Missing fixture at %.2f, %.2f"):format(unpack(spot)))
    end
end

local function cross(door, side)
    local function spot(distance)
        return {x = door.x+door.sin*distance, y = base+1.6, z = door.z+door.cos*distance}
    end
    local depth = door.automatic and 2 or .74
    local start, a, b = spot(depth*side), spot(.52), spot(-.52)
    player.x, player.z = start.x, start.z
    assert(not world:blocked(start.x, start.z, Game.radius) and world:trace(a, b) < 1, door.id)
    if not door.automatic then
        use("open", door)
        Game.updateDoors(world, players, Motion.opening/2, Game.radius)
        local pose = assert(world.poses[door])
        assert(math.abs((pose.x-door.x)^2+(pose.z-door.z)^2-(door.travel*.5)^2) < .001)
    end
    player.move = {x = -side*door.sin, z = -side*door.cos, run = side < 0}
    local distance
    for _ = 1, Pace.ticks(2*depth, 0, player.move.run) do
        Game.updateDoors(world, players, 1/60, Game.radius)
        Game.step(world, player, player.move, 1/60)
        assert(not world:blocked(player.x, player.z, Game.radius), door.id)
        distance = (player.x-door.x)*door.sin+(player.z-door.z)*door.cos
        if -side*distance >= depth-.06 then break end
    end
    player.move = nil
    assert(-side*distance >= depth-.06 and world:trace(a, b) == 1, "Blocked door " .. door.id)
    if not door.automatic then use("close", door) end
    Game.updateDoors(world, players, 3, Game.radius)
    assert(not world.open[door.id] and world:trace(a, b) < 1)
end

local function doors()
    local all = {}
    for _, door in pairs(world.objects.entrances) do
        local x, z = localPoint(door)
        if math.abs(x) < 23 and z < 0 and z > -40 then all[#all+1] = door end
    end
    assert(#all == 4)
    for _, door in ipairs(world.objects.slidingDoors) do
        if door.object.shape.id == "ganghof_tuer" then all[#all+1] = door end
    end
    assert(#all == 12)
    for _, door in ipairs(all) do
        cross(door, 1)
        cross(door, -1)
    end
    for _, door in ipairs(all) do
        world.open[door.id] = true
        Motion.advance(world, door)
    end
    Game.step(world, player, nil, 1)
end

local shells = {
    {-22.1, -6, -20.95, -30.45},
    {13.35, 22.05, -19.65, -30.95},
    {.55, 10.65, -30.55, -39.25},
}

local function building(p)
    local x, z = localPoint(p)
    for i, bounds in ipairs(shells) do
        if x > bounds[1] and x < bounds[2] and z < bounds[3] and z > bounds[4] then return i end
    end
    return 0
end

-- Check both sides, the occupied pillow and the original return position within each room.
local function sleeping()
    local expected = {
        [1] = {"motel_einzelbett", -11.17, -29.17},
        [3] = {"motel_doppelbett", 3.28, -37.94},
    }
    for _, bed in ipairs(Beds.list(world)) do
        local index = building(bed)
        if index > 0 then
            local spec = assert(expected[index])
            local x, z = localPoint(bed)
            assert(bed.item.shape.id == spec[1] and math.abs(x-spec[2])+math.abs(z-spec[3]) < .001)
            for side = -1, 1, 2 do
                local u, v = bed:point(side*(bed.halfWidth+.41), .15)
                assert(not world:blocked(u, v, Game.radius))
                player.x, player.z = u, v
                use("rest", bed)
                assert(player.state.bed == bed.id and math.abs(bed:localPoint(player)-side*bed.pillow) < .001)
                use("rest")
                assert(player.x == u and player.z == v and not player.state.bed)
            end
            expected[index] = nil
        end
    end
    assert(not next(expected))
end

-- Flood from the arch. Count each interaction only when approached on its own side of the facade.
local function walk()
    local stride, free, queue, seen = 453, {}, {}, {}
    local seats, beds = {[0] = 0, 0, 0, 0}, 0
    for j = -395, 13 do
        for i = -225, 225 do
            local p = point(i/10, j/10)
            if not world:blocked(p.x, p.z, Game.radius) then free[j*stride+i] = p end
        end
    end
    local function visit(index)
        local p = free[index]
        if not p then return end
        queue[#queue+1], free[index] = index, nil
        player.x, player.z = p.x, p.z
        local verb, item = Game.interaction(world, player, players)
        if verb ~= "sit" and verb ~= "rest" then return end
        local index = building(p)
        assert(index == building(item), "Interaction through a window")
        if seen[item] then return end
        seen[item] = true
        use(verb, item)
        other.x, other.z = p.x, p.z
        assert(select(2, Game.interaction(world, other, {player, other})) ~= item)
        if verb == "sit" then
            seats[index] = seats[index]+1
            assert(player.seatObject == item.object and math.cos(player.yaw-item.object.yaw) < -.999)
            use("stand")
        else
            beds = beds+1
            assert(player.state.bed == item.id)
            use("rest")
        end
        assert(player.x == p.x and player.z == p.z)
    end
    visit(10*stride)
    local head = 1
    while head <= #queue do
        local i = queue[head]
        visit(i+1)
        visit(i-1)
        visit(i+stride)
        visit(i-stride)
        head = head+1
    end
    local _, pocket = next(free)
    if pocket then error(("Isolated floor at %.2f, %.2f"):format(localPoint(pocket))) end
    assert(beds == 2 and seats[0] == 4 and seats[1] == 13 and seats[2] == 6 and seats[3] == 6,
        ("Found %d beds and %d/%d/%d/%d seats"):format(beds, seats[0], seats[1], seats[2], seats[3]))
end

models()
lanes()
furniture()
for _, bounds in ipairs(shells) do perimeter(unpack(bounds)) end
assert(world:trace(point(-14.5, -19.98), point(-14.5, -22)) < 1)
assert(world:trace(point(-17.69, -19.96), point(-17.69, -21.91)) == 1)
assert(world:trace(point(12.49, -21.38, .52), point(14.03, -21.38, .52)) < 1)
assert(world:trace(point(12.49, -21.38), point(14.03, -21.38)) == 1)
doors()
sleeping()
walk()
print("Checked Gängeviertel paths, three shells, twelve doors, all seats and both beds")
