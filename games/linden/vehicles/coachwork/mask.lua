local Ends = require("games.linden.vehicles.coachwork.ends")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local dark, rubber, rib, blur = 0x0d1215, 0x171d20, 0x3d3a464d, 0x20282d

-- A rib across the dark ground of the mask, with its ends open behind the lamps.
local function bar(body, to, y, half, depth, color)
    local rows, count = {}, body:steps(4, 1)
    for i = 0, count do
        local u = body.hull:across(-1, to*i/count)
        local function at(h, sink) return body.hull:at("wall", u, y+h, sink) end
        rows[i+1] = {at(-half, depth), at(-half, 0.3*depth), at(half, 0.3*depth), at(half, depth)}
    end
    body:grid(rows, color)
end

-- The dark ground with its lamps side by side. Each lamp takes the field up to the middle of the next gap.
local function ground(body, m, inner)
    local lamps = {unpack(m.lamps or {})}
    lamps[#lamps+1] = body.shape.headlamp
    local function half(lamp) return lamp.width or lamp.radius end
    local from = lamps[1].x - half(lamps[1]) - 0.01
    Ends.plate(body, -1, Ends.spread(0, from, body:steps(4, 1)),
        {{m.low, sink = m.depth}, {m.high, sink = m.depth}}, body.near and dark or blur)
    local first = from
    for i, lamp in ipairs(lamps) do
        local after = lamps[i+1]
        local to = after and (lamp.x + half(lamp) + after.x - half(after)) / 2 or m.side
        Lamps.head(body, Ends.box(from, m.low, to, m.high), lamp, m.depth, dark)
        from = to
    end
    Ends.ring(body, -1, {inner(0, 0), inner(0.004, 0.004), inner(0.005, m.depth)}, rubber)
    return first
end

-- A nose whose grille and headlamps share one dark recess across the whole width. "ribs" lists the bars between the
-- lamps: their height, half their thickness and whether they have the accent colour. From afar they blur into one grey.
return function(body)
    local s, m = body.shape, body.shape.mask
    local side = s.bonnet.front - body:steps(0.0105, 0)
    local base = s.nosepiece.low
    Ends.plate(body, -1, Ends.spread(0, side, body:steps(6, 2)), body.near and {s.low, s.low + 0.095, base} or {s.low, base})
    local inner = Ends.opening(body, -1, Ends.box(0, base, side, body.hull.top(s.front)),
        {corners = Ends.box(0, m.low, m.side, m.high), radius = m.round}, true)
    local to = ground(body, m, inner)
    if not body.near then return end
    for _, r in ipairs(m.ribs) do bar(body, to - 0.012, r[1], r[2], m.depth, r.accent and body.accent or rib) end
end
