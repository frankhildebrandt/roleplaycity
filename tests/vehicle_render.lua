local Fleet = require("games.linden.vehicles")
local slots = {}
local GeometryAPI = Geometry
local uploads = 0
local mesh = {}

-- Mirror triangle counts in native Geometry without opening a window in the Lua suite.
function mesh:box() self.faces = self.faces + 12 end
function mesh:triangle() self.faces = self.faces + 1 end
function mesh:tube(_, _, _, _, _, _, _, _, n) self.faces = self.faces + 4*n end
function mesh:oval(_, _, _, _, _, _, n) self.faces = self.faces + n*(math.floor(n/2)-1)*2 end
function mesh:windscreen() end
function mesh:upload()
    assert(self.faces > 0 and not self.ready)
    self.ready, uploads = true, uploads + 1
end

local renderer = {}
function renderer:weathered() end
function renderer:contact()
    self.contacts = (self.contacts or 0) + 1
end

function renderer:spotLight(x, y, z, dx, dy, dz, range, _, _, power, shape)
    if shape.faint then
        self.glow, self.glowTwin, self.glowX, self.glowZ = power, shape.twin, x, z
        assert(math.abs(dx^2 + dy^2 + dz^2 - 1) < 0.001 and range >= shape.stop and dy < 0)
        return
    end
    self.lights = (self.lights or 0) + 1
    self.x, self.z, self.power, self.stop, self.twin = x, z, power, shape.stop, shape.twin
    assert(math.abs(dx^2 + dy^2 + dz^2 - 1) < 0.001 and range >= shape.stop and shape.lift < 0)
end

-- Each lens casts its own cone, no longer than the way to the nearest wall allows.
function renderer:beam(x, y, z, dx, dy, dz, range)
    self.beams = (self.beams or 0) + 1
    assert(math.abs(dx^2 + dz^2 - 1) < 0.001 and dy < 0 and range > 0)
end

