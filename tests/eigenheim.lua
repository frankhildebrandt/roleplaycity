local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Motion = require("games.linden.doors.motion")
local Homes = require("games.linden.placements.eigenheim")
local Objects = require("engine.world.objects")
local world = require("engine.world").new(Game.layout)
local player, guest = Game.spawn(1, "Mira"), Game.spawn(2, "Emil")
local players = {player}
Game.prepare(world)
Game.updateDoors(world, players, 0, Game.radius)

local function use(verb, item)
    local action, selected = Game.interaction(world, player, players)
    assert(action == verb and selected == item, verb)
    assert(Game.action(world, player, players, "use"))
end

-- Look up a seat's parent by placement so that benches along the public road do not count.
local function furniture(id, p)
    for _, item in ipairs(world.objects.all) do
        if item.shape.id == id and math.abs(item.x-p.x)+math.abs(item.z-p.z) < .001 then return item end
    end
    error("Missing " .. id)
end

-- Bound every rotated decoration as well as the shell. Use the actual island for lights and access.
local function inventory(target, plan, point, base)
    local objects = Objects.new(48, function() return 0 end)
    Homes[target.id](objects, {x = 0, z = 0})
    local chairs, seats, beds = {}, 0, 0
    for _, item in ipairs(objects.all) do
        local box, shape = Objects.volume(item, item.shape.bounds), item.shape
        assert(math.abs(box.x)+box.rx <= 16 and box.z-box.rz >= -28 and box.z+box.rz <= 1.8, shape.id)
        local anchor = point(item.x, item.z)
        assert(math.abs(world:height(anchor.x, anchor.z)-base) < .01, "Uneven ground at " .. shape.id)
        if shape.seats then
            chairs[furniture(shape.id, anchor)] = true
            seats = seats + #shape.seats
        end
        if shape.id:match("^eigenheim_.*bett$") then
            beds = beds+1
            local foot = shape.colliders[1].d/2+.45
            for _, u in ipairs({-.12, .12}) do
                local p = point(item.x+u*item.c+foot*item.s, item.z-u*item.s+foot*item.c)
                assert(not world:blocked(p.x, p.z, Game.radius), shape.id .. " foot")
            end
        end
    end
    assert(seats == plan.seats and beds == plan.beds, target.id)
    for name in pairs(objects.library) do
        if name:match("^eigenheim_") then
            local levels = assert(world.objects.library[name], name).levels
            assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, name)
            for _, level in ipairs(levels) do assert(level.batches > 0 and level.batches <= 4, name) end
        end
    end
    for _, site in ipairs(world.objects.venues) do
        if site.target == target then
            local lights, outside = 0, 0
            site.lights({light = function(_, x, y, z, radius, colour, power, open)
                assert(math.abs(x-site.x) <= site.rx and math.abs(z-site.z) <= site.rz)
                assert(y > world:height(x, z) and radius > 0 and colour and power > 0)
                lights = lights+1
                if open then outside = outside+1 end
            end})
            assert(lights == plan.lights and outside == plan.outside, target.id)
            return chairs
        end
    end
    error("Unregistered venue " .. target.id)
end

-- Probe the complete perimeter, including both returns on the L-shaped villa.
local function envelope(point, cottage, base)
    local function sealed(x, z)
        local p = point(x, z)
        assert(math.abs(world:height(p.x, p.z)-base) < .01, ("Uneven foundation at %.2f %.2f"):format(x, z))
        assert(world:blocked(p.x, p.z, Game.radius), ("Wall gap at %.2f %.2f"):format(x, z))
    end
    local width = cottage and 66 or 104
    for i = -width, width do
        sealed(i/10, -.15)
        sealed(i/10, cottage and -10.25 or (i < -10 and -15.45 or -11.65))
    end
    for j = 0, cottage and 104 or 156 do
        sealed(.15-width/10, -j/10)
        sealed((cottage or j <= 118) and width/10-.15 or -1.15, -j/10)
    end
    local window = cottage and 4.25 or 3.33
    assert(world:trace(point(window, .39), point(window, -.53)) == 1)
    assert(world:trace(point(window, .39, .186), point(window, -.53, .186)) < 1)
    assert(world:trace(point(.68, -2.04), point(.68, -2.04, 4.4)) < 1)
end

-- Opening, obstruction by a second player, closing and reopening from the other side.
local function slide(door, base)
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
    assert(math.abs(player.x-b.x)+math.abs(player.z-b.z) < .001)
    guest.x, guest.z = door.x, door.z
    assert(not Game.action(world, player, {player, guest}, "use") and world.open[door.id])
    use("close", door)
    Game.updateDoors(world, players, 1, Game.radius)
    assert(world:trace(a, b) < 1)
    use("open", door)
    Game.updateDoors(world, players, 1, Game.radius)
end

