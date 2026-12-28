package.path = "./?.lua;./?/init.lua;" .. package.path

local models = require("games.linden.vehicles.convertibles")
local Chassis = require("games.linden.vehicles.chassis")
local Mesh = require("tests.convertibles_geometry")
local curves = require("tests.convertibles_curves")
local original, builds = Geometry, 0
local function close(a, b)
    assert(math.abs(a-b) < 1e-7, ("Hinge separated by %.6f m"):format(math.abs(a-b)))
end

local function draw(self, mesh, x, y, z, yaw, pitch, roll)
    assert(mesh.ready and not self[mesh])
    self[mesh] = {x = x, y = y, z = z, yaw = yaw, pitch = pitch, roll = roll}
    self.faces = self.faces+mesh.faces
end

local function point(frame, x, y, z)
    return Chassis.mount(frame, frame.pitch, frame.roll, x, y, z)
end

-- Derive the hinge in a parked car, then measure both ends throughout a three-second cycle.
local function movement(spec, level)
    local car = {x = 0, y = 0, z = 0, yaw = 0, pitch = 0, roll = 0}
    local cache = {}
    local function frame(t)
        local renderer = {draw = draw, faces = 0}
        spec.roof(renderer, cache, car, car.pitch, car.roll, level, t, 0x224466, 0x88aaee)
        return renderer
    end
    local start = builds
    local closed = frame(0)
    local panel, bow = closed[cache.canopy], closed[cache.bow]
    for _, mesh in pairs(cache) do
        for _, box in ipairs(mesh.bounds) do
            assert(closed[mesh].y+box[5] <= spec.height, "Closed roof exceeds collision height")
            assert(box[1] >= -spec.halfWidth and box[4] <= spec.halfWidth)
        end
    end
    assert(cache.canopy.colors[0x88aaee] and cache.bow.colors[0x88aaee])
    assert(builds-start == (level == 2 and 2 or 3))
    local h, d = panel.y-bow.y, panel.z-bow.z
    assert(panel.y > spec.seatY+1.48 and panel.z > spec.seatZ+0.29)
    local open = frame(1)[cache.canopy]
    assert(open.y < spec.seatY+1.05 and open.z > panel.z+0.9)
    if cache.tray then
        assert(cache.tray.colors[0x224466])
        assert(frame(1)[cache.tray].y < closed[cache.tray].y-0.14)
    end
    local uploaded = builds
    car.x, car.y, car.z, car.yaw = 381.25, 4.1, -712.8, 1.81
    car.pitch, car.roll = -0.137, 0.091
    local previous
    for step = 0, 360 do
        local t = 1-math.abs(step-180)/180
        local current = frame(t)
        local a, b = current[cache.canopy], current[cache.bow]
        assert(current.faces == closed.faces and builds == uploaded, "Roof geometry rebuilt")
        for side = -1, 1, 2 do
            local x, y, z = point(b, side*0.68, h, d)
            local u, v, w = point(a, side*0.68, 0, 0)
            close(x, u)
            close(y, v)
            close(z, w)
        end
        if previous then
            assert((a.x-previous.x)^2+(a.y-previous.y)^2+(a.z-previous.z)^2 < 0.025^2, "Roof jumped")
        end
        previous = a
    end
    local x, y, z = point(car, panel.x, panel.y, panel.z)
    close(x, previous.x)
    close(y, previous.y)
    close(z, previous.z)
    return closed.faces
end

local function run()
    for _, spec in ipairs({models.roadster, models.cabrio}) do
        assert(spec.seatX < 0 and spec.track+0.33*spec.radius < spec.halfWidth)
        local cost = {}
        for level = 0, 2 do
            local g = Mesh.new()
            spec.build(g, level, 0x224466, 0x88aaee)
            assert(g.colors[0x224466] and not g.angle)
            g:check(spec, level)
            curves(g, spec, level, 0x224466)
            cost[level] = g.faces+movement(spec, level)
        end
        assert(cost[0] <= 6000 and cost[1] <= 1500 and cost[2] <= 240)
        print(("%s body + roof triangles %d / %d / %d"):format(spec.name, cost[0], cost[1], cost[2]))
    end
end

Geometry = {new = function() builds = builds+1 return Mesh.new() end}
local ok, failure = pcall(run)
Geometry = original
assert(ok, failure)
print("PASS convertible mounts, hinged roofs and LOD caches")
