-- Turn and change pace at the fixed simulation rate. The view and the requested heading stay independent.
local Combat = require("games.linden.combat")
local Needs = require("games.linden.economy.needs")
local Numbers = require("games.linden.aid.litter.numbers")
local Restraint = require("games.linden.police.restraint")
local Steering = {}
local abs, min, max, pi, sqrt = math.abs, math.min, math.max, math.pi, math.sqrt

-- Metres per second with a load in both arms and behind a stretcher, and how fast that one swings around.
local laden, rolling, swing = 1.55, 3.25, 2.1

local function wrap(yaw)
    return (yaw + pi) % (2 * pi) - pi
end

-- Brake in time for the target angle. Keep the chosen side of a half turn across small input corrections.
local function rotate(yaw, target, rate, limit, dt)
    local gap = wrap(target - yaw)
    if abs(gap) > pi - 0.06 and rate * gap < 0 and abs(rate) > 0.4 then
        gap = gap + (rate > 0 and 2 * pi or -2 * pi)
    end
    local acceleration = 36
    local goal = min(limit, sqrt(2 * acceleration * abs(gap)))
    if gap < 0 then goal = -goal end
    rate = rate + max(-acceleration * dt, min(acceleration * dt, goal - rate))
    local step = rate * dt
    if step * gap >= 0 and abs(step) >= abs(gap) then return target, 0, 0 end
    return wrap(yaw + step), rate, abs(gap - step)
end

-- Shorten the stride during a pivot. Multiples of 5 cm/s take a single byte on the wire.
local function stride(speed, desired, gap, dt)
    local pace = max(speed - 12 * dt, min(desired, speed + 9 * dt))
    if gap <= 0.20 then return pace end
    local open = min(1, (gap - 0.20) / 1.33)
    local curve = open * open * (3 - 2 * open)
    local corner = 0.35 + (max(desired, pace) - 0.35) * (1 - curve)^2
    return min(pace, math.floor(corner * 20 + 0.5) / 20)
end

-- An aim and a dance hold the heading, so somebody walks sideways and backwards. Everybody else turns towards the way
-- ahead.
local function heading(player, move, desired, dt)
    if player.facing or player.dance then return player.yaw, player.yaw, 0, 0 end
    local target = math.atan2(-move.x, -move.z)
    local most = Numbers.pushing(player.state) and swing or 4.25 + 0.22 * desired
    return target, rotate(player.yaw, target, player.turnRate or 0, most, dt)
end

local function requested(move)
    if move.run then return move.control and 7.6 or 5.8 end
    return move.control and 3.25 or 1.55
end

-- Check the other way round if a carried object cannot start a U-turn on this side.
local function clear(props, player, target, heading, rate)
    if not player.state.carry or props:canTurn(player, heading) then return heading, rate end
    if math.cos(target - player.yaw) < -0.998 then
        local other = wrap(2 * player.yaw - heading)
        if props:canTurn(player, other) then return other, -rate end
    end
end

-- Keep the direction of travel under direct control. A new restriction always takes effect on the first tick.
function Steering.step(player, move, props, dt, pace)
    local limit = player.economy and Needs.speed(player.economy) or 7.6
    limit = min(limit, Combat.pace(player), Restraint.speed(player.state))
    if pace then limit = min(limit, pace) end
    if player.state.carry then limit = min(limit, Numbers.pushing(player.state) and rolling or laden) end
    local size = sqrt(move.x^2 + move.z^2)
    if size == 0 then player.turnRate = nil return 0, 0, 0 end
    local desired = min(pace or requested(move), limit)
    local target, yaw, rate, gap = heading(player, move, desired, dt)
    yaw, player.turnRate = clear(props, player, target, yaw, rate)
    if not yaw then return end
    player.yaw = yaw
    local maximum = min(limit, max(player.speed, desired) * size)
    local speed = min(maximum, stride(player.speed, desired, gap, dt))
    return move.x * speed * dt / size, move.z * speed * dt / size, speed
end

return Steering
