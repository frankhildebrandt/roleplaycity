local cloth, dark = 0x39454b, 0x12181b
-- Shares of the height at which a lined door changes from cloth to leather, to wood and back.
local bands = {0.5, 0.78, 0.86}
-- The side of the sheet metal that one sees from the seats, and the floor. Everything that belongs to a door lies
-- outside of its inner plane, see doors/shapes.lua.
local Inside = {}

-- The middle of the floor panel below the feet.
local function ground(spec) return spec.seatY + 0.214 end

-- The lower edge of the lining goes around the wheel wells, one step ahead of them.
local function skirting(hull, z, step, floor)
    local across = (hull.shape.arch.radius - 0.008)^2 - math.max(0, math.abs(math.abs(z)-hull.axle) - step)^2
    return across > 0 and hull.hub + math.sqrt(across) or floor + 0.026
end

-- The wall behind the seats.
local function bulkhead(s)
    return s.seats.bench and s.seats.bench[3] + 0.315 or s.boot.heel
end

-- The shelf behind the bench or the cover of a load bay reaches back to the foot of the rear
-- window and closes the slit below it. Under an engine it lies deeper.
local function shelf(body)
    local s, hull, rows = body.shape, body.hull, {}
    local y, z, count = s.engine and s.engine.floor or s.belt - 0.03, bulkhead(s) - 0.025, body:steps(8, 3)
    local from = s.cabin.cowl + s.cabin.post
    local start = 2 + (z-from) / (hull.heel-from)
    for i = 0, count do
        local p = hull:at("house", start + (5-start)*i/count, 0, 0.02)
        rows[i+1] = {{p[1], p[2] + 0.015, p[3]}, {p[1], y, p[3]}, {p[1], y, z}}
    end
    body:grid(rows, dark)
end

local function walls(body)
    local s, hull = body.shape, body.hull
    local x, rows, count = s.lining, {}, body:steps(24, 8)
    local trim = s.trim or {}
    local colors = {cloth, trim.leather or cloth, trim.wood or cloth, cloth, cloth}
    local from, to = s.cabin.cowl + s.cabin.post, s.boot and hull.heel or hull.aft - 0.05
    for i = 0, count do
        local z = from + (to-from)*i/count
        local v = 2 + i/count * (s.boot and 1 or (to-from)/(hull.aft-from))
        local low, high = skirting(hull, z, (to-from)/count, ground(body.spec)), s.belt - 0.03
        rows[i+1] = {{x,low,z}, {x,high,z}, hull:at("house", v, 0, 0.034)}
        for k, share in ipairs(s.trim and body.near and bands or {}) do
            table.insert(rows[i+1], k+1, {x, math.max(low, s.sill + (high-s.sill)*share), z})
        end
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

function Inside.build(body)
    local s, g, floor = body.shape, body.g, ground(body.spec)
    walls(body)
    if body.near then pillar(body) end
    local low = floor + 0.026
    local high = s.trim and s.belt - 0.03 or low + 0.62
    local back, tail = bulkhead(s), s.stern and s.stern.diffuser.from or -s.front - 0.14
    local wide = back < body.spec.axle - s.arch.radius and s.lining or s.arch.rear
    g:box(0, (low+high)/2, back, 2*wide - 0.03, high-low, 0.02, dark)
    local sill = 2*(body.spec.axle - s.arch.radius) - 0.03
    g:box(0, floor + 0.021, (s.front + 0.14 + tail)/2, 0.94, 0.11, tail - s.front - 0.14, dark)
    g:box(0, floor, 0, 2*s.width - 0.17, 0.05, sill, dark)
end

return Inside
