local Collision = require("engine.world.collision")
local Levels = require("games.linden.levels")
local Footing = {height = 1.8}
-- In a jump the body draws up and fits below every lintel it fits below on foot.
local drawn = 1.3
local edge, slip = 0.1, 1.5
local max, min, sqrt = math.max, math.min, math.sqrt

-- The upper storeys on the mainland have railings that only know their own floor, so nobody leaves the floor there.
function Footing.open(player)
    return (player.state.floor or 0) == 0 or player.z > 10000
end

-- Tell the world between which heights a body in the air collides.
function Footing.raise(player, foot, standing)
    player.raised, player.crown = foot, foot and foot + (standing and Footing.height or drawn)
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

-- The direction away from the nearest face of a box and the distance to it.
local function outward(box, x, z)
    local u, v = x - box.x, z - box.z
    local c, s = box.cos or 1, box.sin or 0
    u, v = c*u - s*v, s*u + c*v
    local du, dv = u - max(-box.w/2, min(box.w/2, u)), v - max(-box.d/2, min(box.d/2, v))
    local away = sqrt(du*du + dv*dv)
    if away == 0 then return 0, 0, 0 end
    du, dv = du / away, dv / away
    return c*du + s*dv, c*dv - s*du, away
end

-- Nobody balances on a rim. Push the body off an edge that only its outline touches.
function Footing.settle(world, player, box, dt, radius)
    local dx, dz, away = outward(box, player.x, player.z)
    if away >= edge then world:move(player, dx * slip * dt, dz * slip * dt, radius) end
end

-- A wall can be thicker on the next storey than beside the stair that leads there. Move whoever stands inside its
-- outline to the free side, if there is room. Every other step would be refused.
function Footing.release(world, player, radius)
    local x, z, body = player.x, player.z, player.raised or world:height(player.x, player.z)
    for _ = 1, 4 do
        local pushX, pushZ
        world:solids(x - radius, z - radius, x + radius, z + radius, function(box)
            if not Collision.overlaps(box, x, z, radius) then return end
            if box.volume and (box.y >= body + Footing.height or box.y + box.h <= body + (box.step or 0.04)) then return end
            local dx, dz, away = outward(box, x, z)
            pushX, pushZ = dx * (radius - away + 0.001), dz * (radius - away + 0.001)
            return true
        end)
        if not pushX then break end
        x, z = x + pushX, z + pushZ
    end
    if not world:blocked(x, z, radius, player) then player.x, player.z = x, z end
end

return Footing
