-- Lights often hang a little below the glass of their lamp. Nearby nothing but the glass may look like the source of
-- the light. From afar, where the glass is smaller than a pixel, the lamp still shows as a point.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(560, 420, "Lamp glass test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
local below = 0.36
local glass = Geometry.new()
glass:box(0, 0, 0, 0.4, 0.3, 0.4, 0x18ffe3a2)
glass:upload()

-- Look straight at the light. The field of view shrinks with the distance, so the lamp keeps its size in the picture.
local function shot(distance, power)
    renderer:atmosphere(0, -0.4, 0.5, 1, 0, 0, 0, 0)
    if power > 0 then renderer:light(0, 20, -distance, 8.6, 0xffc882, power, true) end
    renderer:illuminate(0, 20, 0)
    window.begin()
    renderer:begin(0, 20, 0, 0, 20, -10, 2 * math.deg(math.atan(1.4 / distance)), 0x101828, 0x101828, 0, 7000)
    renderer:draw(glass, 0, 20 + below, -distance, 0, 0, 0)
    renderer:halos()
    renderer:finish()
    return Picture.take()
end

local function brightness(picture, height)
    return Picture.tone(picture, 0.5, 0.5 - height / 2.8)[1]
end

for _, distance in ipairs({8, 25, 60}) do
    local dark, lit = shot(distance, 0), shot(distance, 1.33)
    local spot, beside = brightness(lit, 0), brightness(lit, -0.25)
    print(("lamp at %d m: below the glass %.0f -> %.0f, further down %.0f, glass %.0f"):format(
        distance, brightness(dark, 0), spot, beside, brightness(lit, below)))
    assert(spot > brightness(dark, 0) + 1, "The lamp has lost its soft glow")
    assert(spot < beside + 12, "A second bright spot hangs below the glass")
    assert(brightness(lit, below) > spot + 100, "The glass is not the brightest part of the lamp")
end
local far = shot(300, 1.33)
assert(brightness(far, 0) > brightness(shot(300, 0), 0) + 60, "A distant lamp has no bright centre")
print("PASS lamp_glass")
