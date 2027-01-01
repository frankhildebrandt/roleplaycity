local cloth, dark = 0x39454b, 0x12181b
-- The side of the sheet metal that one sees from the seats, and the floor. Everything that belongs to a door lies
-- outside of its inner plane, see doors/shapes.lua.
local Inside = {}

local function walls(body)
    local s, hull = body.shape, body.hull
    local x, rows, count = s.lining, {}, body:steps(8, 3)
    local from, to = s.cabin.cowl + s.cabin.post, hull.aft - 0.05
    for i = 0, count do
        local z = from + (to-from)*i/count
        local v = 2 + i/count * (to-from)/(hull.aft-from)
        rows[i+1] = {{x,0.24,z}, {x,s.belt-0.03,z}, hull:at("house", v, 0, 0.034)}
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

-- The pillar between the doors stays when both are open.
local function pillar(body)
    local s, g = body.shape, body.g
    local z = s.doors[1].rear[1]
    for side = -1, 1, 2 do
        g:box(side*(s.lining-0.041), 0.6, z, 0.05, 0.74, 0.09, cloth)
        g:tube(side*(s.lining-0.065),0.96,z, side*(s.cabin.width-0.085),s.lintel+0.02,z, 0.032,0.03,6,cloth)
    end
end

function Inside.build(body)
    local s, g = body.shape, body.g
    walls(body)
    pillar(body)
    local sill = 2*(body.spec.axle - s.arch.radius) - 0.03
    g:box(0, 0.235, 0, 0.94, 0.11, -2*s.front - 0.28, dark)
    g:box(0, 0.214, 0, 2*s.width - 0.17, 0.05, sill, dark)
end

return Inside
