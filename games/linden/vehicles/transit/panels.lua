-- The even panels of a box: its sides and the bends around its corners.
local Ends = require("games.linden.vehicles.coachwork.ends")
local spread = Ends.spread
local Panels = {}

-- Level lines around the corner of one end, from the side to the place {x}, or to the middle.
function Panels.bend(body, sign, lines, color, to)
    local _, flat, side = body.hull:corner(sign)
    local xs = spread(flat, side, body:steps(5, 2))
    if to then table.insert(xs, 1, to) end
    Ends.plate(body, sign, xs, lines, color)
end

-- One side between two places along the car.
function Panels.wall(body, from, to, low, high, color)
    local pieces = math.max(1, math.ceil((to-from)/body:steps(0.6, 5)))
    local rows = {}
    for i, z in ipairs(spread(from, to, pieces)) do rows[i] = {{z, low}, {z, high}} end
    body:skin("wall", rows, color or body.paint)
end

return Panels
