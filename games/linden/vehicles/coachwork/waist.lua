local curve = require("games.linden.vehicles.coachwork.curve")
-- A hollow below the crease in the side. It starts sharply at the crease, is deepest after a third of its "reach" and
-- runs out softly below. "depth" is a curve along the car.
local Waist = {}

-- Returns the depth of the hollow at a place along the car and a distance below the crease.
function Waist.new(shape)
    local depth = curve(shape.depth)
    return function(z, below)
        local t = below / shape.reach
        return t > 0 and t < 1 and depth(z) * 6.75 * t * (1-t)^2 or 0
    end
end

-- The distances below the crease at which the mesh follows the hollow, from the bottom up. They share
-- the "room" above the sill where it is narrow.
function Waist.rows(shape, near, room)
    local rows, reach = {}, math.min(shape.reach, room)
    for i, t in ipairs(near and {1, 0.68, 0.38, 0.14} or {0.8, 0.33}) do rows[i] = t * reach end
    return rows
end

return Waist
