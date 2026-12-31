-- Walk the actual courtyard with the same input path as the client and the server.
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Pace = require("tests.pace")

local function frame(origin, yaw)
    local c, s = math.cos(yaw), math.sin(yaw)
    return function(x, z)
        return origin.x+c*x+s*z, origin.z-s*x+c*z
    end
end

local function route(world, origin, guest, run)
    local dt = run and 1/20 or 1/60
    local stride = (run and Pace.run or Pace.walk)*dt
    local function height()
        return Levels.view(world, guest.state.floor):height(guest.x, guest.z)
    end
    return function(x, z, floor)
        for _ = 1, Pace.ticks(x-guest.x, z-guest.z, run) do
            local dx, dz = x-guest.x, z-guest.z
            local distance = math.sqrt(dx*dx+dz*dz)
            if distance < .00001 then break end
            local divisor, before = math.max(distance, stride), height()
            Game.step(world, guest, {x = dx/divisor, z = dz/divisor, run = run}, dt)
            assert(math.abs(height()-before) <= stride*.61+.001, "Height discontinuity")
            if guest.speed < .0001 then break end
        end
        assert(math.abs(x-guest.x)+math.abs(z-guest.z) < .001,
            ("Blocked at %.3f,%.3f heading to %.3f,%.3f (floor %d, yaw %d)"):format(
                guest.x-origin.x, guest.z-origin.z, x-origin.x, z-origin.z, floor, origin.yaw or 0))
        assert(guest.state.floor == floor, "Unexpected floor " .. guest.state.floor)
    end
end

local function room(world, walk, guest, floor, index, anchor)
    local level = Levels.view(world, floor)
    local function go(x, z)
        local a, b = anchor(x, z)
        walk(a, b, floor)
    end
    local function solid(x, z)
        local a, b = anchor(x, z)
        assert(level:blocked(a, b, Game.radius), ("Room %d obstacle %.2f/%.2f"):format(index, x, z))
    end
    local function rest()
        local verb, bed = Game.interaction(world, guest, {guest})
        assert(verb == "rest" and bed, "Unreachable bed in " .. (index + 10*floor))
        local x, z = guest.x, guest.z
        assert(Game.action(world, guest, {guest}, "use") and guest.state.bed == bed.id)
        assert(Game.action(world, guest, {guest}, "use") and not guest.state.bed)
        assert(guest.x == x and guest.z == z and guest.state.floor == floor)
        return bed
    end
    local function point(x, z, h)
        local a, b = anchor(x, z)
        return {x = a, y = level:height(a, b) + (h or 1.6), z = b}
    end
    local door = -1.52
    go(door, 1.605)
    go(door, .871)
    local verb, leaf = Game.interaction(world, guest, {guest})
    assert(verb == "open" and leaf.number == index+10*floor, "Wrong room door")
    assert(level:trace(point(door, 1), point(door, -1), .19) < 1)
    assert(Game.action(world, guest, {guest}, "use") and world.open[leaf.id])
    assert(level:trace(point(door, 1), point(door, -1), .19) == 1)
    assert(level:trace(point(door, 1, 2.71), point(door, -1, 2.71)) < 1)
    assert(level:trace(point(1, 1), point(1, -1)) < 1)
    assert(level:trace(point(0, -2.05), point(0, -2.05, 4)) < 1)
    solid(-2.118, -.62)
    solid(-2.145, -2.545)
    solid(-2.145, -3.775)
    solid(-.131, -5.85)
    solid(-.75, -6.595)
    solid(-2.138, -5.052)
    solid(2.55, -3.3)
    go(door, 0)
    go(door, -1.79)
    local a, b = anchor(door, 0)
    local other = {id = guest.id+1, x = a, z = b, state = {floor = floor}}
    assert(not Game.action(world, guest, {guest, other}, "use") and world.open[leaf.id], "The door hit a bystander")
    assert(Game.action(world, guest, {guest}, "use") and not world.open[leaf.id])
    go(door, -2.125)
    go(-1.165, -2.125)
    go(-1.165, -3.775)
    go(-1.165, -5.73)
    go(-1.585, -5.817)
    go(-1.927, -6.128)
    go(-1.927, -6.448)
    go(-1.927, -6.128)
    go(-1.585, -5.817)
    go(-1.165, -5.73)
    go(-1.165, -2.125)
    go(.01, -2.125)
    local twin = index == 2 or index == 4 or index == 7 or index == 9
    go(twin and .956 or .927, -1.844)
    assert(Game.interaction(world, guest, {guest}) == "sit", "Unreachable armchair")
    go(.01, -2.125)
    if twin then
        solid(1.295, -3.08)
        solid(1.295, -5.91)
        go(-.32, -2.125)
        go(-.32, -4.06)
        go(.761, -4.06)
        local front = rest()
        go(1.36, -4.58)
        assert(rest() ~= front)
        go(.761, -4.06)
        go(-.32, -4.06)
        go(-.32, -2.125)
    else
        solid(.96, -5.82)
        go(.96, -4.1)
        rest()
        if index == 1 or index == 10 then
            for _, z in ipairs({-4.061, -3.311, -2.621}) do
                solid(2.075, z)
                go(1.21, z)
            end
        end
        go(.96, -2.125)
    end
    go(door, -2.125)
    go(door, -1.79)
    assert(Game.action(world, guest, {guest}, "use") and world.open[leaf.id])
    go(door, .871)
    assert(Game.action(world, guest, {guest}, "use") and not world.open[leaf.id])
    go(door, 1.605)
