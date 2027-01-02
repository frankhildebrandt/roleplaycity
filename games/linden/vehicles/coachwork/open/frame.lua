local House = require("games.linden.vehicles.coachwork.house")
-- The windscreen of an open car stands alone: its pillars end behind the corner, and a rail joins them at the top.
local Frame = {}

-- How far the pillar and the rail reach around the corner.
function Frame.reach(hull)
    local s = hull.shape
    return (hull:locate(s.doors[1].pane[2], s.lintel + 0.01))
end

-- The rail is the front of the roof edge, closed from below. "half" is the share of the edge it covers.
local function rail(body, half)
    local hull, rows, inner, count = body.hull, {}, {}, body:steps(12, 4)
    local last = Frame.reach(hull)
    for i = 0, count do
        local v = last*i/count
        rows[i+1] = {hull:brow(v, 0), hull:brow(v, 0.5*half), hull:brow(v, half)}
        inner[i+1] = {hull:at("house", v, 0.96, 0.036), hull:at("brow", v, half, 0.03), hull:brow(v, half)}
    end
    body:grid(rows, body.shape.screen or body.paint)
    body:grid(inner, House.lining, true)
    local from, to = rows[count+1], inner[count+1]
    body:fill({from[1], from[2], from[3], to[2], to[1], from[1]}, House.rubber)
end

-- The seal along the free edge of the pillar.
local function edge(body)
    local hull, s, rows, count = body.hull, body.shape, {}, body:steps(5, 2)
    local p = s.doors[1].pane
    for i = 0, count do
        local t = i/count
        local v, h = hull:locate(p[1] + (p[2]-p[1])*t, s.belt + (s.lintel+0.01-s.belt)*t)
        rows[i+1] = {hull:at("house", v, h), hull:at("house", v, h, 0.034)}
    end
    body:grid(rows, House.rubber, true)
end

function Frame.build(body)
    House.windscreen(body)
    rail(body, 0.5)
    edge(body)
end

return Frame
