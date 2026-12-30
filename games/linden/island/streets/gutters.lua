local Buckets = require("engine.world.buckets")
local Plan = require("games.linden.island.streets.plan")
local Sections = require("games.linden.island.streets.sections")
-- Drains sit in the gutter every 18 metres wherever the curb has its full height. Between two of them, a street mouth or
-- the end of a curb lies a reach: {run =, side =, drains = {first, last}, points = {{station, edge}, ..}}.
local Gutters = {tiles = Buckets.new(48), spacing = 18, clear = 0.32}

-- A piece without a ramp or a bend. Ramps end with a rounding error.
function Gutters.straight(p)
    return math.abs(p.h - p.endH) < 0.0001 and p.edge == p.endEdge
end

-- The stations of the drains beside one piece of the footway.
function Gutters.drains(p)
    local found, step = {}, Gutters.spacing
    if p.h < Sections.full - 0.0001 or not Gutters.straight(p) then return found end
    for t = math.ceil((p.a + Gutters.clear) / step) * step, p.b - Gutters.clear, step do found[#found + 1] = t end
    return found
end

-- Water only runs where it can leave the street. The tile around the middle owns the reach.
local function keep(reach)
    local points, drains = reach.points, reach.drains
    if #points < 2 or not (drains[1] or drains[2]) then return end
    local x, z = Plan.point(reach.run, (points[1][1] + points[#points][1]) / 2, reach.side * points[1][2])
    Gutters.tiles:add(reach, x + 24, z + 24, x + 24, z + 24)
end

local function start(p, t, drain)
    return {run = p.run, side = p.side, drains = {drain, false}, points = {{t, p.edge}}}
end

local function continues(reach, p)
    local last = reach.points[#reach.points]
    return reach.run == p.run and reach.side == p.side and math.abs(last[1] - p.a) < 0.001
end

-- The pieces of a curb come one after the other along the road.
function Gutters.build(pieces)
    local reach
    for _, p in ipairs(pieces) do
        if reach and not continues(reach, p) then
            keep(reach)
            reach = nil
        end
        reach = reach or start(p, p.a, false)
        for _, t in ipairs(Gutters.drains(p)) do
            table.insert(reach.points, {t, p.edge})
            reach.drains[2] = true
            keep(reach)
            reach = start(p, t, true)
        end
        table.insert(reach.points, {p.b, p.endEdge})
    end
    if reach then keep(reach) end
end

return Gutters
