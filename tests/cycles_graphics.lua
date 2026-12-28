local cycles = require("games.linden.vehicles.cycles")
local output = arg[4] or "build"
assert(not arg[3] or cycles[arg[3]], "Unknown cycle model")
assert(os.ensureDirectory(output))
window.open(1200, 800, "Lindenholm · Zweiräder", true)
assert(not window.visible())
window.limit(0)
local renderer = Renderer.new(1536, require("engine.client.shader"))
renderer:sight(100)
local floor = Geometry.new()
floor:box(0, -0.05, 0, 60, 0.1, 60, 0xabbbbc)
floor:upload()

local function mesh(make, ...)
    local g = Geometry.new()
    make(g, ...)
    assert(g:triangles() > 0)
    g:upload()
    return g
end

local function parts(v, level)
    local p = {
        body = mesh(v.build, level, v.paint, v.accent),
        bar = mesh(v.handlebar, level, v.paint, v.accent),
        front = mesh(v.wheel, level, true),
        rear = mesh(v.wheel, level, false),
        lamp = mesh(v.headlight), tail = mesh(v.lights),
    }
    if v.crank then p.crank, p.pedal = mesh(v.crank, level), mesh(v.pedal, level) end
    return p
end

local function draw(v, p, steer, angle, lit)
    renderer:draw(p.body, 0, 0, 0, 0, 0, 0)
    renderer:draw(p.bar, 0, v.handleY, v.handleZ, -steer, 0, 0)
    renderer:draw(p.front, 0, v.radius, -v.axle, -steer, angle*2.6, 0)
    renderer:draw(p.rear, 0, v.radius, v.axle, 0, angle*2.6, 0)
    if lit then
        renderer:draw(p.lamp, 0, v.handleY, v.handleZ, -steer, 0, 0)
        renderer:draw(p.tail, 0, 0, 0, 0, 0, 0)
    end
    if not p.crank then return end
    renderer:draw(p.crank, 0, v.crankY, v.crankZ, 0, angle, 0)
    for s = -1, 1, 2 do
        local y = v.crankY + s*v.crankRadius*math.cos(angle)
        local z = v.crankZ + s*v.crankRadius*math.sin(angle)
        renderer:draw(p.pedal, s*v.pedalX, y, z, 0, 0, 0)
    end
end

local function capture(name, v, p, shadow, x, y, z, steer, turn, night)
    window.begin()
    local sun = x > 0 and 0.7 or -0.7
    renderer:atmosphere(sun, night and -0.45 or 1, -0.55, night and 1 or 0, 0, 0, 0, 0)
    renderer:illuminate(0, 1, 0)
    renderer:beginShadow(0, 0, sun, 1, -0.55, 5, 0.7, 5)
    draw(v, shadow, steer, turn)
    renderer:endShadow()
    renderer:begin(x, y, z, 0, v.height*0.49, 0, 27, 0x659bc6, 0xdaddda, 1, 90)
    renderer:draw(floor, 0, 0, 0, 0, 0, 0)
    draw(v, p, steer, turn, night or steer ~= 0)
    renderer:finish()
    assert(window.screenshot(output .. "/cycles-" .. name .. ".png"))
    window.finish()
end

for _, key in ipairs({"bike", "scooter", "moped", "motorbike"}) do
    if not arg[3] or arg[3] == key then
        local v = cycles[key]
        local near, mid, far = parts(v, 0), parts(v, 1), parts(v, 2)
        local d = math.max(v.halfLength*3.3, v.height*2.65)
        capture(key .. "-seite", v, near, mid, d, 0.87, 0, 0, -0.62)
        capture(key .. "-vorn", v, near, mid, -0.73*d, 1.49, -0.64*d, -0.34, -1.45)
        capture(key .. "-heck", v, near, mid, 0.47*d, 1.59, 0.81*d, -0.51, -2.35)
        capture(key .. "-nacht", v, near, mid, 0.38*d, 1.16, -d, 0.62, -3.1, true)
        capture(key .. "-mittel", v, mid, mid, d, 0.99, -0.17*d, 0, 0)
        capture(key .. "-fern", v, far, mid, d, 0.99, -0.17*d, 0, 0)
        print("PASS cycles graphics", v.name)
    end
end
