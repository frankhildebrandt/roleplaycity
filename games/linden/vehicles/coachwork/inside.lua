local cloth, dark = 0x39454b, 0x12181b
-- Shares of the height at which a lined door changes from cloth to leather, to wood and back.
local bands = {0.5, 0.78, 0.86}
-- The side of the sheet metal that one sees from the seats, and the floor. Everything that belongs to a door lies
-- outside of its inner plane, see doors/shapes.lua.
local Inside = {dark = dark}

-- The middle of the floor panel below the feet.
function Inside.ground(spec) return spec.seatY + 0.214 end

-- The lower edge of the lining goes around the well of the rear wheel, one step ahead of it.
function Inside.skirting(hull, z, step, floor)
    local across = (hull.shape.arch.radius - 0.008)^2 - math.max(0, math.abs(z-hull.axle) - step)^2
    return across > 0 and hull.hub + math.sqrt(across) or floor + 0.026
end

-- The shelf behind the bench or the cover of a load bay reaches back to the foot of the rear window.
local function shelf(body)
    local s, hull, rows = body.shape, body.hull, {}
    local y, z, count = s.belt - 0.03, s.seats.bench[3] + 0.29, body:steps(8, 3)
    local from = s.cabin.cowl + s.cabin.post
    local start = 2 + (z-from) / (hull.heel-from)
    for i = 0, count do
        local p = hull:at("house", start + (5-start)*i/count, 0, 0.02)
        rows[i+1] = {{p[1], y, p[3]}, {p[1], y, z}}
    end
    body:grid(rows, dark)
end

-- One row of the lining from the floor up to the edge of the metal. "high" is the height at which it leaves for it.
function Inside.row(body, x, z, low, high, edge)
    local s, row = body.shape, {{x,low,z}}
    for _, share in ipairs(s.trim and body.near and bands or {}) do
        row[#row+1] = {x, math.max(low, s.sill + (high-s.sill)*share), z}
    end
    row[#row+1], row[#row+2] = {x,high,z}, edge
    return row
end

-- The colours along such a row. An open car has a padded edge of leather.
function Inside.colors(body)
    local trim = body.shape.trim
    if not trim or not body.near then return {cloth, body.shape.soft and trim.leather or cloth} end
    return {cloth, trim.leather, trim.wood, cloth, body.shape.soft and trim.leather or cloth}
end

local function walls(body)
    local s, hull = body.shape, body.hull
    local x, rows, count, colors = s.lining, {}, body:steps(24, 8), Inside.colors(body)
    local from, to = s.cabin.cowl + s.cabin.post, s.boot and hull.heel or hull.aft - 0.05
    for i = 0, count do
        local z = from + (to-from)*i/count
        local v = 2 + i/count * (s.boot and 1 or (to-from)/(hull.aft-from))
        local low, high = Inside.skirting(hull, z, (to-from)/count, Inside.ground(body.spec)), s.belt - 0.03
        rows[i+1] = Inside.row(body, x, z, low, high, hull:at("house", v, 0, 0.034))
    end
    body:grid(rows, function(_, k) return colors[k] end, true)
    if s.trim then shelf(body) end
    if s.boot then return end
    local edge = {}
    for i = 0, 4 do
        local v = 5 - i/4*1.4
        local top = hull:at("house", v, 0, 0.034)
        edge[i+1] = {{top[1], s.belt-0.12, top[3]-0.02}, top}
    end
    body:grid(edge, cloth)
end

-- The pillar between the doors stays when both are open. It hides behind the windows from afar.
local function pillar(body)
    local s, g = body.shape, body.g
    local z = s.doors[1].rear[1]
    for side = -1, 1, 2 do
        g:box(side*(s.lining-0.041), s.belt-0.385, z, 0.05, 0.74, 0.09, cloth)
        g:tube(side*(s.lining-0.065),s.belt-0.025,z, side*(s.cabin.width-0.085),s.lintel+0.02,z, 0.032,0.03,6,cloth)
    end
end

-- The floor panel stays inside the sills, also below a narrow waist.
function Inside.floor(body)
    local s, g, floor = body.shape, body.g, Inside.ground(body.spec)
    local wide = math.min(s.width - 0.085, body.hull:wall(0, s.low)[1] - 0.03)
    local sill = 2*(body.spec.axle - s.arch.radius) - 0.03
    g:box(0, floor + 0.021, 0, 0.94, 0.11, -2*s.front - 0.28, dark)
    g:box(0, floor, 0, 2*wide, 0.05, sill, dark)
end

function Inside.build(body)
    local s, g, floor = body.shape, body.g, Inside.ground(body.spec)
    walls(body)
    if body.near then pillar(body) end
    local low = floor + 0.026
    local high = s.trim and s.belt - 0.03 or low + 0.62
    g:box(0, (low+high)/2, s.seats.bench[3] + 0.315, 2*s.arch.rear - 0.03, high-low, 0.02, dark)
    Inside.floor(body)
end

return Inside
