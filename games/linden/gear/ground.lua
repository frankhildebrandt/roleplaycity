-- Brings a bag to rest on uneven ground.
local Rotation = require("games.linden.character.animation.rotation")
local Turns = require("games.linden.gear.turns")
local Ground = {}
local yaw, slope, own = Rotation.new(), Rotation.new(), Rotation.new()
-- A standing bag falls over from this gradient on. Ground further up or down than a step belongs to something else.
local steep, step = 0.21, 0.24
-- Some stairwells know a flight only as a slope through the middle of its treads. Their edges stand out of it.
local flight, edge, smooth = 0.42, 0.085, 0.01
-- Ways in metres, up and down the slope, on which a bag looks for a tread to stand on.
local moves = {0.04, -0.04, 0.08, -0.08, 0.12, -0.12, 0.16, -0.16}
-- The samples find the direction of a flight to within a quarter of a radian. These turns cover the rest.
local turns = {0, 0.1, -0.1, 0.2, -0.2}
-- Five rows of five samples at -1, -1/2, 0, 1/2 and 1 of half the width add up to this sum of squares.
local squares = 12.5
-- Draws until the ground below a bag is looked up again, a second or two with its shadows.
local patience = 240
local settled = setmetatable({}, {__mode = "k"})

-- Fit a plane to the ground below a resting bag. Return its gradient across and along the bag and its height in the
-- middle, lifted until nothing below the bag reaches through the plane.
local function level(way, x, y, z, c, s, height)
    local w, d, heights = way[1], way[2], {}
    local across, along, top = 0, 0, y
    for i = -2, 2 do
        for k = -2, 2 do
            local u, v = i * w / 2, k * d / 2
            local h = height(x + u*c + v*s, z + v*c - u*s)
            h = h and math.abs(h - y) < step and h or y
            heights[#heights + 1] = {u, v, h}
            across, along = across + u * h, along + v * h
        end
    end
    across, along = across / (squares * w * w), along / (squares * d * d)
    for _, sample in ipairs(heights) do top = math.max(top, sample[3] - across * sample[1] - along * sample[2]) end
    return across, along, top
end

-- Find a level spot for a standing bag close by on a flight of stairs or beside a kerb, with its yaw.
local function spot(way, x, z, dx, dz, turn, height)
    local c, s = math.cos(turn), math.sin(turn)
    for _, move in ipairs(moves) do
        local u, v = x + dx * move, z + dz * move
        local y = height(u, v)
        local a, b, top = level(way, u, y, v, c, s, height)
        if a^2 + b^2 < smooth^2 and top - y < smooth then return {u, y, v, turn, 0, 0} end
    end
end

-- A bag too large for a tread as it lies turns across the flight. "dx" and "dz" point up the slope.
local function tread(way, item, dx, dz, height)
    local turn = math.atan2(dx, dz)
    if dx * math.sin(item.yaw) + dz * math.cos(item.yaw) < 0 then turn = turn + math.pi end
    local place = spot(way, item.x, item.z, dx, dz, item.yaw, height)
    for _, more in ipairs(turns) do place = place or spot(way, item.x, item.z, dx, dz, turn + more, height) end
    return place
end

-- Choose how a bag rests: upright where the ground allows it, otherwise flat on its side. The place is its point on the
-- ground, its yaw and the gradient below it.
local function settle(bag, item, y, height)
    local c, s, way = math.cos(item.yaw), math.sin(item.yaw), bag.stand
    local function gradient()
        local across, along, top = level(way, item.x, y, item.z, c, s, height)
        return across * c + along * s, along * c - across * s, top
    end
    local dx, dz, top = gradient()
    local size = math.sqrt(dx^2 + dz^2)
    if size > steep then
        local place = tread(way, item, dx / size, dz / size, height)
        if place then return way, place end
        way = bag.lie or way
        dx, dz, top = gradient()
        local stairs = (item.floor or 0) ~= 0 and dx^2 + dz^2 > flight^2
        if stairs and top - y < smooth then top = top + edge end
    end
    return way, {item.x, top, item.z, item.yaw, dx, dz}
end

local function rest(bag, item, y, height)
    local way, place = settle(bag, item, y, height)
    local x, top, z, turn, dx, dz = unpack(place)
    local size = 1 / math.sqrt(1 + dx*dx + dz*dz)
    Turns.ground(slope, -dx * size, size, -dz * size)
    local q = Rotation.multiply(Rotation.new(), slope, Turns.yaw(yaw, turn))
    Rotation.multiply(q, q, Rotation.euler(own, way.pitch, 0, way.roll))
    return Turns.place({}, x, top, z, bag.scale or 1, q, way.pin)
end

-- Return the placement of a bag on the ground. It is kept until the bag moves. Its ground is looked up again after a
-- while, because terrain and floors arrive later than the bag.
function Ground.place(bag, item, height)
    local last = settled[item]
    local same = last and last.bag == bag and last.x == item.x and last.z == item.z and last.yaw == item.yaw
    if same and last.age < patience then
        last.age = last.age + 1
        return last.row
    end
    local y = height(item.x, item.z) or item.y
    if not same or last.y ~= y then
        last = {bag = bag, x = item.x, y = y, z = item.z, yaw = item.yaw, row = rest(bag, item, y, height)}
        settled[item] = last
    end
    last.age = 0
    return last.row
end

return Ground
