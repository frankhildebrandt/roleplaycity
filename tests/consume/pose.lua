-- What somebody eats or drinks touches the lips of every figure, and the free hand carries on.
local Figure = require("tests.animation_figure")
local kinds = require("games.linden.consume.kinds")
local sqrt = math.sqrt
local lips = {{0, 1.626, -0.163}, {0, 1.523, -0.150}}

-- Distance in metres between the lips and the place on the held thing that should touch them.
local function gap(f)
    local motion, pose = f.motion, f.pose
    local meal, hold = motion.arms.meal, motion.arms.gear
    local sign, hand, serving = meal.sign, hold.keys.hand, meal.serving
    local good = hold[sign == 1 and "right" or "left"].good
    local reach = serving.rest and serving.rest + (serving.reach - serving.rest) * meal.before or serving.reach
    local x, y, z
    if good.grip == "finger" then
        x, y, z = meal.fingers.x + hand.palm[1] * reach, meal.fingers.y + hand.palm[2] * reach, meal.fingers.z + hand.palm[3] * reach
    else
        local out = 0.012 + good.round
        local function at(i, centre) return centre + hand.palm[i] * (out + (serving.aside or 0)) + hand.thumb[i] * reach end
        local wx, wy, wz = pose:pivot("hand_r")
        local along = hand.knuckles[1] * (hand.x - wx) + hand.knuckles[2] * (hand.y - wy) + hand.knuckles[3] * (hand.z - wz)
        x, y, z = at(1, wx + hand.knuckles[1] * along), at(2, wy + hand.knuckles[2] * along), at(3, wz + hand.knuckles[3] * along)
    end
    local ax, ay, az = pose:point(sign == 1 and "hand_r" or "hand_l", sign * x, y, z)
    local bx, by, bz = pose:point("head", unpack(lips[f.body]))
    return math.abs(sqrt((ax - bx)^2 + (ay - by)^2 + (az - bz)^2) - serving.rim)
end

-- Bring a figure to the middle of one of its mouthfuls.
local function mouthful(f, id, turn, left)
    local meal = kinds(id)
    local kind, state = meal.kind, f.player.state
    local moment = kind.rest / 2 + (turn - 1) * kind.cycle + kind.rise + 0.4 * kind.stay
    state.consume, state.consumeLeft = id, left or nil
    for i = 1, math.floor(moment * 30) do
        state.consumeAge = math.floor(i / 30)
        f:step(1 / 30)
    end
    return f
end

for body = 1, 2 do
    for _, id in ipairs({"water", "beer", "coffee", "cola", "apple", "pastry", "bread", "burger", "fries", "stew", "moewenrot",
                         "smokeslate", "haze", "spark", "seeruh", "windstille"}) do
        for _, turn in ipairs({1, kinds(id).times}) do
            local f = mouthful(Figure.new(body), id, turn)
            assert(f.motion.arms.meal.near > 0.99)
            local off = gap(f)
            assert(off < 0.012, ("%s %d, mouthful %d: %.0f mm off the lips"):format(id, body, turn, off * 1000))
        end
    end
    for name, state in pairs({sitting = {sitting = true}, left = {}, small = {}, tall = {}, walking = {}}) do
        local f = Figure.new(body, state, nil, name == "small" and 1 or name == "tall" and 9 or 5)
        f.player.speed = name == "walking" and 1.55 or 0
        local off = gap(mouthful(f, "water", 2, name == "left"))
        assert(off < 0.015, ("water %s %d: %.0f mm off the lips"):format(name, body, off * 1000))
    end
end

-- The bottle turns further up and the elbow rises as it empties, and the head leans back.
local first, last = mouthful(Figure.new(1), "water", 1), mouthful(Figure.new(1), "water", 4)
assert(select(2, last:near("hand_r")) > select(2, first:near("hand_r")) + 0.03)
assert(select(2, last:near("lowerarm_r")) > select(2, first:near("lowerarm_r")))

-- The hand still moves down when it already holds the next burger or something quite different.
for _, carried in ipairs({"burger", "moewenrot", "cigarettes", "knife"}) do
    local f = Figure.new(1)
    f.player.state.gear = {right = carried}
    mouthful(f, "burger", 1)
    f.player.state.consume, f.player.state.consumeAge = nil, nil
    f:run(0.5)
    assert(f.motion.arms.meal.amount == 0)
end

-- Movements stay smooth from the start to the end, and the arm of the free hand keeps swinging.
local f, plain = Figure.new(1), Figure.new(1)
f.player.speed, plain.player.speed = 1.55, 1.55
f:run(2)
plain:run(2)
local meal = kinds("water")
local x, y, z = f:near("hand_r")
for i = 1, (meal.seconds + 1) * 60 do
    local age = math.floor(i / 60)
    local eating = i < meal.seconds * 60
    f.player.state.consume, f.player.state.consumeAge = eating and "water" or nil, eating and age or nil
    f:step(1 / 60)
    plain:step(1 / 60)
    local u, v, w = f:near("hand_r")
    local moved = sqrt((u - x)^2 + (v - y)^2 + (w - z)^2)
    assert(moved < 0.055, ("The hand jumps %.0f mm after %.2f s"):format(moved * 1000, i / 60))
    x, y, z = u, v, w
    local a, b, c = f:near("hand_l")
    local d, e, g = plain:near("hand_l")
    assert(sqrt((a - d)^2 + (b - e)^2 + (c - g)^2) < 0.05, "The free hand stops")
end
assert(f.motion.arms.meal.amount == 0)
