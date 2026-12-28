local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Beds = require("games.linden.rest.beds")
local Motion = require("games.linden.doors.motion")
local world = require("engine.world").new(Game.layout)
local target = assert(Atlas.targets.moewenhof)
local origin = target.origin
local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
local base = world:height(origin.x, origin.z)
local player, guest = Game.spawn(1, "Mira"), Game.spawn(2, "Emil")
local players = {player}
Game.prepare(world)
Game.updateDoors(world, players, 0, Game.radius)

local flats = {
    {name = "Backbord", edge = -9.75, seats = 5, x = -8.34, z = -6.48},
    {name = "Bernstein", edge = 10.65, seats = 5, x = 8.70, z = -6.98},
    {name = "Schilf", edge = -11.65, seats = 7, x = -9.60, z = -22.39},
    {name = "Weitblick", edge = 12.85, seats = 10, x = 11.42, z = -21.62},
}

local function point(x, z)
    return {x = origin.x+c*x+s*z, y = base+1.6, z = origin.z-s*x+c*z}
end

local function localPoint(p)
    local x, z = p.x-origin.x, p.z-origin.z
    return c*x-s*z, s*x+c*z
end

local function use(verb, item)
    local action, selected = Game.interaction(world, player, players)
    assert(action == verb and selected == item, verb)
    assert(Game.action(world, player, players, "use"))
end

local function checkSite()
    local count = 0
    for id, shape in pairs(world.objects.library) do
        if id:match("^moewenhof_") then
            local levels = shape.levels
            assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, id)
            for _, level in ipairs(levels) do assert(level.batches <= 4, id) end
            count = count+1
        end
    end
    assert(count == 22, count)
    for _, site in ipairs(world.objects.venues) do
        if site.target == target then
            local lights, exterior = 0, 0
            site.lights({light = function(_, x, y, z, range, colour, power, open)
                assert(math.abs(x-site.x) < site.rx and math.abs(z-site.z) < site.rz)
                assert(y > base and range > 0 and colour and power > 0)
                lights = lights+1
                if open then exterior = exterior+1 end
            end})
            assert(lights == 38 and exterior == 5)
            return
        end
    end
    error("Missing Möwenhof venue")
end

-- Sweep closed boundaries, including the glazed bays, private rooms and sliding pockets.
local function walls()
    local function solid(x, z)
        local p = point(x, z)
        assert(world:blocked(p.x, p.z, .04), ("Gap at %.2f, %.2f"):format(x, z))
    end
    for i = -20, 20 do
        solid(i/10, -.15)
        solid(i/10, -23.65)
    end
    for i, flat in ipairs(flats) do
        local side = flat.edge < 0 and -1 or 1
        local front, back, split = 0, 8.4, 4.64
        if i > 2 then front, back, split = 14.2, 23.8, 19.65 end
        for u = 21, math.floor(math.abs(flat.edge)*10)-2 do
            local x = side*u/10
            solid(x, -front-.15)
            solid(x, -back+.15)
            solid(x, -split)
        end
        for v = 3, math.floor((back-front)*10+.5)-3 do
            local z = -front-v/10
            solid(side*2.05, z)
            solid(flat.edge-side*.15, z)
            if z < -split then solid(side*5.38, z) end
        end
    end
    assert(world:trace(point(-12.2, -16.66), point(-10.72, -16.66)) < 1)
    assert(world:trace(point(-10, -11.3), point(10, -11.3)) == 1)
end

local function enter()
    assert(Game.action(world, player, players, "travel:moewenhof"))
    assert(Game.location(world, player) == target.name)
    local a, b = point(0, 1), point(0, -1)
    assert(world:trace(a, b) < 1)
    player.move = {x = -s, z = -c}
    for _ = 1, 420 do
        Game.updateDoors(world, players, 1/60, Game.radius)
        Game.step(world, player, player.move, 1/60)
        if select(2, localPoint(player)) < -2.2 then break end
    end
    player.move = nil
    assert(select(2, localPoint(player)) < -2.2 and world:trace(a, b) == 1)
    Game.updateDoors(world, players, 3, Game.radius)
    assert(world:trace(a, b) < 1)
end

-- Cross every panel, refuse a close on the threshold, then operate it from the other room.
local function doorway(door)
    local function side(k)
        return {x = door.x+k*door.sin, y = base+1.6, z = door.z+k*door.cos}
    end
    local a, b = side(.71), side(-.71)
    assert(not world:blocked(a.x, a.z, Game.radius) and not world:blocked(b.x, b.z, Game.radius))
    player.x, player.z = a.x, a.z
    assert(world:trace(a, b) < 1)
    use("open", door)
    Game.updateDoors(world, players, Motion.opening/2, Game.radius)
    local pose = assert(world.poses[door])
    assert(math.abs((pose.x-door.x)^2+(pose.z-door.z)^2 - (.5*door.travel)^2) < .001)
    Game.updateDoors(world, players, 1, Game.radius)
    assert(world:trace(a, b) == 1)
    world:move(player, door.x-a.x, door.z-a.z, Game.radius)
    assert(not Game.action(world, player, players, "use") and world.open[door.id])
    world:move(player, b.x-door.x, b.z-door.z, Game.radius)
    assert(math.abs(player.x-b.x) + math.abs(player.z-b.z) < .001)
    use("close", door)
    Game.updateDoors(world, players, 1, Game.radius)
    assert(world:trace(a, b) < 1)
    use("open", door)
    Game.updateDoors(world, players, 1, Game.radius)
