local Channels = require("games.linden.scenery.runoff.channels")
local Plan = require("games.linden.island.streets.plan")
local Sections = require("games.linden.island.streets.sections")
-- Drains sit in the gutter every 18 metres wherever the curb has its full height. On slopes the curb is cut at every even
-- metre, so they move to the middle of a piece. Water also follows the curb around the corners of a junction.
local Gutters = {spacing = 18, clear = 0.32, width = 0.24}
Gutters.channels = Channels.new({lift = 0.010, grate = 0.29, step = 2})

-- A piece without a ramp or a bend. Ramps end with a rounding error.
function Gutters.straight(p)
    return math.abs(p.h - p.endH) < 0.0001 and p.edge == p.endEdge
end

-- The stations of the drains beside one piece of the footway.
function Gutters.drains(p)
    local found, step, shift = {}, Gutters.spacing, p.run.slope and 1 or 0
    if p.h < Sections.full - 0.0001 or not Gutters.straight(p) then return found end
    for t = math.ceil((p.a + Gutters.clear - shift) / step) * step + shift, p.b - Gutters.clear, step do
        found[#found + 1] = t
    end
    return found
end

local function reversed(points)
    local turned = {}
    for i = #points, 1, -1 do turned[#turned + 1] = points[i] end
    return turned
end

-- The points of a curb, with the road on their left.
local function walk(p)
    local points = {}
    local function add(t, edge, drain)
        local x, z = Plan.point(p.run, t, p.side * edge)
        points[#points + 1] = {x = x, y = 0, z = z, width = Gutters.width, drain = drain}
    end
    add(p.a, p.edge)
    for _, t in ipairs(Gutters.drains(p)) do add(t, p.edge, true) end
    add(p.b, p.endEdge)
    return p.run.horizontal == (p.side > 0) and points or reversed(points)
end

local function corner(p, facets)
    local points = {}
    for i = 0, facets do
        local angle = math.pi * 0.5 * i / facets
        local x, z = p.x + p.sx * math.cos(angle) * p.radius, p.z + p.sz * math.sin(angle) * p.radius
        points[#points + 1] = {x = x, y = 0, z = z, width = Gutters.width}
    end
    return p.sx * p.sz == -p.side and points or reversed(points)
end

-- Pieces and corners of the footways, the corners with as many facets as in the mesh.
function Gutters.build(pieces, facets)
    local curbs = {}
    for i, p in ipairs(pieces) do curbs[i] = p.kind == "corner" and corner(p, facets) or walk(p) end
    Gutters.channels:build(curbs)
end

return Gutters
