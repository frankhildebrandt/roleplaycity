local Chassis = require("games.linden.vehicles.chassis")
local Damage = require("games.linden.vehicles.damage")
local Zones = require("games.linden.vehicles.damage.zones")
local models = require("games.linden.vehicles.catalog")
local mesh, renderer = {}, {}
local calls, uploads = {}, 0

local function point(g, x, y, z)
    assert(math.abs(x) < 6 and math.abs(y) < 4 and math.abs(z) < 6)
    g.left, g.right = math.min(g.left, x), math.max(g.right, x)
    g.front, g.rear = math.min(g.front, z), math.max(g.rear, z)
    g.low, g.high = math.min(g.low, y), math.max(g.high, y)
end

function mesh:triangle(x, y, z, a, b, c, u, v, w, color)
    point(self,x,y,z)
    point(self,a,b,c)
    point(self,u,v,w)
    a,b,c,u,v,w = a-x,b-y,c-z,u-x,v-y,w-z
    assert(color and (b*w-c*v)^2+(c*u-a*w)^2+(a*v-b*u)^2 > 1e-18, "Empty facet")
    self.count = self.count+1
end

function mesh:tube(x, y, z, a, b, c, r, t, n, color)
    assert(color and r > 0 and t > 0 and (x-a)^2+(y-b)^2+(z-c)^2 > 1e-10)
    point(self,x,y,z)
    point(self,a,b,c)
    self.count = self.count+4*n
end

function mesh:box(x, y, z, w, h, d, color)
    assert(color and w > 0 and h > 0 and d > 0)
    point(self,x-w/2,y-h/2,z-d/2)
    point(self,x+w/2,y+h/2,z+d/2)
    self.count = self.count+12
end

-- The native geometry folds the panel. The place of an untouched one is what matters here.
function mesh:crumple(x, y, z, w, h, d, dx, dy, dz)
    assert(w > 0 and h > 0 and d > 0 and math.max(math.abs(x), math.abs(y), math.abs(z)) < 6)
    assert(math.abs(dx) + math.abs(dy) + math.abs(dz) > 0)
end

function mesh:upload()
    assert(not self.ready and self.count > 0)
    self.ready, uploads = true, uploads+1
end

function renderer:draw(g, x, y, z, yaw, pitch, roll)
    assert(g.ready and x and y and z and yaw and pitch and roll)
    calls[#calls+1] = {mesh = g, x = x, y = y, z = z, yaw = yaw, pitch = pitch, roll = roll}
end

local pitch, roll = 0.16, -0.095
local function draw(car, level, shadow)
    calls = {}
    Damage.draw(renderer, car, pitch, roll, level, shadow)
    return calls[1], calls[2]
end

local function at(slot, x, y, z, yaw, nod, tilt)
    assert(slot.x == x and slot.y == y and slot.z == z)
    assert(slot.yaw == yaw and slot.pitch == nod and slot.roll == tilt)
end

-- Check the actual steering pivot, spring travel and spin instead of relying on a flat turntable.
local function check(car, zone, amount)
    local s, front = car.spec, zone == Zones.front
    car.dents, car.damage = zone*amount, amount/15
    local slot, wheel = draw(car, 0)
    local g, shiftY, shiftZ = slot.mesh, 0, 0
    if s.cycle and front then
        shiftY, shiftZ = s.handleY, s.handleZ
        local x,y,z = Chassis.mount(car, pitch, roll, 0, shiftY, shiftZ)
        at(slot,x,y,z, car.yaw-car.steer,pitch,roll)
    else
        at(slot,car.x,Chassis.bodyY and car.suspension.y or car.y,car.z, car.yaw,pitch,roll)
    end
    assert(g.low+shiftY > 0 and g.high+shiftY < s.height)
    assert(g.left >= -s.halfWidth and g.right <= s.halfWidth)
    assert(g.front+shiftZ > -s.halfLength-0.18 and g.rear+shiftZ < s.halfLength+0.18)
    if front then assert(g.rear+shiftZ < 0)
    elseif zone == Zones.rear then assert(g.front > 0)
    elseif zone == Zones.left then assert(g.right < 0.003)
    else assert(g.left > -0.003) end
    if s.cycle and (front or zone == Zones.rear) and amount >= 4 then
        local axle = front and -s.axle or s.axle
        local travel = Chassis.hub and car.suspension.wheels[front and 1 or 2].travel or 0
        local x,y,z = Chassis.mount(car, pitch, roll, 0, s.radius+travel, axle)
        at(wheel,x,y,z, Chassis.swing(car.yaw-(front and car.steer or 0), pitch, roll, car.wheel))
        assert(wheel.mesh.low > -s.radius and wheel.mesh.high < s.radius)
    else assert(not wheel) end
    local count = uploads
    assert(draw(car, 0).mesh == g and uploads == count, "Reuploaded a static dent")
    local shadow = draw(car, 1, true)
    if amount == 1 then assert(not shadow)
    else assert(shadow.mesh.count <= g.count and draw(car, 1).mesh == shadow.mesh) end
    assert(not draw(car, 2))
end

local function run()
    for kind, spec in ipairs(models) do
        local car = {
            spec = spec, fit = {paint = 0}, model = 1, kind = kind, steer = 0.4, wheel = 1.12,
            x = 43, y = 2, z = -13, yaw = 0.52,
            suspension = {y = 2.08, wheels = {{travel = 0.06}, {travel = -0.04}}},
        }
        assert(not draw(car, 0))
        for _, zone in ipairs({Zones.front, Zones.rear, Zones.left, Zones.right}) do
            for _, value in ipairs({1, 6, 15}) do check(car, zone, value) end
        end
        car.dents, car.damage = 0x4444, 1
        local first = draw(car, 0)
        assert(#calls == (spec.cycle and 6 or 4))
        car.fit.paint = 35
        assert(draw(car, 0).mesh ~= first.mesh)
        Damage.repair(car)
        assert(not draw(car, 0))
    end
end

local native = Geometry
Geometry = {new = function()
    return setmetatable({count = 0, left = 9, right = -9, front = 9, rear = -9, low = 9, high = -9}, {__index = mesh})
end}
local ok, failure = pcall(run)
Geometry = native
assert(ok, failure)
print("PASS vehicle damage meshes | 15 models, 4 faces, 3 stages, mounts, LODs, paint and repair")
