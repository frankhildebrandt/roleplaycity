local cloth, dark = 0x39454b, 0x12181b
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

local function walls(body)
    local s, hull = body.shape, body.hull
    local x, rows, count = s.lining, {}, body:steps(24, 8)
    local from, to = s.cabin.cowl + s.cabin.post, hull.aft - 0.05
    for i = 0, count do
        local z = from + (to-from)*i/count
        local v = 2 + i/count * (to-from)/(hull.aft-from)
        rows[i+1] = {{x,skirting(hull, z, (to-from)/count, ground(body.spec)),z}, {x,s.belt-0.03,z}, hull:at("house", v, 0, 0.034)}
    end
    body:grid(rows, cloth, true)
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
    g:box(0, floor + 0.336, s.seats.row + 0.315, 2*s.arch.rear - 0.03, 0.62, 0.02, dark)
    local sill = 2*(body.spec.axle - s.arch.radius) - 0.03
    g:box(0, floor + 0.021, 0, 0.94, 0.11, -2*s.front - 0.28, dark)
    g:box(0, floor, 0, 2*s.width - 0.17, 0.05, sill, dark)
end

return Inside