function renderer:draw(g, x, y, z, yaw, pitch, roll)
    assert(g.ready and x and y and z and yaw and pitch and roll)
    slots[#slots+1] = {mesh = g, x = x, y = y, z = z, yaw = yaw, pitch = pitch, roll = roll}
end

-- Turn a direction of the mesh into the world with the Y-X-Z angles of the renderer.
local function turned(slot, x, y, z)
    local c, s = math.cos(slot.roll), math.sin(slot.roll)
    x, y = c*x - s*y, s*x + c*y
    c, s = math.cos(slot.pitch), math.sin(slot.pitch)
    y, z = c*y - s*z, s*y + c*z
    c, s = math.cos(slot.yaw), math.sin(slot.yaw)
    return c*x + s*z, y, c*z - s*x
end

-- The angle between the axles of the front and the rear wheel on one side.
local function steered(front, rear)
    local x, _, z = turned(front, 1, 0, 0)
    local u, _, w = turned(rear, 1, 0, 0)
    return math.asin(z*u - x*w)
end

-- Outer faces point away from the car and treads roll forwards, while the calipers keep still.
local function rolling(car, draw)
    car.wheel = 0
    draw(14)
    local before = slots
    car.wheel = -0.5
    draw(14)
    for i = 2, 8, 2 do
        local wheel, caliper, rest = slots[i], slots[i+1], before[i+1]
        local _, _, ahead = turned(wheel, 0, 1, 0)
        local _, _, start = turned(before[i], 0, 1, 0)
        assert(turned(wheel, 1, 0, 0)*(wheel.x - car.x) > 0, "A wheel shows its inner side")
        assert(ahead < start - 0.4, "A wheel rolls backwards")
        assert(caliper.yaw == rest.yaw and caliper.pitch == rest.pitch and caliper.roll == rest.roll, "A caliper rolls")
    end
end

local function run()
    local samples = 0
    local function hill(_, x, z)
        samples = samples + 1
        return (x - 700)*0.05 - z*0.1
    end
    local fleet = Fleet.new({height = hill})
    local car, second = fleet.list[1], fleet.list[2]
    fleet.list = {car}
    car.x, car.y, car.z, car.yaw = 700, 0, 0, 0
    car.wheel, car.steer = 1.1, 0.42
    local camera = {eye = {x = 700, y = 1.3, z = 6}, yaw = 0}
    local function draw(z, shadow, lod)
        slots, camera.eye.z = {}, z
        fleet:draw(renderer, camera, shadow, lod)
        local faces = 0
        for _, slot in ipairs(slots) do faces = faces + slot.mesh.faces end
        return faces
    end
    assert(draw(95) == 0 and draw(-12) == 0 and uploads == 0)
    local near = draw(14)
    assert(#slots == 10 and uploads == 4, "A body, four wheels with calipers and a steering wheel")
    assert(slots[1].pitch > 0 and slots[1].roll > 0)
    assert(slots[2].mesh == slots[8].mesh and slots[3].mesh == slots[9].mesh)
    local left, right = steered(slots[2], slots[4]), steered(slots[6], slots[8])
    assert(left > 0 and right > left, "Inside wheel must steer more")
    local count = samples
    car.steer = 0
    rolling(car, draw)
    assert(draw(14) == near and uploads == 4 and samples == count)
    assert(math.abs(steered(slots[2], slots[4])) < 1e-6)
    local medium = draw(30)
    assert(#slots == 1 and medium < near/2 and draw(6, true) == medium)
    assert(renderer.contacts == 4 and not renderer.lights)
    camera.reflected = true
    assert(draw(6) == medium)
    camera.reflected = nil
    local far = draw(70)
    assert(#slots == 1 and far < medium/2 and draw(70, true) == 0)
    assert(draw(50) == medium and draw(55) == medium and draw(59) == far)
    assert(draw(15) == near and draw(17) == near and draw(19) == medium)
    assert(draw(30, nil, 2) == near and draw(30, nil, 0.75) == medium)
    assert(draw(85, nil, 2) == 0, "LOD distance must not extend vehicle visibility")
    second.model, second.x, second.y, second.z, second.yaw = car.model, 704, 0.2, 0, 1
    fleet.list[2] = second
    assert(draw(14) == near*2 and uploads == 6, "Duplicated paint or wheel meshes")
    assert(draw(6) > near*2 and uploads == 9, "Missing individual plates or wipers")
    fleet.world.environment = {lamps = 1, stamp = 3600, seconds = 700.1}
    assert(draw(2) > near*2 and uploads == 11, "Missing instruments")
    local speedometer = slots[5].roll
    assert(math.abs(slots[6].roll - slots[7].roll - math.pi/6) < 1e-5, "Dashboard clock out of sync")
    car.speed = 20
    draw(2)
    assert(math.abs(speedometer - slots[5].roll - 72/280 * 4*math.pi/3) < 1e-5 and uploads == 11, "Speedometer does not show 72 km/h")
    car.driver, second.driver = 1, 2
    function fleet.world:trace() return 1 end
    draw(6, true)
    assert(not renderer.lights, "Headlights must not depend on the pass")
    second.driver = nil
    fleet:lights(renderer)
    assert(renderer.lights == 1 and math.abs(renderer.z + 2) < 0.2 and renderer.twin > 0.5,
           "Each occupied car needs one light with two beams at its front")
    function fleet.world:trace() return 0.25 end
    fleet:lights(renderer)
    assert(renderer.stop < 12, "Headlights reached behind the wall")
    local whole, middle = renderer.power, renderer.x
    car.dents = 6
    fleet:lights(renderer)
    assert(renderer.twin == 0 and renderer.x > middle + 0.5, "The dented lamp still shines")
    car.dents = 12
    fleet:lights(renderer)
    assert(renderer.power < 0.5 * whole, "A crushed front keeps its full light")
    car.dents = 0
    fleet:lights(renderer)
    local rest, centre = renderer.glow, renderer.glowX
    assert(renderer.glowTwin > 0.5 and math.abs(renderer.glowZ - 2) < 0.2, "The tail lamps shine from the wrong place")
    car.braking = true
    fleet:lights(renderer)
    assert(renderer.glow > 2 * rest, "Braking does not strengthen the red glow")
    car.dents = 6 * 16
    fleet:lights(renderer)
    assert(renderer.glowTwin == 0 and renderer.glowX < centre - 0.5, "The dented tail lamp still shines")
    car.dents, car.braking = 0, false
    local plain = draw(14)
    car.signal = 1
    local left = draw(14) - plain
    assert(left > 0, "The left indicators stay dark")
    car.signal = 3
    assert(draw(14) == plain + 2*left, "The hazard lights miss a corner")
    fleet.world.environment.seconds = 700.5
    fleet:lights(renderer)
    assert(draw(14) == plain, "The indicators do not flash")
    fleet:lights(renderer, true)
    assert(draw(14) == plain + 2*left, "Without flashing light the indicators must stay on")
    car.signal = 0
    local active = draw(14)
    car.speed = -1
    assert(active > near*2 and draw(14) > active, "Missing reversing lights")
    print(("Vehicle triangles per LOD %d / %d / %d"):format(near, medium, far))
end

Geometry = {new = function() return setmetatable({faces = 0}, {__index = mesh}) end}
local ok, failure = pcall(run)
Geometry = GeometryAPI
assert(ok, failure)
