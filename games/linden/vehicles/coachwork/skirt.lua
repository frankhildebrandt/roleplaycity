local curve = require("games.linden.vehicles.coachwork.curve")
local Joint = require("games.linden.vehicles.coachwork.joint")

-- Dark blades on the foot of the doors and the metal beside them. They stand out at the joint of the sill and run out
-- into the side above it. "top" is their upper edge as a curve along the car, "out" how far they stand out below. They
-- end before the joints of the doors and the wheel arches. Beside the doors they run straight, in front of the hollow
-- metal there.
return function(body)
    local hull, shape = body.hull, body.shape
    local s, doors, gap = shape.skirt, shape.doors, body:steps(Joint.edge, 0)
    local top, low = curve(s.top), shape.sill + gap
    local wheel = hull.axle - shape.arch.radius - 0.015
    local function lean(line, y) return (line[2]-line[1]) * (y-shape.sill) / (shape.belt-shape.sill) end
    local function strip(from, to, first, last, pieces)
        local rows = {}
        for i = 0, pieces do
            local t = i/pieces
            local z = from + (to-from)*t
            local high = top(z)
            local function at(share, sink)
                local y = low + (high-low)*share
                return hull:at("wall", z + (first and lean(first, y) or 0)*(1-t) + (last and lean(last, y) or 0)*t, y, sink)
            end
            rows[i+1] = body.near and {at(0,0.002), at(0.04,-s.out), at(0.94,-0.6*s.out), at(1,0.002)} or {at(0,-0.5*s.out), at(1,-0.004)}
        end
        body:grid(rows, body.plastic)
    end
    strip(-wheel, doors[1].front[1] - gap, nil, doors[1].front, 1)
    for _, door in ipairs(doors) do strip(door.front[1] + gap, door.rear[1] - gap, door.front, door.rear, body:steps(8, 2)) end
    strip(doors[#doors].rear[1] + gap, wheel, doors[#doors].rear, nil, 1)
end
