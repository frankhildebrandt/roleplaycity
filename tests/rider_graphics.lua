require("tests.rider")
require("tests.rider_transition")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Rotation = require("games.linden.character.animation.rotation")
local Templates = require("games.linden.editor.templates")
local cycles = require("games.linden.vehicles.cycles")
local ride = require("games.linden.vehicles.rider")

assert(os.ensureDirectory("build"))
window.open(1200, 900, "Lindenholm · Fahrerhaltung", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1536, require("engine.client.shader"))
renderer:sight(100)
local floor = Geometry.new()
floor:box(0, -0.05, 0, 32, 0.1, 32, 0xa2aba9)
floor:upload()

-- Pose the real vehicle parts independently of the skeleton, without a client or a live world.
local function vehicle(spec, car, roll)
    local parts, base = {}, Rotation.euler({}, 0, 0, roll)
    local function part(x, y, z, turn, spin, build, ...)
        local g = Geometry.new()
        build(g, 0, ...)
        assert(g:triangles() > 0)
        g:upload()
        local q = Rotation.multiply({}, base, Rotation.euler({}, spin, turn, 0))
        local pitch, yaw, bank = Rotation.angles(q)
        x, y, z = Rotation.apply(base, x, y, z)
        parts[#parts+1] = {g, x, y, z, yaw, pitch, bank}
    end
    part(0, 0, 0, 0, 0, spec.build, spec.paint, spec.accent)
    part(0, spec.handleY, spec.handleZ, -car.steer, 0, spec.handlebar, spec.paint, spec.accent)
    part(0, spec.radius, -spec.axle, -car.steer, 0, spec.wheel, true)
    part(0, spec.radius, spec.axle, 0, 0, spec.wheel, false)
    if spec.crank then
        part(0, spec.crankY, spec.crankZ, 0, car.crank, spec.crank)
        for s = -1, 1, 2 do
            local y = spec.crankY + s*spec.crankRadius*math.cos(car.crank)
            local z = spec.crankZ + s*spec.crankRadius*math.sin(car.crank)
            part(s*spec.pedalX, y, z, 0, 0, spec.pedal)
        end
    end
    return parts
end

local function capture(id, name, template, height, steer, crank, roll, view)
    local spec, look = cycles[id], Look.decode(Templates.codes[template])
    look.height, look.shoes, look.shoeCut = height, 4, id == "motorbike" and 14 or 2
    look.shoeColor, look.shoeAccent = 3, 2
    local car = {x = 0, y = 0, z = 0, yaw = 0, steer = steer, crank = crank}
    local player = {id = 1, x = 0, z = spec.seatZ, yaw = 0, speed = 0,
                    state = {car = 1, sitting = true, wave = 0, look = Look.encode(look)}}
    local parts, avatar = vehicle(spec, car, roll), Avatar.new()
    avatar:animate(player, 1)
    ride(nil, car, avatar.motion, spec, 0, roll)
    local function draw()
        for _, piece in ipairs(parts) do renderer:draw(unpack(piece)) end
        avatar:draw(renderer, player, 1)
    end
    local sun = view[1] > 0 and 0.65 or -0.65
    window.begin()
    renderer:atmosphere(sun, 1, -0.45, 0, 0, 0, 0, 0)
    renderer:illuminate(0, 1, 0)
    renderer:beginShadow(0, 0, sun, 1, -0.45, 3.2, 0.9, 4)
    draw()
    renderer:endShadow()
    renderer:begin(view[1], view[2], view[3], view[4], view[5], view[6], view[7], 0x8db6cd, 0xe8edeb, 1, 100)
    renderer:draw(floor, 0, 0, 0, 0, 0, 0)
    draw()
    renderer:finish()
    assert(not window.visible() and window.screenshot("build/rider-" .. id .. "-" .. name .. ".png"))
    window.finish()
end

for _, id in ipairs({"bike", "scooter", "moped", "motorbike"}) do
    capture(id, "seite", 3, 9, 0, 0, 0, {3.55, 1.15, -0.18, 0, 1.02, 0, 36})
    capture(id, "lenken", 2, 1, 0.62, -math.pi/2, 0, {-2.15, 1.6, -2.35, 0, 0.86, 0, 36})
    capture(id, "kurve", 5, 5, 0.19, -math.pi, -0.25, {2.35, 1.5, 3.05, 0.14, 0.93, 0, 36})
end
capture("bike", "griff", 2, 1, 0, 0, 0, {0.73, 1.22, -0.74, 0.29, 1.06, -0.425, 27})
capture("bike", "pedal", 2, 1, 0, 0, 0, {-1.35, 0.38, -0.45, 0, 0.39, 0.08, 34})
print("PASS Fahrerhaltung | vier Zweiräder, 14 unsichtbare Bildproben")
