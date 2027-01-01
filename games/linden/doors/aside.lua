local Levels = require("games.linden.levels")
local Aside = {}
local pace, patience, farthest, stride = 2.6, 0.9, 1.6, 0.1
local directions = 24

local function free(world, view, player, x, z, radius, height)
    return not view:blocked(x, z, radius) and math.abs(view:height(x, z) - height) < 0.05
        and not (world.occupants and world.occupants:occupied(player, x, z, height))
end

-- A straight walk that never touches a wall, a piece of furniture or somebody else.
local function reachable(world, view, player, dx, dz, distance, radius, height)
    for i = 1, math.ceil(distance / stride) do
        local at = math.min(distance, i * stride)
        if not free(world, view, player, player.x + dx*at, player.z + dz*at, radius, height) then return false end
    end
    return true
end

local function nearest(world, player, radius, accept)
    local view = Levels.view(world, player.state.floor)
    local height = view:height(player.x, player.z)
    for step = 1, math.floor(farthest / stride + 0.5) do
        local distance = step * stride
        for i = 0, directions - 1 do
            local angle = 2 * math.pi * i / directions
            local dx, dz = math.cos(angle), math.sin(angle)
            local x, z = player.x + dx*distance, player.z + dz*distance
            if accept(x, z) and reachable(world, view, player, dx, dz, distance, radius, height) then return x, z end
        end
    end
end

-- Only somebody who stands freely can step aside.
local function able(player)
    local s = player.state
    return not (player.flight or s.sitting or s.bed or s.car or s.climb or s.ragdoll or s.carry or s.lift or s.depth)
end

-- Look for the closest place outside of the swinging leaf, on the same side of the door if there is one.
-- "side" tells on which side of the door a point lies, "swept" whether the leaf would touch somebody there and
-- "behind" whether the open leaf would shut them in against the wall. That place is the last resort.
function Aside.plan(world, player, radius, side, swept, behind)
    if not able(player) then return end
    local own = side(player.x, player.z)
    local function seek(accept)
        return nearest(world, player, radius, function(x, z) return not swept(x, z) and accept(x, z) end)
    end
    local x, z = seek(function(x, z) return side(x, z) == own and not behind(x, z) end)
    if not x then x, z = seek(function(x, z) return not behind(x, z) end) end
    if not x then x, z = seek(function() return true end) end
    return x and {player = player, x = x, z = z, remaining = patience}
end

-- Take one step and tell whether there is still some way to go.
function Aside.step(world, players, plan, dt, radius)
    local player = plan.player
    local dx, dz = plan.x - player.x, plan.z - player.z
    local distance = math.sqrt(dx*dx + dz*dz)
    plan.remaining = plan.remaining - dt
    if players[player.id] ~= player or not able(player) or plan.remaining <= 0 or distance < 0.005 then return false end
    local share = math.min(1, pace * dt / distance)
    Levels.view(world, player.state.floor):move(player, dx * share, dz * share, radius)
    return share < 1
end

return Aside
