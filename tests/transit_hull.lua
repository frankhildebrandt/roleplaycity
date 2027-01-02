package.path = "./?.lua;./?/init.lua;" .. package.path
-- The skin of each transporter follows its curves without holes and shows its front everywhere.
local transit = require("games.linden.vehicles.transit")
local Body = require("games.linden.vehicles.coachwork.body")
local Roof = require("games.linden.vehicles.transit.roof")
local shapes = require("games.linden.vehicles.doors.shapes")
local Mesh = require("tests.transit_mesh")
local sin, cos = math.sin, math.cos

local function closed(g, axis, side, u, v, place, slack)
    local out, normal = g:edge(axis, side, u, v)
    assert(math.abs(out) < 10, ("%s has a hole at axis %d, %.3f %.3f"):format(g.spec.name, axis, u, v))
    assert(side*(place-out) < slack, ("%s is %.3f m too deep at axis %d, %.3f %.3f"):format(g.spec.name, side*(place-out), axis, u, v))
    assert(not normal or side*normal[axis] > 0, ("%s shows its back at axis %d, %.3f %.3f"):format(g.spec.name, axis, u, v))
end

-- Uneven steps keep the rays off the corners of the mesh. The step and the windows are left out.
local function cab(g, slack)
    local spec = g.spec.cab
    local hull, s = Body.hull(spec), spec.coach
    for y = s.low + 0.0163, s.roof.top - 0.02, 0.0531 do
        for z = hull:shoulder(-1, y) + 0.0117, s.back - 0.02, 0.0717 do
            local wheel = math.sqrt((z+spec.axle)^2 + math.max(0, y-spec.radius)^2)
            local step = y < s.door.sill and z < -spec.axle - s.arch.radius
            local window = y > s.door.belt and z < s.door.rear
            if wheel > s.arch.radius + 0.01 and not step and not window then
                for side = -1, 1, 2 do closed(g, 1, side, y, z, side*hull:wall(z, y)[1], slack) end
            end
        end
        for x = 0.0131, select(2, hull:corner(-1)) - 0.02, 0.0473 do
            local glass = y > s.windscreen.low and y < s.windscreen.high + 0.03
            if not glass then closed(g, 3, -1, x, y, hull:wall(hull:across(-1, x), y)[3], slack + 0.06) end
        end
    end
    if g.spec.emergency then return end
    for z = s.nose[#s.nose][2] + 0.3137, s.back - 0.3, 0.0971 do closed(g, 2, 1, z, 0.0131, Roof.height(s), slack + 0.03) end
end

-- The joints of a door that one can open lie where the metal is cut.
local function doors(spec)
    local s, cut = spec.cab.coach.door, shapes[spec][1].cuts
    assert(shapes[spec][1].front == -3.06 and shapes[spec][1].rear == -1.762, "The hinges of the cab moved")
    assert(cut[1][1][2] == s.sill and cut[2][1][2] == s.belt and cut[2][1][1] == s.corner)
end

-- Both leaves at the back swing away from the sick bay.
local function gate(spec)
    local original, seen = Geometry, {}
    Geometry = {new = function() return setmetatable({}, {__index = function() return function() end end}) end}
    local car = {spec = spec, x = 0, y = 0, z = 0, yaw = 0, gate = 1, litterAway = true}
    spec.fittings.draw({draw = function(_, _, x, _, z, yaw) seen[#seen+1] = {x, z, yaw} end}, {}, car, 0, 0, 2)
    Geometry = original
    assert(#seen == 2)
    for _, leaf in ipairs(seen) do
        local side = leaf[1] < 0 and -1 or 1
        local x, z = leaf[1] - side*cos(leaf[3]), leaf[2] + side*sin(leaf[3])
        assert(z > leaf[2] + 0.9 and side*x > side*leaf[1], "A rear door swings into the sick bay")
    end
end

for _, spec in ipairs({transit.truck, transit.ambulance}) do
    for level = 0, 1 do cab(Mesh.new(spec, level), level == 0 and 0.02 or 0.04) end
    doors(spec)
end
gate(transit.ambulance)
print("PASS transit_hull | closed skin, door cuts and the swing of the rear doors")
