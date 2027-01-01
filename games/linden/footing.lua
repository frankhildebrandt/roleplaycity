local Collision = require("engine.world.collision")
local Levels = require("games.linden.levels")
local Footing = {height = 1.8}
local edge, slip = 0.1, 1.5
local max, min, sqrt = math.max, math.min, math.sqrt

-- The upper storeys on the mainland have railings that only know their own floor, so nobody leaves the floor there.
function Footing.open(player)
    return (player.state.floor or 0) == 0 or player.z > 10000
end

-- Find the highest solid top below this height that a circle around the point touches.
function Footing.top(world, x, z, radius, limit)
    local top, under
    world:solids(x - radius, z - radius, x + radius, z + radius, function(box)
        if not box.volume or not Collision.overlaps(box, x, z, radius) then return end
        local y = box.y + box.h
        if y <= limit and (not top or y > top) then top, under = y, box end
    end)
    return top, under
end

-- Whether a standing body fits here with its soles at this height.
function Footing.free(world, player, x, z, foot, radius)
    if max(math.abs(x), math.abs(z)) + radius > world.grid.edge then return false end
    if world.terrain and world.terrain.blocked(x, z, radius) then return false end
    local ground = world:height(x, z)
    if ground > foot + 0.05 then return false end
    local ceiling = world.above and world.above((world.level or 0) + 1, x, z)
    if ceiling and foot < ceiling - 0.05 and foot + Footing.height > ceiling - 0.2 then return false end
    if not world.level and foot - ground < Footing.height and world.vehicles and world.vehicles:blocked(x, z, radius) then return false end
    if world.occupants and world.occupants:occupied(player, x, z, foot, radius) then return false end
    return not world:solids(x - radius, z - radius, x + radius, z + radius, function(box)
        if not Collision.overlaps(box, x, z, radius) then return end
        return not box.volume or box.y < foot + Footing.height and box.y + box.h > foot + 0.04
    end)
end

-- Somebody who left the floor of a storey in the air belongs to the next surface below.
function Footing.descend(world, player, foot)
    local state = player.state
    if (state.floor or 0) == 0 or player.z <= 10000 then return end
    if Levels.supports(world.objects, state.floor, player.x, player.z) then return end
    state.floor = Levels.below(player.x, player.z, foot)
end

-- Nobody balances on a rim. Push the body off an edge that only its outline touches.
function Footing.settle(world, player, box, dt, radius)
    local u, v = player.x - box.x, player.z - box.z
    local c, s = box.cos or 1, box.sin or 0
    u, v = c*u - s*v, s*u + c*v
    local du, dv = u - max(-box.w/2, min(box.w/2, u)), v - max(-box.d/2, min(box.d/2, v))
    local away = sqrt(du*du + dv*dv)
    if away < edge then return end
    du, dv = du / away * slip * dt, dv / away * slip * dt
    world:move(player, c*du + s*dv, c*dv - s*du, radius)
end

return Footing