-- Flood from the hall, then from the street. Every seat must be offered by E from a reachable point.
local function walk(point, plan, chairs)
    local stride, free, reached, seats = 320, {}, {}, {}
    local queue, count = {}, 0
    for j = -20, 198 do
        for i = -130, 130 do
            local p = point(i/10, -j/10)
            if not world:blocked(p.x, p.z, Game.radius) then free[j*stride+i] = p end
        end
    end
    local function visit(index)
        local p = free[index]
        if not p then return end
        queue[#queue+1], free[index], reached[index] = index, nil, true
        player.x, player.z = p.x, p.z
        local verb, seat = Game.interaction(world, player, players)
        if verb == "sit" and chairs[seat.object] and not seats[seat] then
            seats[seat], count = true, count+1
            use("sit", seat)
            assert(player.seatObject == seat.object and math.cos(player.yaw-seat.object.yaw) < -.999)
            guest.x, guest.z = p.x, p.z
            assert(select(2, Game.interaction(world, guest, {player, guest})) ~= seat)
            use("stand")
            assert(player.x == p.x and player.z == p.z)
        end
    end
    local function flood(start, destinations)
        local head = #queue+1
        visit(start*stride)
        while head <= #queue do
            local index = queue[head]
            visit(index-1)
            visit(index+1)
            visit(index-stride)
            visit(index+stride)
            head = head+1
        end
        for room, pos in pairs(destinations) do
            assert(reached[pos[1]-pos[2]*stride], room)
        end
    end
    flood(10, plan.rooms)
    assert(count == plan.inside and not reached[-20*stride], count)
    for j = 0, plan.depth do
        for i = -plan.width, plan.width do
            if free[j*stride+i] and (j <= 118 or i <= -10) then
                error(("Isolated floor at %.1f %.1f"):format(i/10, -j/10))
            end
        end
    end
    flood(-20, plan.paths)
    assert(count == plan.seats, count)
end

local function check(id, plan)
    local target = assert(Atlas.targets[id])
    local origin = target.origin
    local angle = math.rad(origin.yaw or 0)
    local c, s = math.cos(angle), math.sin(angle)
    local base = world:height(origin.x, origin.z)
    local function point(x, z, y)
        return {x = origin.x+c*x+s*z, y = base+(y or 1.6), z = origin.z-s*x+c*z}
    end
    local function cross(x, z, direction)
        local a, b = point(x, z+.84), point(x, z-.84)
        assert(world:trace(a, b) < 1)
        player.move = {x = s*direction, z = c*direction}
        local function distance()
            return ((player.x-origin.x)*s+(player.z-origin.z)*c-z)*direction
        end
        for _ = 1, 360 do
            Game.updateDoors(world, players, 1/60, Game.radius)
            Game.step(world, player, player.move, 1/60)
            if distance() >= 2.12 then break end
        end
        player.move = nil
        assert(distance() >= 2.12 and world:trace(a, b) == 1, id .. " threshold")
        Game.updateDoors(world, players, 3, Game.radius)
        assert(world:trace(a, b) < 1)
    end
    local chairs = inventory(target, plan, point, base)
    envelope(point, id == "deichhaus", base)
    assert(Game.action(world, player, players, "travel:" .. id))
    assert(Game.location(world, player) == target.name)
    cross(0, -.15, -1)
    cross(0, -.15, 1)
    local inside = point(plan.x, plan.z+2.17)
    player.x, player.z = inside.x, inside.z
    cross(plan.x, plan.z, -1)
    cross(plan.x, plan.z, 1)
    local doors = 0
    for _, door in ipairs(world.objects.slidingDoors) do
        if door.object.shape.id == plan.panel then
            slide(door, base)
            doors = doors+1
        end
    end
    assert(doors == plan.doors, doors)
    walk(point, plan, chairs)
end

-- Coordinates for the reachability checks are in decimetres in the house frame.
check("deichhaus", {
    panel = "eigenheim_kassette", doors = 3, width = 66, depth = 104, x = 3.04, z = -10.25,
    seats = 13, inside = 9, beds = 2, lights = 18, outside = 6,
    rooms = {kitchen = {47, -24}, sitting = {31, -71}, bedroom = {-43, -21}, study = {-34, -73}, shower = {-12, -93}},
    paths = {west = {-77, -56}, east = {78, -56}, court = {30, -133}, orchard = {4, -172}},
})
check("kuestenvilla", {
    panel = "eigenheim_furniertuer", doors = 5, width = 104, depth = 156, x = 2.5, z = -11.65,
    seats = 23, inside = 17, beds = 3, lights = 36, outside = 13,
    rooms = {island = {85, -34}, fireplace = {87, -85}, library = {-26, -92}, cabin = {-73, -35},
        guest = {-84, -77}, suite = {-39, -119}, bath = {-86, -131}, shower = {-30, -11}},
    paths = {east = {122, -66}, west = {-115, -77}, shade = {59, -156}, deck = {24, -182}},
})
print("Checked both homes, four thresholds, eight sliding doors, all rooms, garden paths and 36 seats")

-- Static lights stay in the fixture cache. Only loaded fires should pulse each frame.
local Lamps = require("games.linden.placements.lamps")
local lighting = require("games.linden.placements.eigenheim.lighting")
local function fixture(id)
    return {shape={id=id}, x=0, y=0, z=0, scale=1, c=1, s=0}
end
local powers = {}
local renderer = {light=function(_,x,y,z,range,color,power)
    assert(color and power>0)
    powers[#powers+1] = power
end}
Lamps.collectFires(renderer)
lighting({fixture("eigenheim_deckenlicht"),fixture("eigenheim_kaminwand")},1)(renderer)
assert(#powers==1)
Lamps.flicker(renderer,0)
Lamps.flicker(renderer,0.2)
assert(#powers==3 and powers[2]~=powers[3])
Lamps.collectFires(renderer)
Lamps.flicker(renderer,0.4)
assert(#powers==3)
