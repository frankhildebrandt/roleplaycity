-- A flash lights the ground, the sky and a wet street for a moment. Rooms stay dark and the eye recovers at once.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(480, 360, "Storm test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
renderer:film({hdr = true, iris = true, billows = true})
local street = Geometry.new()
street:box(0, -0.5, 0, 400, 1, 400, 0x8a8a8a)
street:upload()

-- The strike hits 900 metres ahead. Render some frames and keep the last one.
local function shot(light, frames, storm)
    for i = 1, frames or 1 do
        renderer:atmosphere(0.2, -0.6, 0.6, 1, 1, 1, 0.3, 1, storm or 1)
        renderer:lightning(40, -900, light)
        window.begin()
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        renderer:begin(0, 1.7, 0, 0, 1.7, -10, 60, 0x101828, 0x101828, 12, 7000)
        renderer:draw(street, 0, 0, 0, 0, 0, 0)
        renderer:finish()
        renderer:endEffects()
        if i < (frames or 1) then window.finish() end
    end
    return Picture.take()
end

local function ground(picture) return Picture.tone(picture, 0.5, 0.85)[2] end
local function far(picture) return Picture.tone(picture, 0.5, 0.53)[2] end
local dark = shot(0, 60)
local lit, after = shot(1), shot(0)
for _ = 1, 3 do shot(1) end
local later = shot(0, 60)
print(("storm ground %.0f -> %.0f -> %.0f, one second later %.0f, haze %.0f -> %.0f"):format(
    ground(dark), ground(lit), ground(after), ground(later), far(dark), far(lit)))
assert(ground(lit) > 1.5 * ground(dark) and far(lit) > 1.5 * far(dark), "The flash lights nothing")
assert(math.abs(ground(after) - ground(dark)) < 4 and math.abs(ground(later) - ground(dark)) < 2, "The flash dims the eye")
assert(shot(0, 1, 0).pixels ~= dark.pixels)
print("PASS storm")
