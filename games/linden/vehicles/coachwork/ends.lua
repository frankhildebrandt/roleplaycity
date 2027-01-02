local Joint = require("games.linden.vehicles.coachwork.joint")
local Outline = require("games.linden.vehicles.coachwork.outline")
local patch = require("games.linden.vehicles.coachwork.patch")
local curve = require("games.linden.vehicles.coachwork.curve")
-- The nose between the wings and the tail between the corners. Places count X from the middle and the height.
local Ends = {}

-- Carry places {x, y} over to the wall. At the tail X runs against the way around the plan.
function Ends.onto(body, sign, rows)
    local result = {}
    for i, row in ipairs(rows) do
        result[i] = {}
        for k, p in ipairs(row) do result[i][k] = {body.hull:across(sign, p[1]), p[2], sink = p.sink, tint = p.tint} end
    end
    return result
end

-- Rows and columns may be plain numbers or places {value, sink = depth}. The value of a column may follow the height.
local function read(place, height)
    if type(place) ~= "table" then return place, 0 end
    local value = place[1]
    return type(value) == "function" and value(height) or value, place.sink
end

function Ends.plate(body, sign, xs, ys, color)
    local rows = {}
    for i, column in ipairs(xs) do
        rows[i] = {}
        for k, line in ipairs(ys) do
            local y, deep = read(line)
            local x, sink = read(column, y)
            rows[i][k] = {x, y, sink = math.max(deep, sink)}
        end
    end
    body:skin("wall", Ends.onto(body, sign, rows), color or body.paint, sign > 0)
end
local plate = Ends.plate

function Ends.spread(from, to, pieces)
    local list = {}
    for i = 0, pieces do list[i+1] = from + (to-from)*i/pieces end
    return list
end
local spread = Ends.spread

