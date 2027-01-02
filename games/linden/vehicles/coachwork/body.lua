local Hull = require("games.linden.vehicles.coachwork.hull")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Outline = require("games.linden.vehicles.coachwork.outline")
local Sheet = require("games.linden.vehicles.coachwork.sheet")
local Stencil = require("games.linden.vehicles.coachwork.stencil")
local hulls = setmetatable({}, {__mode = "k"})
-- What all parts of one body share: its hull, its sheet, its colours and how finely it is drawn. "bends" counts the
-- pieces of a rounded window corner.
local Body = setmetatable({}, {__index = Sheet})
Body.__index = Body

-- Every mesh of a model follows the same hull. A cab or a box brings a "hull" of its own kind.
function Body.hull(spec)
    hulls[spec] = hulls[spec] or (spec.hull or Hull).new(spec)
    return hulls[spec]
end

function Body.new(g, spec, level, paint, roof)
    local body = setmetatable(Sheet.new(g), Body)
    body.spec, body.shape, body.hull = spec, spec.coach, Body.hull(spec)
    body.paint, body.top, body.near = paint, spec.coach.roof.color or roof, level == 0
    body.accent, body.plastic = roof, spec.coach.plastic or 0x22292d
    body.bends = body:steps(3, 1)
    if body.shape.sealed and body.near then body.brim = {} end
    local lamp = body.shape.headlamp
    if lamp and lamp.wing then body.stencil = Stencil.new(body.hull, lamp) end
    return body
end

-- The number of pieces for a close and for a distant body.
function Body:steps(near, far)
    return self.near and near or far
end

-- The same for a place where a body with "dense" curves needs more pieces.
function Body:fine(near, far)
    if not self.shape.dense then return self:steps(near, far) end
    return self:steps(math.ceil(1.5*near), far)
end

-- The colour of each field that the lamp on the wing leaves over.
function Body:spare(surface, rows, color)
    return function(i, k)
        if self.stencil:takes(surface, rows[i][k], rows[i][k+1], rows[i+1][k+1], rows[i+1][k]) then return nil end
        return type(color) == "function" and color(i, k) or type(color) ~= "function" and color
    end
end

-- Remember where the cabin of a "sealed" body has its corners below the roof, so that both share them.
function Body:note(rows)
    for _, row in ipairs(rows) do
        for _, p in ipairs(row) do
            if p[2] >= 1 and (p.sink or 0) < 0.01 then self.brim[#self.brim+1] = p[1] end
        end
    end
end

-- Draw a surface over rows of places {a, b, sink, tint}. Joints turn dark by themselves.
function Body:skin(surface, rows, color, back)
    if self.brim and surface == "house" then self:note(rows) end
    local places = {convex = self.brim and (surface == "house" or surface == "brow") and not back}
    for i, row in ipairs(rows) do
        places[i] = {}
        for k, p in ipairs(row) do
            places[i][k] = self.hull:at(surface, p[1], p[2], p.sink)
            places[i][k].tint = p.tint or Joint.tint(p)
        end
    end
    self:grid(places, self.stencil and not back and self:spare(surface, rows, color) or color, back)
    return places
end

-- Skin between loops that follow each other inwards. Each loop is a list of places with the same count.
function Body:ring(surface, loops, color, back)
    local rows = {}
    for i = 1, #loops[1] do
        rows[i] = {}
        for k, loop in ipairs(loops) do rows[i][k] = loop[i] end
    end
    return self:skin(surface, rows, color, back)
end

-- Insert evenly spaced loops between two others.
function Body.blend(from, to, pieces)
    local loops = {}
    for k = 1, pieces-1 do
        loops[k] = {}
        for i, a in ipairs(from) do
            local b = to[i]
            loops[k][i] = {a[1] + (b[1]-a[1])*k/pieces, a[2] + (b[2]-a[2])*k/pieces}
        end
    end
    return loops
end

-- A small part with a rounded outline that stands up from the metal, square from afar. "carry"
-- turns its places into those of the surface.
function Body:block(surface, corners, radius, height, color, carry, back, only)
    radius = self:steps(radius, 0)
    local function loop(margin, depth)
        local places = Outline.round(corners, margin, math.max(0, radius-margin), self:steps(2, 1), {1,1,1,1})
        return Body.sink(carry and carry(places) or places, depth)
    end
    local rows, top = {}, {}
    local foot, edge, face = loop(0, 0.004), loop(0.0005, 0.0015-height), loop(0.0025, -height)
    for i = 1, #foot do
        rows[i] = {}
        for k, p in ipairs(self.near and {foot[i], edge[i], face[i]} or {foot[i], face[i]}) do
            rows[i][k] = self.hull:at(surface, p[1], p[2], p.sink)
        end
        top[i] = rows[i][#rows[i]]
    end
    self:grid(rows, color, back, only)
    self:fill(top, color, back, only)
end

-- The same loop at another depth.
function Body.sink(loop, depth)
    local result = {}
    for i, p in ipairs(loop) do result[i] = {p[1], p[2], sink = depth} end
    return result
end

return Body