end

-- No apartment may borrow another's kitchen, bathroom or storage to satisfy the inventory.
local function fittings(flat, front, back)
    local side, present = flat.edge < 0 and -1 or 1, {}
    for _, item in ipairs(world.objects.all) do
        local x, z = localPoint(item)
        if x*side > 2.2 and x*side < math.abs(flat.edge) and z < front and z > back then
            local id = item.shape.id
            assert(not world.dynamic.ids[item], flat.name .. " movable " .. id)
            assert(math.abs(world:height(item.x, item.z)-base) < .001, flat.name .. " uneven floor at " .. id)
            present[id] = true
        end
    end
    for _, id in ipairs({"moewenhof_kueche", "polizei_kuehlschrank", "moewenhof_schrank",
                         "motel_dusche", "motel_waschtisch", "motel_spiegel", "polizei_wc"}) do
        assert(present[id], flat.name .. " missing " .. id)
    end
    assert(present.moewenhof_sofa or present.lichtflut_sofa, flat.name)
    local kitchen, bath = point(side*4.3, front-1.6), point(side*3.6, back+1.9)
    assert(not world:blocked(kitchen.x, kitchen.z, Game.radius), flat.name)
    assert(not world:blocked(bath.x, bath.z, Game.radius), flat.name)
    player.x, player.z = bath.x, bath.z
    local verb, seat = Game.interaction(world, player, players)
    assert(verb == "sit" and seat.object.shape.id == "polizei_wc", flat.name)
end

local function rest(flat)
    for _, bed in ipairs(Beds.list(world)) do
        local x, z = localPoint(bed)
        if math.abs(x-flat.x) + math.abs(z-flat.z) < .001 then
            assert(bed.item.shape.id == (flat == flats[1] and "motel_einzelbett" or "motel_doppelbett"))
            assert(world:blocked(bed.x, bed.z, Game.radius))
            for side = -1, 1, 2 do
                local u, v = bed:point(side*.12, bed.halfLength+.45)
                player.x, player.z = u, v
                use("rest", bed)
                local lane, depth = bed:localPoint(player)
                assert(player.state.bed == bed.id and math.abs(lane-side*bed.pillow) + math.abs(depth) < .001)
                guest.x, guest.z = bed:point(-side*.12, bed.halfLength+.45)
                assert(not Game.action(world, guest, {player, guest}, "use"))
                use("rest")
                assert(player.x == u and player.z == v and not player.standing)
            end
            return
        end
    end
    error("Missing bed in " .. flat.name)
end

local function sit(seat, p)
    assert(not world.dynamic.ids[seat.object], seat.object.shape.id)
    use("sit", seat)
    assert(player.seatObject == seat.object and math.cos(player.yaw-seat.object.yaw) < -.999)
    guest.x, guest.z = p.x, p.z
    assert(select(2, Game.interaction(world, guest, {player, guest})) ~= seat)
    use("stand")
    assert(player.x == p.x and player.z == p.z)
end

-- Flood from the shared hall in 10 cm steps. Include the garden paths, exclude neighbouring streets.
local function walk()
    local stride, free, queue, seats = 300, {}, {}, {}
    local counts = {[0] = 0, 0, 0, 0, 0}
    for j = 1, 237 do
        local left, right = -104, 104
        if j <= 84 then left, right = -97, 106 end
        if j >= 142 then left, right = -116, 128 end
        for i = left, right do
            local p = point(i/10, -j/10)
            if not world:blocked(p.x, p.z, Game.radius) then free[j*stride+i] = p end
        end
    end
    local function visit(index)
        local p = free[index]
        if not p then return end
        queue[#queue+1], free[index] = index, nil
        player.x, player.z = p.x, p.z
        local verb, seat = Game.interaction(world, player, players)
        if verb == "sit" and not seats[seat] then
            sit(seat, p)
            seats[seat] = true
            local x, z = localPoint(seat)
            local number = 0
            if math.abs(x) > 2.2 and (z > -8.4 or z < -14.2) then
                number = (x > 0 and 2 or 1) + (z < -14.2 and 2 or 0)
            end
            counts[number] = counts[number]+1
        end
    end
    visit(20*stride)
    local head = 1
    while head <= #queue do
        local k = queue[head]
        visit(k-1)
        visit(k+1)
        visit(k-stride)
        visit(k+stride)
        head = head+1
    end
    local _, pocket = next(free)
    if pocket then error(("Isolated floor at %.2f, %.2f"):format(localPoint(pocket))) end
    assert(counts[0] == 6)
    for i, flat in ipairs(flats) do
        assert(counts[i] == flat.seats, flat.name)
        fittings(flat, i <= 2 and 0 or -14.2, i <= 2 and -8.4 or -23.8)
        rest(flat)
    end
    return #queue
end

checkSite()
walls()
enter()
local doors = 0
for _, door in ipairs(world.objects.slidingDoors) do
    if door.object.shape.id == "moewenhof_tuer" then
        doorway(door)
        doors = doors+1
    end
end
assert(doors == 12)
Game.step(world, player, nil, 1)
print("PASS Möwenhof, four flats, twelve sliders, 33 seats, four beds, reachable grid points", walk())
