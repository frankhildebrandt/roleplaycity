local Steering = require("games.linden.steering")
local abs, pi, sin, cos = math.abs, math.pi, math.sin, math.cos
local dt = 1 / 60

local function walker(yaw)
    return {state = {}, speed = 0, yaw = yaw or 0}
end

local function control(heading, mode)
    return {x = -sin(heading), z = -cos(heading), run = mode > 2, control = mode == 2 or mode == 4}
end

-- Change gear without restarting or jumping straight to the next top speed.
local function accelerate(p, mode)
    local move = control(0, mode)
    local goal = ({1.55, 3.25, 5.8, 7.6})[mode]
    for _ = 1, 60 do
        local x, z, speed = Steering.step(p, move, nil, dt)
        assert(abs(x) < 1e-8 and abs(z + speed * dt) < 1e-8)
        local change = speed - p.speed
        assert(change < 0.151 and change > -0.201 and change * (goal - speed) >= -1e-8)
        p.speed = speed
    end
    assert(abs(p.speed - goal) < 1e-8)
end

local p = walker()
for _, mode in ipairs({1, 2, 3, 4, 3, 2, 1, 4}) do accelerate(p, mode) end
p.state.carry = true
local _, _, limited = Steering.step(p, control(0, 4), {canTurn = function() return true end}, dt)
assert(limited == 1.55)
p.state.carry = nil
local _, z = Steering.step(p, {x = 0, z = -0.25, run = true, control = true}, nil, dt)
assert(abs(z + 0.25 * 7.6 * dt) < 1e-8)
local _, _, stopped = Steering.step(p, {x = 0, z = 0}, nil, dt)
assert(stopped == 0 and not p.turnRate)

local function difference(a, b)
    return (a - b + pi) % (2 * pi) - pi
end

-- A small change at the seam takes the short way. A reversal should turn consistently, even near +/- pi.
local function turn(start, target, mode)
    local player = walker(start)
    local direction, ticks, slow = nil, 0, 0
    for tick = 1, 80 do
        local previous = player.yaw
        local angle = target + (tick < 7 and 0.003 * (-1)^tick or 0)
        local x, dz, speed = Steering.step(player, control(angle, mode), nil, dt)
        assert(-x * sin(angle) - dz * cos(angle) > 0)
        player.speed = speed
        local delta = difference(player.yaw, previous)
        direction = direction or delta
        assert(abs(delta) <= 6 * dt and direction * delta >= -1e-8)
        if abs(difference(player.yaw, target)) > 1.65 then slow = math.max(slow, speed) end
        if abs(difference(player.yaw, target)) < 0.00001 then ticks = tick break end
    end
    assert(ticks > 0 and slow < 0.4)
    return ticks
end

for mode = 1, 4 do
    assert(turn(pi - 0.15, -pi + 0.15, mode) < 15)
    assert(turn(0, -pi / 2, mode) > 12)
    assert(turn(0, pi, mode) > 30)
end

-- A carried object may forbid a turn on one side of the player or prevent it altogether.
local carrier = walker()
carrier.state.carry = true
local barrier = {canTurn = function(_, _, angle) return angle > 0 end}
assert(Steering.step(carrier, control(pi, 1), barrier, dt) and carrier.yaw > 0 and carrier.turnRate > 0)
local before = carrier.yaw
barrier.canTurn = function() return false end
assert(not Steering.step(carrier, control(0, 1), barrier, dt))
assert(before == carrier.yaw and not carrier.turnRate)
