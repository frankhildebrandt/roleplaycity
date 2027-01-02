package.path = "./?.lua;./?/init.lua;" .. package.path
local Body = require("games.linden.vehicles.coachwork.body")
local Ends = require("games.linden.vehicles.coachwork.ends")
local Glass = require("games.linden.vehicles.glass")
local Chassis = require("games.linden.vehicles.chassis")
local Interior = require("games.linden.vehicles.interior")
local coachwork = require("games.linden.vehicles.coachwork")
local factorywing = require("games.linden.vehicles.custom.factorywing")
local mounts = require("games.linden.vehicles.custom.mounts")
local models = require("games.linden.vehicles.catalog")
local abs, cos, sin = math.abs, math.cos, math.sin
local budget = {[0] = 20000, 2500, 260}

-- Add the closed soft top, whose parts count from their hinges.
local function top(mesh, car, level, paint, accent)
    local original = Geometry
    Geometry = {new = function()
        local part = {}
        function part:triangle(...) self[#self+1] = {...} end
        function part:upload() end
        return part
    end}
    car.roof({draw = function(_, part, x, y, z)
        for _, f in ipairs(part) do
            mesh:triangle(f[1]+x,f[2]+y,f[3]+z, f[4]+x,f[5]+y,f[6]+z, f[7]+x,f[8]+y,f[9]+z, f[10])
        end
    end}, {}, {x = 0, y = 0, z = 0, yaw = 0}, 0, 0, level, 0, paint, accent)
    Geometry = original
end

-- Record a body as plain triangles. Boxes become their twelve faces, round parts only their place. "build"
-- draws the whole car with its dashboard. An open car closes its soft top.
local function record(car, level, build)
    local mesh = {faces = {}, spots = {}, solid = {}}
    function mesh:triangle(...)
        local face = {...}
        self.faces[#self.faces+1] = face
        if face[10] ~= Glass.clear then self.solid[#self.solid+1] = face end
    end
    function mesh:tube(x, y, z, a, b, c) self.spots[#self.spots+1] = {{x,y,z}, {a,b,c}} end
    function mesh:vertexColors(a, b, c)
        local material = math.floor(a/2^24)
        assert(math.floor(b/2^24) == material and math.floor(c/2^24) == material, "Triangle corners must share one material")
        return a
    end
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
    local paint, roof = 0x3d000001, 0x3d000002
    if build then build(mesh, level, paint, roof) else coachwork(mesh, car, level, paint, roof) end
    if car.roof then top(mesh, car, level, paint, roof) end
    return mesh
end

-- Look along one axis towards the car and return the first face: how far out it lies and whether it shows its front.
-- Faces beyond "before" are left out.
local function first(faces, axis, sign, u, v, before)
    local m, n = axis % 3 + 1, (axis+1) % 3 + 1
    local best, front
    for _, f in ipairs(faces) do
        local ax, ay, bx, by, cx, cy = f[m]-u, f[n]-v, f[m+3]-u, f[n+3]-v, f[m+6]-u, f[n+6]-v
        local a, b, c = bx*cy - by*cx, cx*ay - cy*ax, ax*by - ay*bx
        local area = a + b + c
        if abs(area) > 1e-12 and a*area >= 0 and b*area >= 0 and c*area >= 0 then
            local depth = sign * (a*f[axis] + b*f[axis+3] + c*f[axis+6]) / area
            if depth < (before or 1/0) and (not best or depth > best) then best, front = depth, area*sign > 0 end
        end
    end
    return best, front
end

local function closed(mesh, slack, axis, sign, u, v, place)
    local out, front = first(mesh.faces, axis, sign, u, v)
    assert(out and front, ("A hole at axis %d, %.3f %.3f"):format(axis, u, v))
    assert(out > place - slack, ("The skin is %.3f m too deep at axis %d, %.3f %.3f"):format(place-out, axis, u, v))
end

local function within(field, x, y)
    local a, b, c, d = unpack(field.corners)
    return x < math.max(b[1], c[1]) + 0.01 and y > math.min(a[2], b[2]) - 0.01 and y < math.max(c[2], d[2]) + 0.01
end

-- The dark fields of an open tail and the diffuser below them.
local function open(shape, x, y)
    local s = shape.stern
    return s and (x < s.diffuser.half + 0.01 and y < s.low + 0.01 or within(s.recess, x, y) or within(s.panel, x, y))
end

-- The lamps and the grille lie behind the metal around them.
local function sunk(shape, x, y)
    local m = shape.mask
    if m then return x < m.side+0.01 and y > m.low-0.01 and y < m.high+0.01 end
    local lamp, grille = shape.headlamp, shape.nosepiece.grille
    if lamp.radius then
        if (x-lamp.x)^2 + (y-lamp.y)^2 < (lamp.radius+0.01)^2 then return true end
    elseif shape.snout and within(shape.snout.mouth, x, y) then return true
    elseif x > lamp.corners[1][1]-0.03 and y > lamp.corners[1][2]-0.01 and y < lamp.corners[3][2]+0.01 then return true end
    return grille and x < math.max(grille.half, grille.foot)+0.01 and y > grille.low-0.01 and y < grille.high+0.01
end

-- Uneven steps keep the rays off the corners of the mesh.
local function skin(mesh, slack, car)
    local hull, shape = Body.hull(car), car.coach
    for z = shape.front + shape.corner + 0.042, shape.rear - shape.corner - 0.02, 0.0717 do
        for y = shape.low + 0.0163, shape.crease[1][2] + 0.19, 0.0531 do
            local wheel = math.sqrt((abs(z)-car.axle)^2 + math.max(0, y-car.radius)^2)
            if wheel > shape.arch.radius + 0.01 and y < hull.top(z) - 0.01 then
                closed(mesh, slack, 1, 1, y, z, hull:wall(z, y)[1])
                closed(mesh, slack, 1, -1, y, z, hull:wall(z, y)[1])
            end
        end
    end
    for x = 0.0131, hull.flat - 0.015, 0.0473 do
        for y = shape.low + 0.0163, hull.top(shape.rear), 0.0531 do
            if y < hull.top(shape.front) and not sunk(shape, x, y) then
                closed(mesh, slack, 3, -1, x, y, -hull:wall(hull:across(-1, x), y)[3])
            end
            if not open(shape, x, y) then closed(mesh, slack, 3, 1, x, y, hull:wall(hull:across(1, x), y)[3]) end
        end
        local function above(from, to, step, surface, deep)
            for z = from, to, step do closed(mesh, slack + (deep or 0), 2, 1, z, x, hull[surface](hull, x, z)[2]) end
        end
        above(shape.front + shape.corner + 0.0617, shape.bonnet.rear - 0.04, 0.0611, "deck")
        if shape.boot and x < shape.boot.window[1] then above(shape.boot.window[2] + 0.01, shape.rear - 0.15, 0.0311, "deck", shape.bed and 0.49) end
        if x < shape.cabin.width - 0.12 then
            above(shape.cabin.front + 0.1237, shape.cabin.rear - 0.12, 0.0971, "roof")
        end
    end
end

-- The triangles that a wing from the factory adds to the body.
local function wing(car, level)
    local count = 0
    factorywing({triangle = function() count = count + 1 end, triangles = function() return count end, smooth = function() end},
        car, level, {spoiler = 0})
    return count
end

local function size(mesh, level, car)
    local count = #mesh.faces + wing(car, level)
    assert(count <= budget[level], count .. " triangles in stage " .. level)
    local wide, left = 0, 0
    for _, f in ipairs(mesh.faces) do
        for i = 1, 9, 3 do
            wide, left = math.max(wide, f[i]), math.max(left, -f[i])
            assert(f[i+1] > car.coach.low - 0.085 and f[i+1] < car.height and abs(f[i+2]) < car.halfLength,
                ("%.3f %.3f %.3f lies outside"):format(f[i], f[i+1], f[i+2]))
        end
    end
    assert(abs(wide-left) < 1e-6 and wide < car.halfWidth, "The body is lopsided or too wide")
end

-- A wheel at full lock with a compressed spring touches neither the body nor the cabin.
local function wheels(mesh, car)
    local radius, half, lift = car.radius, 0.33*car.radius, 0.03
    for _, steer in ipairs({-Chassis.lock(0), 0, Chassis.lock(0)}) do
        for axle = -1, steer == 0 and 1 or -1, 2 do
            local function touch(x, y, z)
                local dx, dy, dz = x-car.track, y-radius-lift, z-axle*car.axle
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
local function fittings(mesh, car, mount)
    local hull, shape = Body.hull(car), car.coach
    local function near(axis, sign, u, v, place, reach, name)
        local out = first(mesh.faces, axis, sign, u, v)
        assert(out and abs(out - sign*place) < reach, ("%s: %.3f instead of %.3f"):format(name, sign*place, out or 0))
    end
    near(3, -1, car.lightX + 0.03, car.lightY + 0.01, car.lightZ, 0.03, "headlamp")
    near(3, 1, car.tailX, car.tailY + 0.005, car.tailZ, 0.02, "tail lamp")
    near(3, -1, 0.1, car.plateY, car.frontZ, 0.004, "front plate")
    near(3, 1, 0.1, car.plateRear, car.rearZ, 0.004, "rear plate")
    for i, lamp in ipairs(car.indicators) do
        near(3, i == 1 and -1 or 1, lamp[1], lamp[2], lamp[3], 0.02, "indicator")
    end
    for _, p in ipairs(mount.edge) do near(2, 1, p[3] - 0.001, p[1] + 0.001, p[2], 0.006, "spoiler edge") end
    local gaps = 0
    for _, p in ipairs(mount.skirt) do
        gaps = gaps + (p.gap and 1 or 0)
        assert(p[2] == shape.low)
        if abs(p[3]) < car.axle - shape.arch.radius - 0.01 then
            near(1, 1, p[2] + 0.045, p[3], p[1], 0.01, "skirt")
        elseif p[1] > 0.3 and p[1] < hull.flat - 0.05 and not (mount.diffuser and p[3] > 0) then
            near(3, p[3] < 0 and -1 or 1, p[1] + 0.001, p[2] + 0.045, p[3], 0.01, "skirt")
        end
    end
    assert(gaps == 2 and #mount.skirt > 10)
end

-- The driver sees the road ahead and aside, and the dashboard meets the instruments. The cockpit of the coachwork
-- leaves room for the legs, as far as the front wheel lets it.
local function cabin(mesh, car)
    local x, y, z = car.seatX, car.seatY, car.seatZ
    for _, height in ipairs({1.176, 1.28}) do
        for _, d in ipairs({-0.1, 0.003, 0.1}) do
            assert(not first(mesh.solid, 3, 1, x+d, y+height, z-0.1), "Something blocks the windscreen")
            assert(not first(mesh.solid, 1, 1, y+height, z+d, x-0.2), "Something blocks the side window")
        end
    end
    for side = -1, 1, 2 do
        local dash = first(mesh.faces, 3, 1, x + side*0.087, y+0.927, z-0.3)
        assert(dash and dash <= z-0.612 and dash > z-0.79, "The instruments hang in the air or behind the dashboard")
    end
    if not car.coach.trim then return end
    local function room(side) return z - first(mesh.faces, 3, 1, x + side*0.196, y+0.262, z-0.4) end
    local wheel = z + car.axle - car.coach.arch.radius - 0.02
    assert(room(-1) > math.min(1.04, wheel), ("The left leg has only %.3f m"):format(room(-1)))
    assert(room(1) > math.min(1.04, z - car.coach.cabin.cowl - 0.04), ("The right leg has only %.3f m"):format(room(1)))
end

for kind, car in ipairs(models) do
    if car.coach and car.coach.cabin then
        for level = 0, 2 do size(record(car, level), level, car) end
        local near = record(car, 0)
        skin(near, 0.016, car)
        skin(record(car, 1), 0.05, car)
        fittings(near, car, mounts[kind])
        if car == Chassis then Interior.build(near, true) end
        cabin(car.build and record(car, 0, car.build) or near, car)
        wheels(near, car)
        print(("%s: %d triangles"):format(car.name, #near.faces))
    end
end
print("PASS coachwork | closed skin, wheel room, size, lamps, plates, mounts and cabin")
