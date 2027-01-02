local Levels = require("games.linden.levels")

-- Moving across the floor without leaving the dance. Alone somebody turns slowly into the way ahead, so a short step
-- stays a step to the side. With a partner the face stays on that person, and the way leads around them.
local Travel = {reach = 9, close = 1.2}
local atan, max, min, pi, sqrt = math.atan2, math.max, math.min, math.pi, math.sqrt
local leash = 14
local turning, towards = 2.2, 4.2

-- Half a metre on every beat.
function Travel.pace(tempo)
    return max(0.7, min(1.15, 0.5 * tempo / 60))
end

function Travel.distance(a, b)
    return sqrt((a.x - b.x)^2 + (a.z - b.z)^2)
end

local function wrap(angle)
    return (angle + pi) % (2 * pi) - pi
end

-- Turn with a soft stop. Nobody corrects a few degrees, which would shuffle the feet at every sway of the partner.
local function turn(player, dance, goal, speed, dt)
    local gap = wrap(goal - player.yaw)
    if math.abs(gap) < (dance.turning and 0.02 or 0.16) then
        dance.turning = nil
        return
    end
    dance.turning = true
    local step = min(speed, 0.5 + 5 * math.abs(gap)) * dt
    player.yaw = wrap(player.yaw + max(-step, min(step, gap)))
end

-- Somebody who left, went to another floor or is far away is no partner any more.
function Travel.present(player, other, players)
    return other and players and players[other.id] == other and Levels.same(player, other)
        and Travel.distance(player, other) < leash
end

-- Dance straight to the partner until both can reach each other. Give up at a wall.
local function approach(player, dance, dt)
    local other = dance.partner
    local dx, dz, way = other.x - player.x, other.z - player.z, Travel.distance(player, other)
    dance.stuck = (player.speed or 0) < 0.15 and (dance.stuck or 0) + dt or 0
    if way <= Travel.close or dance.stuck > 0.9 then
        dance.approach, dance.stuck = nil, nil
        return
    end
    return {x = dx / way, z = dz / way}
end

-- Turn the dancer and return the way for this step. Any key of the player ends the approach.
function Travel.steer(player, move, dt)
    local dance = player.dance
    local moving = move and (move.x ~= 0 or move.z ~= 0)
    if moving then dance.approach = nil end
    if dance.approach then move = approach(player, dance, dt) end
    local other = dance.partner
    if other then
        if Travel.distance(player, other) > 0.2 then
            turn(player, dance, atan(player.x - other.x, player.z - other.z), towards, dt)
        end
    elseif moving then
        turn(player, dance, atan(-move.x, -move.z), turning, dt)
    end
    return move
end

return Travel
