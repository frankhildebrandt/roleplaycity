local Levels = require("games.linden.levels")
local Postures = require("games.linden.postures")
local Wounds = require("games.linden.combat.wounds")
local Target = {arc = 0.9, body = 0.34}
local abs, atan, cos, max, min, pi, sin, sqrt = math.abs, math.atan2, math.cos, math.max, math.min, math.pi, math.sin, math.sqrt

local function height(state)
    return Postures.measure(state, "height") or state.bed and 0.9 or state.sitting and 1.4 or 1.85
end

local function ground(layer, player)
    return layer:height(player.x, player.z) + (player.state.lift or 0)
end

-- Visit everybody else within reach who can be hurt on the same storey, with the height of their feet.
local function candidates(sim, player, layer, range, visit)
    sim.interest:near(player, range, function(other)
        if other ~= player and Levels.same(player, other) and Wounds.vulnerable(other) then
            visit(other, ground(layer, other))
        end
    end)
end

-- A swing catches the nearest person in front unless a wall is in between.
function Target.melee(sim, player, reach)
    local layer = Levels.view(sim.world, player.state.floor)
    local floor, best, nearest = ground(layer, player), nil, reach
    local chest = {x = player.x, y = floor + 1.2, z = player.z}
    candidates(sim, player, layer, reach, function(other, feet)
        local dx, dz = other.x - player.x, other.z - player.z
        local distance = sqrt(dx*dx + dz*dz)
        local turn = (atan(-dx, -dz) - player.yaw + pi) % (2 * pi) - pi
        if distance > nearest or abs(turn) > Target.arc or abs(feet - floor) > 1.2 then return end
        if layer:trace(chest, {x = other.x, y = feet + 0.7 * height(other.state), z = other.z}) < 1 then return end
        best, nearest = other, distance
    end)
    return best
end

-- Distance along a level heading at which a line passes closest to an upright body, if it hits that body.
local function crossing(origin, shot, other, feet)
    local dx, dz = other.x - origin.x, other.z - origin.z
    local along = dx * shot.x + dz * shot.z
    if along <= 0 or abs(dx * shot.z - dz * shot.x) > Target.body then return end
    local y = origin.y + along * shot.slope - feet
    return y > 0 and y < height(other.state) and along or nil
end

-- "side" and "rise" place the sight line beside and above the feet, as the camera of the shooter sees it.
function Target.shot(sim, player, range, aim)
    local layer = Levels.view(sim.world, player.state.floor)
    local yaw, slope = aim.yaw, math.tan(aim.pitch)
    local origin = {x = player.x + cos(yaw) * aim.side, y = ground(layer, player) + aim.rise, z = player.z - sin(yaw) * aim.side}
    local shot = {x = -sin(yaw), z = -cos(yaw), slope = slope}
    local best, nearest = nil, range
    candidates(sim, player, layer, range, function(other, feet)
        local along = crossing(origin, shot, other, feet)
        if along and along < nearest then best, nearest = other, along end
    end)
    if not best then return end
    local reach = max(0, nearest - Target.body)
    local to = {x = origin.x + shot.x * reach, y = origin.y + slope * reach, z = origin.z + shot.z * reach}
    return layer:trace(origin, to) >= 1 and best or nil
end

return Target
