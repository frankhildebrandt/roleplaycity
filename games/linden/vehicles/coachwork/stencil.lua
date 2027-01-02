local Outline = require("games.linden.vehicles.coachwork.outline")
-- Opens the sheet metal for a lamp that lies on the wing. All skins leave out the fields around the lamp. Their common
-- edge then leads to the lamp in a few loops, so the metal runs on evenly and no panel has to follow the outline of the
-- lamp. Places count metres from the middle of the nose and from the upper edge of the wall.
local Stencil = {}
Stencil.__index = Stencil
local margin = 0.045

function Stencil.new(hull, lamp)
    local box = {1/0, 1/0, -1/0, -1/0}
    for _, p in ipairs(lamp.corners) do
        box = {math.min(box[1], p[1]), math.min(box[2], p[2]), math.max(box[3], p[1]), math.max(box[4], p[2])}
    end
    box = {box[1]-margin, box[2]-margin, box[3]+margin, box[4]+margin}
    return setmetatable({hull = hull, lamp = lamp, box = box, edges = {}}, Stencil)
end

-- Carry a place of the wall or of its rounded edge over to the wing.
function Stencil:onto(surface, p)
    local hull = self.hull
    local _, z = hull:plan(p[1])
    return {p[1] - hull:across(-1, 0), surface == "wall" and p[2] - hull.top(z) or p[2] * hull.ledge(z)}
end

local function name(p) return ("%d %d"):format(math.floor(p[1]*1e4 + 0.5), math.floor(p[2]*1e4 + 0.5)) end

-- Two fields that share an edge run along it in opposite directions, so only the edge around all of them remains.
function Stencil:add(from, to)
    local a, b = name(from), name(to)
    if a == b then return end
    local back = self.edges[b]
    if back and back[a] then
        back[a] = nil
        if not next(back) then self.edges[b] = nil end
    else
        self.edges[a] = self.edges[a] or {}
        self.edges[a][b] = {from, to}
    end
end

-- Whether a field between four places gives way to the lamp.
function Stencil:takes(surface, a, b, c, d)
    if surface ~= "wall" and surface ~= "crown" then return false end
    local p = {self:onto(surface, a), self:onto(surface, b), self:onto(surface, c), self:onto(surface, d)}
    local box = self.box
    for k = 1, 2 do
        if math.max(p[1][k], p[2][k], p[3][k], p[4][k]) <= box[k] or math.min(p[1][k], p[2][k], p[3][k], p[4][k]) >= box[k+2] then
            return false
        end
    end
    for i = 1, 4 do self:add(p[i % 4 + 1], p[i]) end
    return true
end

-- The places along the edge, counterclockwise as seen from outside. The walk uses up the edges behind it, because it
-- passes a place twice where two fields only touch with a corner.
function Stencil:walk()
    local loop, at = {}, next(self.edges)
    repeat
        local after, edge = next(self.edges[at])
        self.edges[at][after] = nil
        loop[#loop+1], at = edge[1], after
    until not next(self.edges[at])
    return loop
end

-- The closest place on an outline. On a convex one these places follow each other like those around it.
local function project(outline, p)
    local best, reach
    for i = 1, #outline-1 do
        local a, b = outline[i], outline[i+1]
        local x, y = b[1]-a[1], b[2]-a[2]
        local t = math.max(0, math.min(1, ((p[1]-a[1])*x + (p[2]-a[2])*y) / (x*x + y*y)))
        local q = {a[1] + x*t, a[2] + y*t}
        local away = (q[1]-p[1])^2 + (q[2]-p[2])^2
        if not reach or away < reach then best, reach = q, away end
    end
    return best
end

-- Close the metal from the edge of the fields to the rim of the lamp.
function Stencil:fill(body)
    local outer, inner = self:walk(), {}
    local outline = Outline.round(self.lamp.corners, 0.002, self.lamp.round, 3, {1,1,1,1})
    outer[#outer+1] = outer[1]
    for i, p in ipairs(outer) do inner[i] = project(outline, p) end
    local loops = {outer, unpack(body.blend(outer, inner, body:steps(3, 1)))}
    loops[#loops+1] = inner
    for _, l in ipairs(loops) do
        for i, p in ipairs(l) do l[i] = {self.hull:across(-1, p[1]), p[2]} end
    end
    body:ring("wing", loops, body.paint)
end

return Stencil
