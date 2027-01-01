package.path = "./?.lua;./?/init.lua;" .. package.path
local Body = require("games.linden.vehicles.coachwork.body")
local Chassis = require("games.linden.vehicles.chassis")
local Fold = require("games.linden.vehicles.coachwork.open.fold")
local Soft = require("games.linden.vehicles.coachwork.open.soft")
local models = require("games.linden.vehicles.convertibles")
local original, builds = Geometry, 0
local paint, fabric = 0x224466, 0x88aaee
local still = {x = 0, y = 0, z = 0, yaw = 0, pitch = 0, roll = 0}

local function mesh()
    local g = {points = {}, faces = 0, colors = {}}
    function g:triangle(ax, ay, az, bx, by, bz, cx, cy, cz, color)
        assert(not self.ready)
        self.faces, self.colors[color] = self.faces + 1, true
        for _, p in ipairs({{ax,ay,az}, {bx,by,bz}, {cx,cy,cz}}) do self.points[#self.points+1] = p end
    end
    function g:smooth() end
    function g:upload() self.ready = self.faces > 0 end
    return g
end

-- One picture of the top: where each part stands. Parts keep their meshes from the first picture on.
local function frame(spec, cache, car, t, level)
    local parts = {}
    local renderer = {draw = function(_, part, x, y, z, yaw, pitch, roll)
        assert(part.ready and not parts[part])
        parts[part] = {x = x, y = y, z = z, yaw = yaw, pitch = pitch, roll = roll}
    end}
    spec.roof(renderer, cache, car, car.pitch, car.roll, level or 0, t, paint, fabric)
    local result = {}
    for name, part in pairs(cache) do result[name] = parts[part] end
    return result
end

local function corners(part, at, check)
    for _, p in ipairs(part.points) do check(Chassis.mount(at, at.pitch, at.roll, p[1], p[2], p[3])) end
end

local function closed(spec, cache)
    local low, high = math.huge, 0
    for name, at in pairs(frame(spec, cache, still, 0)) do
        corners(cache[name], at, function(x, y, z)
            low, high = math.min(low, y), math.max(high, y)
            assert(math.abs(x) < spec.halfWidth and math.abs(z) < spec.halfLength)
        end)
    end
    assert(high <= spec.height and high > spec.height - 0.07, ("The closed top is %.3f m high"):format(high))
    assert(cache.front.colors[fabric] and cache.rear.colors[fabric] and cache.cover.colors[paint])
end

-- The folded top fits under its lid, and only the lid remains to be drawn.
local function stowed(spec, cache)
    local hull, parts = Body.hull(spec), frame(spec, cache, still, 0.999)
    for _, name in ipairs({"front", "middle", "rear"}) do
        corners(cache[name], parts[name], function(x, y, z)
            assert(y < hull:deck(math.abs(x), z)[2], name .. " sticks out of its box")
        end)
    end
    local open = frame(spec, cache, still, 1)
    assert(open.cover and not (open.front or open.middle or open.rear or open.left or open.right))
end

-- Both hinges stay together while the car stands on a slope, and nothing jumps in the three seconds of a movement.
local function movement(spec, cache)
    local at = Fold.hinges(spec, Body.hull(Soft.spec(spec)))
    local car = {x = 381.25, y = 4.1, z = -712.8, yaw = 1.81, pitch = -0.137, roll = 0.091}
    local previous, uploaded = nil, builds
    local function joined(parts, name, hinge, other, from)
        local p, q = parts[name], parts[other]
        local x, y, z = Chassis.mount(p, p.pitch, p.roll, 0, hinge[1]-from[1], hinge[2]-from[2])
        assert(math.abs(x-q.x) + math.abs(y-q.y) + math.abs(z-q.z) < 1e-6, name .. " leaves " .. other)
    end
    for step = 0, 179 do
        local parts = frame(spec, cache, car, step/180)
        joined(parts, "rear", at.middle, "middle", at.rear)
        joined(parts, "middle", at.front, "front", at.middle)
        for _, name in ipairs({"front", "middle", "rear", "cover"}) do
            local p, q = parts[name], previous and previous[name]
            assert(not q or (p.x-q.x)^2 + (p.y-q.y)^2 + (p.z-q.z)^2 < 0.03^2, name .. " jumps")
        end
        previous = parts
    end
    assert(builds == uploaded, "The top was built again")
end

-- A window slides away before its own door opens and before the top moves.
local function windows(spec, cache)
    local car = setmetatable({swing = {{time = 0.3, room = 1}}}, {__index = still})
    local parts = frame(spec, cache, car, 0)
    assert(not parts.left and parts.right)
    parts = frame(spec, cache, still, 0.12)
    assert(not parts.left and not parts.right)
    local half = frame(spec, cache, still, 0.06)
    assert(half.left.y < -0.1 and half.left.y == half.right.y and half.left.x == -half.right.x)
end

local function run()
    for _, spec in ipairs({models.roadster, models.cabrio}) do
        local cache = {}
        closed(spec, cache)
        stowed(spec, cache)
        movement(spec, cache)
        windows(spec, cache)
        for level, count in pairs({6, 3}) do
            local before, far = builds, {}
            frame(spec, far, still, 0, level)
            assert(builds - before == count, "Stage " .. level .. " needs other parts")
        end
    end
end

Geometry = {new = function() builds = builds + 1 return mesh() end}
local ok, failure = pcall(run)
Geometry = original
assert(ok, failure)
print("PASS convertibles | closed and folded top, hinges, windows and stages")
