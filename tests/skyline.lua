-- Lamps of a distant town shine at night only and make the air above it glow. The country stays dark, and a lamp
-- looks the same before and after its street is loaded.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(560, 420, "Skyline test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if not window.backend then
    print("SKIP skyline | the reference renderer has no film")
    return
end
local ground = Geometry.new()
ground:box(0, -0.05, 0, 8000, 0.1, 8000, 0x203020)
ground:upload()

-- Look at a town 700 m to the north. Settle until the glow has reached its light.
local function shot(view)
    renderer:film({hdr = true, skyline = true})
    renderer:skyline(view.lamps or {})
    for _ = 1, view.frames or 150 do
        window.begin()
        renderer:atmosphere(0, view.night and -0.4 or 0.8, 0.5, view.night and 1 or 0, 0, 0, view.fog or 0, 0)
        if view.real then renderer:light(unpack(view.real)) end
        renderer:illuminate(0, 2, 0)
        renderer:beginLayer(0, 0, 0, 0, 0.3, 0.8, 0.5, 40)
        renderer:endShadow()
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        renderer:begin(view.x or 0, 20, 0, view.x or 0, 20, -10, 50, 0x101828, 0x101828, 0, 7000)
        renderer:draw(ground, 0, 0, 0, 0, 0, 0)
        renderer:halos()
        renderer:finish()
        renderer:endEffects()
        if _ < (view.frames or 150) then window.finish() end
    end
    return Picture.take()
end

local town = {}
for i = 0, 79 do
    for _, value in ipairs({(i % 10 - 4.5) * 24, 6, -700 - 24 * math.floor(i / 10), 0xffbb78, 1.4}) do town[#town + 1] = value end
end

local function difference(a, b)
    local most = 0
    for i = 1, #a.pixels, 4 do
        for k = 0, 2 do most = math.max(most, math.abs(a.pixels:byte(i + k) - b.pixels:byte(i + k))) end
    end
    return most
end

local dark, lit = shot({night = true}), shot({night = true, lamps = town})
local sky, glow = Picture.tone(dark, 0.5, 0.40), Picture.tone(lit, 0.5, 0.40)
print(("skyline points differ by %d, air above the town %.1f -> %.1f"):format(difference(dark, lit), sky[1], glow[1]))
assert(difference(dark, lit) > 60, "The distant lamps do not shine")
assert(glow[1] > sky[1] + 1.5 and glow[1] - sky[1] > glow[3] - sky[3], "The town has no warm glow above it")
assert(difference(shot({}), shot({lamps = town})) == 0, "The town shines by day")

local lamp = {40, 6, -300, 0xffbb78, 1.4}
local far = shot({night = true, lamps = lamp, frames = 1})
local near = shot({night = true, real = {40, 6, -300, 12, 0xffbb78, 1.4, true}, frames = 1})
print(("skyline lamp against a real one: %d"):format(difference(far, near)))
assert(difference(far, near) < 14, "A lamp jumps when its street is loaded")
print("PASS skyline")
