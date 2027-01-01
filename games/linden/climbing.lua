local Collision = require("engine.world.collision")
local Footing = require("games.linden.footing")
local Gear = require("games.linden.gear")
local Levels = require("games.linden.levels")
-- Number eight among the activities. Its time has to match the interactions of the character.
local Climbing = {activity = 8, duration = 1.2}
local sin, cos, min, max = math.sin, math.cos, math.min, math.max
-- A jump clears everything lower, the arms do not reach anything higher.
local low, high = 0.6, 2.25
local reach, thick, step, close = 0.95, 0.7, 0.05, 0.3

local function ease(t, from, to)
    t = min(1, max(0, (t - from) / (to - from)))
    return t * t * (3 - 2 * t)
end

-- Return the top of whatever stands in front of the body at this point, or nothing for a wall without an end.
local function surface(world, x, z, foot)
    local top, closed = foot, false
    world:solids(x - 0.02, z - 0.02, x + 0.02, z + 0.02, function(box)
        if not Collision.overlaps(box, x, z, 0.02) then return end
        closed = not box.volume or box.id ~= nil
        if not closed and box.y < foot + Footing.height then top = max(top, box.y + box.h) end
        return closed
    end)
    return not closed and top
end

-- Walk along the line of sight to the first edge within reach. Returns its height and distance. Whoever hangs on it
-- already counts lower ones as well.
function Climbing.edge(world, x, z, yaw, foot, least)
    local dx, dz = -sin(yaw), -cos(yaw)
    for i = 1, reach / step do
        local top = surface(world, x + dx * i * step, z + dz * i * step, foot)
        if not top or top > foot + high then return end
        if top > foot + (least or low) then return top, i * step end
    end
end

-- A wide top carries the climber. Behind a railing or a narrow wall the way leads down the other side.
local function landing(world, player, top, distance, radius)
    local dx, dz = -sin(player.yaw), -cos(player.yaw)
    local function at(d) return player.x + dx * d, player.z + dz * d end
    local x, z = at(distance + radius)
    local under = surface(world, x, z, top - 0.3)
    if under and math.abs(under - top) < 0.1 and Footing.free(world, player, x, z, top, radius) then return x, z end
    for i = 1, thick / step do
        x, z = at(distance + i * step)
        under = surface(world, x, z, top - 0.3)
        if not under or under > top + 0.1 then return end
        if under < top - 0.25 then
            x, z = at(distance + i * step + radius + 0.02)
            if Footing.free(world, player, x, z, top, radius) then return x, z end
            return
        end
    end
end

-- The storey above only exists in its own view. Neither its walls nor its floor may cross the way up and over.
local function open(world, player, foot, top, x, z)
    local level = player.state.floor or 0
    local low = {x = player.x, y = foot + 0.9, z = player.z}
    local high, over = {x = player.x, y = top + 1, z = player.z}, {x = x, y = top + 1, z = z}
    for n = level, min(6, level + 1) do
        local view = Levels.view(world, n)
        if view:trace(low, high, 0.1) < 1 or view:trace(high, over, 0.1) < 1 then return false end
    end
    return true
end

-- Pull up at the edge in front of the player, from the ground, from another obstacle or out of a jump.
function Climbing.start(world, player, radius)
    local state = player.state
    if state.sitting or state.bed or state.device or state.carry or state.activity or state.ragdoll or player.flight
        or player.wading or not Footing.open(player) then return false end
    local layer = Levels.view(world, state.floor)
    local foot = layer:height(player.x, player.z) + (state.lift or 0)
    local top, distance = Climbing.edge(layer, player.x, player.z, player.yaw, foot)
    if not top then return false end
    local x, z = landing(layer, player, top, distance, radius)
    if not x or not open(world, player, foot, top, x, z) or Gear.hinders(world, player) then return false end
    local near = max(0, distance - close)
    player.climbing = {
        time = 0, x = player.x, z = player.z, nearX = -sin(player.yaw) * near, nearZ = -cos(player.yaw) * near,
        toX = x, toZ = z, foot = foot, top = top,
    }
    player.vertical, player.speed, player.move = nil, 0, nil
    state.activity, state.remaining, state.wave, state.emote = Climbing.activity, Climbing.duration, 0, nil
    return true
end

-- Step up to the edge, rise along it and move over it. Whoever was taken elsewhere in between has nothing left to climb.
function Climbing.step(world, player, dt)
    local state, path = player.state, player.climbing
    if state.ragdoll or path.lastX and (path.lastX ~= player.x or path.lastZ ~= player.z) then
        player.climbing = nil
        return
    end
    path.time = path.time + dt
    local t = min(1, path.time / Climbing.duration)
    local near, over = ease(t, 0, 0.24), ease(t, 0.46, 0.97)
    local foot = path.foot + (path.top - path.foot) * ease(t, 0.16, 0.84)
    local x, z = path.x + path.nearX * near, path.z + path.nearZ * near
    player.x, player.z = x + (path.toX - x) * over, z + (path.toZ - z) * over
    path.lastX, path.lastZ = player.x, player.z
    Footing.descend(world, player, foot)
    state.lift = max(0, foot - Levels.view(world, state.floor):height(player.x, player.z))
    if t == 1 then player.climbing, state.activity, state.remaining = nil, nil, nil end
end

return Climbing
