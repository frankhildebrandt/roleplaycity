local Catalog = require("games.linden.partners.catalog")
local Levels = require("games.linden.levels")
local Access = {}
local heights = {0.49, 1.05, 1.61}

function Access.free(state)
    return not (state.sitting or state.device or state.car or state.carry or state.bed or state.ragdoll
        or state.activity or state.climb or state.lift or (state.wave or 0) > 0)
end

-- Movement intent breaks contact even when collision prevents the very first step.
function Access.ready(player)
    local move = player.move
    return not (player.managed and not player.created or player.economy and player.economy.rest > 0)
        and not (move and (move.x ~= 0 or move.z ~= 0)) and player.speed == 0 and Access.free(player.state)
end

-- The collision check also runs on the displayed geometry. During the dance, allow for the side step.
function Access.clear(world, a, b, action)
    if not Levels.same(a, b) then return end
    local layer = Levels.view(world, a.state.floor)
    local ay, by = layer:height(a.x, a.z), layer:height(b.x, b.z)
    local x, z = (a.x+b.x)/2, (a.z+b.z)/2
    if math.abs(ay-by) > 0.12 or math.abs(layer:height(x, z)-(ay+by)/2) > 0.08 then return end
    local radius = action == "dance" and 0.46 or 0.30
    if layer:blocked(x, z, radius) then return end
    if not layer.level and world.vehicles and world.vehicles:blocked(x, z, math.max(0.32, radius)) then return end
    local from, to = {x = a.x, z = a.z}, {x = b.x, z = b.z}
    for _, height in ipairs(heights) do
        local y = math.max(height, radius+0.12)
        from.y, to.y = ay + y, by + y
        if layer:trace(from, to, radius) ~= 1 then return end
    end
    return true
end

function Access.distance(world, a, b, action)
    if not b or a == b or a.id == b.id then return end
    local d2 = (b.x-a.x)^2 + (b.z-a.z)^2
    if d2 < 0.60^2 or d2 > Catalog.reach^2 or not Access.clear(world, a, b, action) then return end
    return math.sqrt(d2)
end

return Access
