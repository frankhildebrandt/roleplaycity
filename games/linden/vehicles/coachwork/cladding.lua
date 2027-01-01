local Joint = require("games.linden.vehicles.coachwork.joint")
local rubber = 0x22292d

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
    body:grid(rows, rubber)
end

-- A level strip between two places along the side, in as many pieces as the metal below it.
local function strip(body, from, to, band, pieces)
    local rows, low, high, out = {}, band[1], band[2], body.shape.cladding.out
    for i = 0, pieces do
        local function at(y, sink) return body.hull:at("wall", from(y) + (to(y)-from(y))*i/pieces, y, sink) end
        rows[i+1] = body.near and {at(low,0.002), at(low+0.004,-out), at(high-0.008,-out), at(high,0.002)}
            or {at(low,-out), at(high,-out)}
    end
    body:grid(rows, rubber)
end

-- Tough plastic around the wheel arches, along the sill and across the foot of the doors, as on a car for bad roads.
-- "lip" is the width around the arch, "square" how much wider it gets halfway up, "out" how far it stands up from the
-- metal. "sill" is the upper edge below the doors, "door" the lower and the upper edge of the strip that runs over
-- them from arch to arch.
return function(body)
    local shape, hull = body.shape, body.hull
    local s, doors, sill = shape.cladding, shape.doors, {shape.low, shape.cladding.sill}
    local function edge(line, gap)
        return function(y) return line[1] + (line[2]-line[1])*(y-shape.sill)/(shape.belt-shape.sill) + gap end
    end
    local function rim(sign)
        return function(y) return sign*(hull.axle - math.sqrt((shape.arch.radius + 0.9*s.lip)^2 - (y-hull.hub)^2)) end
    end
    local function wings(band, gap)
        strip(body, rim(-1), edge(doors[1].front, -gap), band, 1)
        strip(body, edge(doors[#doors].rear, gap), rim(1), band, 1)
    end
    for sign = -1, 1, 2 do arch(body, sign*hull.axle, s) end
    wings(sill, 0)
    wings(s.door, Joint.edge)
    for _, door in ipairs(doors) do
        strip(body, edge(door.front, 0), edge(door.rear, 0), sill, body:steps(4, 1))
        strip(body, edge(door.front, Joint.edge), edge(door.rear, -Joint.edge), s.door, body:steps(4, 1))
    end
end
