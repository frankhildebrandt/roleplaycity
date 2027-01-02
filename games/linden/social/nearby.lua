local Levels = require("games.linden.levels")

-- An exchange of numbers requires a visible person within arm's reach.
return function(world, a, b)
    if a == b or not b or b.hidden or not Levels.same(a, b) then return end
    if (a.managed and not a.created) or (b.managed and not b.created) then return end
    world = Levels.view(world, a.state.floor)
    local function eyes(p)
        return {x = p.x, y = world:height(p.x, p.z) + (p.state.sitting and 1.18 or 1.57), z = p.z}
    end
    local from, to = eyes(a), eyes(b)
    local distance = (from.x - to.x)^2 + (from.y - to.y)^2 + (from.z - to.z)^2
    if distance <= 3.25^2 and world:trace(from, to) == 1 then return math.sqrt(distance) end
end
