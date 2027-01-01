local Joint = require("games.linden.vehicles.coachwork.joint")
local rubber = 0x22292d

-- The band follows the rim of the opening and ends at the lower edge of the body.
local function arch(body, axle, s)
    local hull, shape, rows = body.hull, body.shape, {}
    local r, pieces = shape.arch.radius, body:steps(20, 8)
    local dip = math.asin((hull.hub - shape.low) / r)
    for i = 0, pieces do
        local a = -dip + (math.pi + 2*dip)*i/pieces
        local lip = s.lip + s.square * math.sin(2*math.max(0, math.min(math.pi, a)))^2
        local function at(reach, sink)
            return hull:at("wall", axle - math.cos(a)*(r+reach), math.max(shape.low, hull.hub + math.sin(a)*(r+reach)), sink)
        end
        rows[i+1] = body.near and {at(-0.002,0.012), at(-0.002,-0.7*s.out), at(0.006,-s.out), at(lip-0.012,-s.out), at(lip,0.002)}
            or {at(-0.002,-0.5*s.out), at(lip,-0.5*s.out)}
    end
    body:grid(rows, rubber)
end

-- A level strip between two places along the side.
local function strip(body, from, to, low, high, out)
    local rows, count = {}, body:steps(5, 1)
    for i = 0, count do
        local function at(y, sink) return body.hull:at("wall", from(y) + (to(y)-from(y))*i/count, y, sink) end
        rows[i+1] = body.near and {at(low,0.002), at(low+0.004,-out), at(high-0.008,-out), at(high,0.002)}
            or {at(low,-out), at(high,-out)}
    end
    body:grid(rows, rubber)
end

-- Tough plastic around the wheel arches, along the sill and across the foot of the doors, as on a car for bad roads.
-- "lip" is the width around the arch, "square" how much wider it gets halfway up, "out" how far it stands up from the metal. "sill" is the upper edge below the
-- doors, "door" the lower and the upper edge of the strip on them.
return function(body)
    local shape = body.shape
    local s = shape.cladding
    for axle = -body.hull.axle, body.hull.axle, 2*body.hull.axle do arch(body, axle, s) end
    local reach = body.hull.axle - shape.arch.radius - 0.5*s.lip
    strip(body, function() return -reach end, function() return reach end, shape.low, s.sill, s.out)
    for _, door in ipairs(shape.doors) do
        local function edge(line, gap)
            return function(y) return line[1] + (line[2]-line[1])*(y-shape.sill)/(shape.belt-shape.sill) + gap end
        end
        strip(body, edge(door.front, Joint.edge), edge(door.rear, -Joint.edge), s.door[1], s.door[2], 0.7*s.out)
    end
end