-- A field of the nose or the tail with an opening in it. Both follow the same corners, so the metal runs evenly from
-- one to the other. Returns the loops of the opening for the part that fills it. The field may lie at another depth and
-- have a colour of its own. "pieces" counts the parts of each edge.
function Ends.opening(body, sign, field, hole, open, depth, color)
    local pieces = body.near and (hole.pieces or {4,5,4,5}) or hole.far or {1,1,1,1}
    local steps = body:steps(hole.steps or 3, hole.steps and 2 or 1)
    local function loop(corners, margin, radius) return Outline.round(corners, margin, radius, steps, pieces, open) end
    local outer, inner = loop(field, 0, 0), loop(hole.corners, 0, hole.radius)
    local loops = {outer}
    for _, l in ipairs(body.blend(outer, inner, body:steps(3, 1))) do loops[#loops+1] = l end
    loops[#loops+1] = inner
    if depth then for i, l in ipairs(loops) do loops[i] = body.sink(l, depth) end end
    Ends.ring(body, sign, loops, color or body.paint)
    return function(margin, sink)
        return body.sink(loop(hole.corners, margin, math.max(0, hole.radius - margin)), (depth or 0) + sink)
    end
end

-- "surface" names another one than the wall.
function Ends.ring(body, sign, loops, tint, surface)
    return body:ring(surface or "wall", Ends.onto(body, sign, loops), tint, sign > 0)
end

-- A field between four corners that follows the wall at some depth, in pieces of this "length". It needs several "rows"
-- where the metal bends upwards.
function Ends.patch(body, sign, corners, depth, color, surface, rows, length)
    local hull = body.hull
    local function place(x, y) return hull:at(surface or "wall", hull:across(sign, x), y, depth) end
    local wide = math.abs(corners[2][1]-corners[1][1])
    local columns = body:steps(math.max(1, math.ceil(wide/(length or 0.05))), length and math.ceil(wide/0.3) or 1)
    body:grid(patch(corners, columns, rows or 1, place), color, sign > 0)
end

-- A rib across a dark ground at some depth, with its ends open.
function Ends.rib(body, sign, to, y, half, depth, color)
    local rows, count = {}, body:steps(math.ceil(to/0.15), 1)
    for i = 0, count do
        local u = body.hull:across(sign, to*i/count)
        local function at(h, sink) return body.hull:at("wall", u, y+h, sink) end
        rows[i+1] = {at(-half, depth), at(-half, 0.3*depth), at(half, 0.3*depth), at(half, depth)}
    end
    body:grid(rows, color, sign > 0)
end

-- A raised glass: the field and its four edges, which reach down to the depth of its "root". Around a corner of the car
-- the "length" of its pieces makes the edges bend with the field.
function Ends.lens(body, sign, corners, height, color, root, length)
    Ends.patch(body, sign, corners, -height, color, nil, nil, length)
    if not body.near then return end
    local count = length and math.ceil((corners[2][1]-corners[1][1]) / length) or 1
    local edge = Outline.round(corners, 0, 0, 1, {count,1,count,1})
    Ends.ring(body, sign, {body.sink(edge, root or 0.004), body.sink(edge, -height)}, color)
end

local function box(x1, y1, x2, y2)
    return {{x1,y1}, {x2,y1}, {x2,y2}, {x1,y2}}
end
Ends.box = box

-- A model names a field by its left, lower, right and upper edge, or by its four corners.
function Ends.corners(field)
    return type(field[1]) == "table" and field or box(unpack(field))
end

-- The skin of the nose leaves out the lamps and the grille, if there is one.
function Ends.nose(body)
    local s, hull = body.shape.nosepiece, body.hull
    local side = body.shape.bonnet.front - body:steps(Joint.edge, 0)
    plate(body, -1, spread(0, side, body:steps(6, 2)), {body.shape.low, body.shape.low + 0.095, s.low})
    local top = hull.top(body.shape.front)
    local g = s.grille
    local lamps = box(s.split, s.low, side, top)
    if not g then
        plate(body, -1, spread(0, s.split, body:steps(3, 1)), spread(s.low, top, body:steps(5, 1)))
        return nil, lamps
    end
    local corners = {{0,g.low}, {g.foot,g.low}, {g.half,g.high}, {0,g.high}}
    local grille = Ends.opening(body, -1, box(0, s.low, s.split, top), {corners = corners, radius = 0.022}, true)
    return grille, lamps
end

-- The joint beside the tailgate runs up between the lamps and leans out towards the window.
function Ends.gate(body)
    local line, pieces = curve(body.shape.gate.side), {}
    local function at(offset, sink)
        return {function(y)
            local lean = (line(y+0.001) - line(y-0.001)) / 0.002
            return line(y) + offset*math.sqrt(1 + lean*lean)
        end, sink = sink}
    end
    Joint.insert(pieces, 0, body.near, at)
    return line, pieces
end

-- Columns from the joint beside the tailgate around the corner to the flank, as many as the field of a lamp has.
function Ends.corner(body, outside)
    local list, count, reach = {}, body:steps(4, 2), body.hull.reach
    for i = 0, count do
        list[i+1] = {function(y) return outside(y) + (reach-outside(y))*i/count end, sink = 0}
    end
    return list
end

function Ends.tail(body)
    local s, hull = body.shape.gate, body.hull
    local line, joint = Ends.gate(body)
    local top, reach = hull.top(body.shape.rear), hull.reach
    local gap = body:steps(Joint.edge, 0)
    plate(body, 1, spread(0, reach, body:steps(6, 2)), {body.shape.low, body.shape.low + 0.095, s.low - gap})
    local xs, ys, count = {}, {}, body:steps(5, 2)
    for i = 0, count-1 do
        xs[i+1] = {function(y) return joint[1][1](y)*i/count end, sink = 0}
    end
    for _, column in ipairs(joint) do xs[#xs+1] = column end
    Joint.insert(ys, s.low, body.near, function(y, sink) return {y, sink = sink} end)
    for i, y in ipairs(spread(s.low + gap, s.lamps, body:steps(3, 1))) do
        if i > 1 then ys[#ys+1] = {y, sink = 0} end
    end
    for i, y in ipairs(spread(s.lamps, top, body:steps(8, 3))) do
        if i > 1 then ys[#ys+1] = {y, sink = 0} end
    end
    plate(body, 1, xs, ys)
    local outside = joint[#joint][1]
    plate(body, 1, Ends.corner(body, outside), spread(s.lamps, top, body:steps(8, 3)))
    return box(line(s.low) + gap, s.low - gap, reach, s.lamps)
end

return Ends
