local Joint = require("games.linden.vehicles.coachwork.joint")

-- The band follows the rim of the opening and ends at the lower edge of the body.
local function arch(body, axle, s)
    local hull, shape, rows = body.hull, body.shape, {}
    local r, pieces = shape.arch.radius, body:steps(20, 7)
    local dip = math.asin((hull.hub - shape.low) / r)
    for i = 0, pieces do
        local a = -dip + (math.pi + 2*dip)*i/pieces
        local lip = s.lip + s.square * math.sin(2*math.max(0, math.min(math.pi, a)))^2
        local function at(reach, sink)
            return hull:at("wall", axle - math.cos(a)*(r+reach), math.max(shape.low, hull.hub + math.sin(a)*(r+reach)), sink)
        end
        rows[i+1] = body.near and {at(-0.011,0.018), at(-0.006,-0.7*s.out), at(0.004,-s.out), at(lip-0.012,-s.out), at(lip,-0.003)}
            or {at(-0.002,-0.5*s.out), at(lip,-0.5*s.out)}
    end
    body:grid(rows, body.plastic)
end

-- A level strip between two places along the side, in as many pieces as the metal below it.
local function strip(body, from, to, band, pieces)
    local rows, low, high, out = {}, band[1], band[2], body.shape.cladding.out
    for i = 0, pieces do
        local function at(y, sink) return body.hull:at("wall", from(y) + (to(y)-from(y))*i/pieces, y, sink) end
        rows[i+1] = body.near and {at(low,0.002), at(low+0.004,-out), at(high-0.008,-out), at(high,0.002)}
            or {at(low,-out), at(high,-out)}
    end
    body:grid(rows, body.plastic)
end

-- Tough plastic around the wheel arches, along the sill and across the foot of the doors, as on a car for bad roads.
-- "lip" is the width around the arch, "square" how much wider it gets halfway up, "out" how far it stands up from the
-- metal. "sill" is the upper edge below the doors, "door" the lower and the upper edge of the strip that runs over
-- them from arch to arch. From afar all of them reach up to the joints, because a narrow rest of paint would flicker.
return function(body)
    local shape, hull = body.shape, body.hull
    local s, doors, near, gap = shape.cladding, shape.doors, body.near, body:steps(Joint.edge, 0)
    local sill, foot = {shape.low, near and s.sill or shape.sill}, {near and s.door[1] or shape.sill, s.door[2]}
    local function edge(line, offset)
        return function(y) return line[1] + (line[2]-line[1])*(y-shape.sill)/(shape.belt-shape.sill) + offset end
    end
    local function rim(sign)
        return function(y) return sign*(hull.axle - math.sqrt((shape.arch.radius + 0.9*s.lip)^2 - (y-hull.hub)^2)) end
    end
    local function wings(band, offset)
        strip(body, rim(-1), edge(doors[1].front, -offset), band, 1)
        strip(body, edge(doors[#doors].rear, offset), rim(1), band, 1)
    end
    for sign = -1, 1, 2 do arch(body, sign*hull.axle, s) end
    wings(sill, 0)
    wings(foot, gap)
    for _, door in ipairs(doors) do
        strip(body, edge(door.front, 0), edge(door.rear, 0), sill, body:steps(4, 1))
        strip(body, edge(door.front, gap), edge(door.rear, -gap), foot, body:steps(4, 1))
    end
end
