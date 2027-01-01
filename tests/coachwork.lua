package.path = "./?.lua;./?/init.lua;" .. package.path
local Body = require("games.linden.vehicles.coachwork.body")
local Chassis = require("games.linden.vehicles.chassis")
local Interior = require("games.linden.vehicles.interior")
local coachwork = require("games.linden.vehicles.coachwork")
local mounts = require("games.linden.vehicles.custom.mounts")[1]
local abs, cos, sin = math.abs, math.cos, math.sin
local hull, shape = Body.hull(Chassis), Chassis.coach
local budget = {[0] = 20000, 2500, 260}

-- Record a body as plain triangles. Boxes become their twelve faces, round parts only their place.
local function record(level)
    local mesh = {faces = {}, spots = {}}
    function mesh:triangle(...) self.faces[#self.faces+1] = {...} end
    function mesh:tube(x, y, z, a, b, c) self.spots[#self.spots+1] = {{x,y,z}, {a,b,c}} end
    function mesh:oval(x, y, z) self.spots[#self.spots+1] = {{x,y,z}, {x,y,z}} end
    function mesh:box(x, y, z, w, h, d, color)
        local p = {}
        for i = 0, 7 do
            p[i] = {x + w*(i%2-0.5), y + h*(math.floor(i/2)%2-0.5), z + d*(math.floor(i/4)-0.5)}
        end
        for _, f in ipairs({{0,2,3,1}, {4,5,7,6}, {0,4,6,2}, {1,3,7,5}, {0,1,5,4}, {2,6,7,3}}) do
            for k = 2, 3 do
                local a, b, c = p[f[1]], p[f[k]], p[f[k+1]]
                self:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
            end
        end
    end
    coachwork(mesh, Chassis, level, 1, 2)
    return mesh
end

-- Look along one axis towards the car and return the first face: how far out it lies and whether it shows its front.
local function first(mesh, axis, sign, u, v)
    local m, n = axis % 3 + 1, (axis+1) % 3 + 1
    local best, front
    for _, f in ipairs(mesh.faces) do
        local ax, ay, bx, by, cx, cy = f[m]-u, f[n]-v, f[m+3]-u, f[n+3]-v, f[m+6]-u, f[n+6]-v
        local a, b, c = bx*cy - by*cx, cx*ay - cy*ax, ax*by - ay*bx
        local area = a + b + c
        if abs(area) > 1e-12 and a*area >= 0 and b*area >= 0 and c*area >= 0 then
            local depth = sign * (a*f[axis] + b*f[axis+3] + c*f[axis+6]) / area
            if not best or depth > best then best, front = depth, area*sign > 0 end
        end
    end
    return best, front
end

local function closed(mesh, slack, axis, sign, u, v, place)
    local out, front = first(mesh, axis, sign, u, v)
    assert(out and front, ("A hole at axis %d, %.3f %.3f"):format(axis, u, v))
    assert(out > place - slack, ("The skin is %.3f m too deep at axis %d, %.3f %.3f"):format(place-out, axis, u, v))
end

-- Uneven steps keep the rays off the corners of the mesh.
local function skin(mesh, slack)
    for z = -1.733, 1.75, 0.0717 do
        for y = 0.2513, 0.93, 0.0531 do
            local wheel = math.sqrt((abs(z)-Chassis.axle)^2 + math.max(0, y-Chassis.radius)^2)
            if wheel > shape.arch.radius + 0.01 and y < hull.top(z) - 0.01 then
                closed(mesh, slack, 1, 1, y, z, hull:wall(z, y)[1])
                closed(mesh, slack, 1, -1, y, z, hull:wall(z, y)[1])
            end
        end
    end
    for x = 0.0131, 0.74, 0.0473 do
        for y = 0.2513, 0.77, 0.0531 do
            local lamp = (x-shape.headlamp.x)^2 + (y-shape.headlamp.y)^2 < (shape.headlamp.radius+0.01)^2
            local grille = shape.nosepiece.grille
            local opening = x < grille.half+0.01 and y > grille.low-0.01 and y < grille.high+0.01
            if not lamp and not opening then
                closed(mesh, slack, 3, -1, x, y, -hull:wall(hull:across(-1, x), y)[3])
            end
            closed(mesh, slack, 3, 1, x, y, hull:wall(hull:across(1, x), y)[3])
        end
        for z = -1.7133, -1.05, 0.0611 do closed(mesh, slack, 2, 1, z, x, hull:deck(x, z)[2]) end
        if x < 0.58 then
            for z = -0.3313, 1.22, 0.0971 do closed(mesh, slack, 2, 1, z, x, hull:roof(x, z)[2]) end
        end
    end
end

local function size(mesh, level)
    assert(#mesh.faces <= budget[level], #mesh.faces .. " triangles in stage " .. level)
    local wide, left = 0, 0
    for _, f in ipairs(mesh.faces) do
        for i = 1, 9, 3 do
            wide, left = math.max(wide, f[i]), math.max(left, -f[i])
            assert(f[i+1] > 0.15 and f[i+1] < Chassis.height and abs(f[i+2]) < Chassis.halfLength)
        end
    end
    assert(abs(wide-left) < 1e-6 and wide < Chassis.halfWidth, "The body is lopsided or too wide")
end

-- A wheel at full lock with a compressed spring touches neither the body nor the cabin.
local function wheels(mesh)
    local radius, half, lift = Chassis.radius, 0.107, 0.03
    for _, steer in ipairs({-Chassis.lock(0), 0, Chassis.lock(0)}) do
        for axle = -1, steer == 0 and 1 or -1, 2 do
            local function touch(x, y, z)
                local dx, dy, dz = x-Chassis.track, y-radius-lift, z-axle*Chassis.axle
                local across = dx*cos(steer) - dz*sin(steer)
                local along = dx*sin(steer) + dz*cos(steer)
                assert(abs(across) > half or along*along + dy*dy > radius*radius,
                    ("A wheel rubs at %.3f %.3f %.3f"):format(x, y, z))
            end
            for _, f in ipairs(mesh.faces) do
                if math.max(f[1], f[4], f[7]) > 0.4 then
                    for i = 0, 6 do
                        for k = 0, 6-i do
                            local a, b = i/6, k/6
                            local c = 1-a-b
                            touch(a*f[1]+b*f[4]+c*f[7], a*f[2]+b*f[5]+c*f[8], a*f[3]+b*f[6]+c*f[9])
                        end
                    end
                end
            end
        end
    end
end

-- Lights, letters and workshop parts come from other files and have to meet the metal.
local function fittings(mesh)
    local function near(axis, sign, u, v, place, reach, name)
        local out = first(mesh, axis, sign, u, v)
        assert(out and abs(out - sign*place) < reach, ("%s: %.3f instead of %.3f"):format(name, sign*place, out or 0))
    end
    near(3, -1, Chassis.lightX + 0.03, Chassis.lightY + 0.01, Chassis.lightZ, 0.03, "headlamp")
    near(3, 1, Chassis.tailX, Chassis.tailY + 0.005, Chassis.tailZ, 0.02, "tail lamp")
    near(3, -1, 0.1, Chassis.plateY, Chassis.frontZ, 0.004, "front plate")
    near(3, 1, 0.1, Chassis.plateRear, Chassis.rearZ, 0.004, "rear plate")
    for i, lamp in ipairs(Chassis.indicators) do
        near(3, i == 1 and -1 or 1, lamp[1], lamp[2], lamp[3], 0.02, "indicator")
    end
    for _, p in ipairs(mounts.edge) do near(2, 1, p[3] - 0.001, p[1] + 0.001, p[2], 0.006, "spoiler edge") end
    local gaps = 0
    for _, p in ipairs(mounts.skirt) do
        gaps = gaps + (p.gap and 1 or 0)
        assert(p[2] == shape.low)
        if abs(p[3]) < Chassis.axle - shape.arch.radius - 0.01 then
            near(1, 1, p[2] + 0.045, p[3], p[1], 0.01, "skirt")
        elseif p[1] > 0.3 and p[1] < 0.7 then
            near(3, p[3] < 0 and -1 or 1, p[1] + 0.001, p[2] + 0.045, p[3], 0.01, "skirt")
        end
    end
    assert(gaps == 2 and #mounts.skirt > 10)
end

for level = 0, 2 do size(record(level), level) end
local near = record(0)
skin(near, 0.016)
skin(record(1), 0.05)
fittings(near)
Interior.build(near, true)
wheels(near)
print(("PASS coachwork | closed skin, wheel room, size, lamps, plates and mounts, %d triangles"):format(#near.faces))
