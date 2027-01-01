local Materials = require("games.linden.scenery.materials")
local quad = require("games.linden.vehicles.surfaces").quad
local fronts = setmetatable({}, {__mode = "k"})
local Glass = {clear = Materials.pane + 0xccd4d2}

-- Panes only face outwards, so nothing but drops of rain covers the view of the driver. The side to the
-- left mirrors the right one.
function Glass.side(g, sign, a, b, c, d, color)
    if sign < 0 then a, b, c, d = d, c, b, a end
    local function place(p) return {sign*p[1], p[2], p[3]} end
    quad(g, place(a), place(b), place(c), place(d), color or Glass.clear)
end

-- Name the corners of a windscreen with rounded edges, which a body draws itself.
function Glass.screen(g, low, high) fronts[g] = {low, high} end

-- Span the whole width between two corners on the right, at the nose or the tail. The front one carries the wipers.
function Glass.across(g, front, low, high, color)
    if front then Glass.screen(g, low, high) end
    local a, b = {-low[1], low[2], low[3]}, {-high[1], high[2], high[3]}
    if front then low, high, a, b = a, b, low, high end
    quad(g, a, low, high, b, color or Glass.clear)
end

-- The lower and the upper corner of the windscreen in this mesh.
function Glass.front(g) return fronts[g] end

-- Fill the upright opening between two posts in the side of a bus.
function Glass.flank(g, sign, x, first, last, low, high)
    Glass.side(g, sign, {x,low,first}, {x,high,first}, {x,high,last}, {x,low,last})
end

return Glass
