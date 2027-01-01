local Collision = require("engine.world.collision")
-- The room around a figure, in metres from a point of its body. The furniture it rests on never stands in the way.
local Reach = {}
Reach.__index = Reach
local step, touch, low = 0.3, 0.05, 1

-- A roof covers the place as well, but it begins far above the floor.
local function furniture(world, player)
    local state, found = player.state, {}
    if state.car or not (state.sitting or state.bed) then return found end
    local x, z = player.x, player.z
    local top = world:height(x, z) + low
    world:solids(x - touch, z - touch, x + touch, z + touch, function(box)
        if box.object and box.y < top and Collision.overlaps(box, x, z, touch) then found[box.object] = true end
    end)
    return found
end

function Reach.new(world, player, margin)
    return setmetatable({world = world, margin = margin, ignore = furniture(world, player)}, Reach)
end

-- How far the camera gets from the point towards the eye. A body may lean on a wall, so the margin of the camera only
-- counts after the first step.
function Reach:measure(point, eye)
    local x, y, z = eye.x - point.x, eye.y - point.y, eye.z - point.z
    local full = math.sqrt(x * x + y * y + z * z)
    if full <= step then return full * self.world:trace(point, eye, 0, self.ignore) end
    local share = step / full
    local near = {x = point.x + x * share, y = point.y + y * share, z = point.z + z * share}
    if self.world:trace(point, near, 0, self.ignore) < 1 then return 0 end
    return step + (full - step) * self.world:trace(near, eye, self.margin, self.ignore)
end

return Reach
