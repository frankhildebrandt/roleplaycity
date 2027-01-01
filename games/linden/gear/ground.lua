-- Brings a bag to rest on uneven ground.
local Rotation = require("games.linden.character.animation.rotation")
local Turns = require("games.linden.gear.turns")
local Ground = {}
local yaw, slope, own = Rotation.new(), Rotation.new(), Rotation.new()
-- A standing bag falls over from this gradient on. Ground further up or down than a step belongs to something else.
local steep, step = 0.21, 0.24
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

local function rest(bag, item, y, height)
    local c, s = math.cos(item.yaw), math.sin(item.yaw)
    local way = bag.stand
    local across, along, top = level(way, item.x, y, item.z, c, s, height)
    if bag.lie and across^2 + along^2 > steep^2 then
        way = bag.lie
        across, along, top = level(way, item.x, y, item.z, c, s, height)
    end
    local nx, nz = -(across * c + along * s), -(along * c - across * s)
    local size = 1 / math.sqrt(1 + nx*nx + nz*nz)
    Turns.ground(slope, nx * size, size, nz * size)
    local q = Rotation.multiply(Rotation.new(), slope, Turns.yaw(yaw, item.yaw))
    Rotation.multiply(q, q, Rotation.euler(own, way.pitch, 0, way.roll))
    return Turns.place({}, item.x, top, item.z, bag.scale or 1, q, way.pin)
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