end

-- Start at a doorway-independent point on the walk so the entire route is continuous.
local function tour(world, walk, guest, floor, point, yaw)
    local function visit(i, x, z, angle)
        local a, b = point(x, z)
        local anchor = frame({x = a, z = b}, angle+yaw)
        room(world, walk, guest, floor, i, anchor)
    end
    local a, b = point(-1.395, -2.775)
    walk(a, b, floor)
    for i = 3, 1, -1 do visit(i, -3, 11.37-(i-.5)*5.25, math.pi/2) end
    walk(a, b, floor)
    for i = 4, 7 do visit(i, 3+(i-3.5)*5.25, -4.38, 0) end
    a, b = point(22.395, -2.775)
    walk(a, b, floor)
    for i = 8, 10 do visit(i, 24, -4.38+(i-7.5)*5.25, -math.pi/2) end
    walk(a, b, floor)
end

return function(world, origin, run, visitor)
    local yaw = math.rad(origin.yaw or 0)
    local point = frame(origin, yaw)
    local guest = visitor or Game.spawn(1, "Nora")
    if not visitor then guest.x, guest.z = point(0, 10) end
    local walk = route(world, origin, guest, run)
    local function go(x, z, floor)
        local a, b = point(x, z)
        walk(a, b, floor)
    end
    local function visit(x, z, floor)
        go(x, z, floor)
        local layer = Levels.view(world, floor)
        local y = layer:height(guest.x, guest.z) - world:height(guest.x, guest.z)
        local state = Game.state.decode(Game.state.encode(guest.state))
        assert(state.floor == floor)
        assert(math.abs(y-(floor == 3 and 1.92 or floor*3.84)) < .001)
        if visitor then
            local suffix = ({[0] = "", " · 1. OG", [3] = " · Treppe"})[floor]
            assert(Game.location(world, guest) == "Motel Strandläufer" .. suffix)
            local returning = Game.spawn(3, "Nora")
            assert(Game.profile.restore(world, returning, {}, Game.profile.encode(guest), Game.radius))
            assert(returning.state.floor == floor and returning.x == guest.x and returning.z == guest.z)
        end
    end
    go(0, 9.4, 0)
    visit(0, -8.1, 0)
    go(2.26, -8.1, 0)
    go(2.26, -10.27, 0)
    go(0, -10.27, 0)
    go(2.26, -10.27, 0)
    go(2.26, -8.1, 0)
    go(0, -8.1, 0)
    go(0, -2.775, 0)
    tour(world, walk, guest, 0, point, yaw)
    go(10.5, -2.775, 0)
    go(10.5, 6.42, 0)
    local up, down = run and 17.4375 or 4.3125, run and 4.3125 or 17.4375
    go(up, 6.42, 0)
    visit(up, 1.935, 3)
    assert(not Game.interaction(world, guest, {guest}))
    visit(up, -2.775, 1)
    tour(world, walk, guest, 1, point, yaw)
    go(down, -2.775, 1)
    visit(down, 1.935, 3)
    visit(down, 6.42, 0)
    go(10.5, 6.42, 0)
    go(10.5, 14.5, 0)
end
