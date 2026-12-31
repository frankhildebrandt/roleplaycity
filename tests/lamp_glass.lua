-- Lights often hang a little below the glass of their lamp. Nearby nothing but the glass may look like the source of
-- the light. From afar, where the glass is smaller than a pixel, the lamp still shows as a point.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Cells = require("games.linden.environment.cells")
local View = require("games.linden.environment.view")
local Weather = require("games.linden.environment.weather")
window.open(560, 420, "Lamp glass test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
local clear = {0, 0, 0, 0, 0}
local below = 0.36
local glass = Geometry.new()
glass:box(0, 0, 0, 0.4, 0.3, 0.4, 0x18ffe3a2)
glass:upload()

-- Look straight at the light. The field of view shrinks with the distance, so the lamp keeps its size in the picture.
local function shot(distance, power, view)
    view = view or {}
    local now = view.climate
    renderer:atmosphere(0, -0.4, 0.5, 1, unpack(now and Cells.at(now, 0, 0) or clear))
    if now then renderer:fronts(now.base, View.fronts(now, 0, 0), view.fronts) end
    if power > 0 then renderer:light(0, 20, -distance, 8.6, 0xffc882, power, true) end
    renderer:illuminate(0, 20, 0)
    window.begin()
    renderer:begin(0, 20, 0, 0, 20, -10, 2 * math.deg(math.atan(1.4 / distance)), 0x101828, 0x101828, 0, 7000)
    renderer:draw(glass, 0, 20 + below, -distance, 0, 0, 0)
    if view.wall then renderer:draw(view.wall, 0, 20, -distance / 2, 0, 0, 0) end
    renderer:halos()
    renderer:finish()
    return Picture.take()
end

local function brightness(picture, height)
    return Picture.tone(picture, 0.5, 0.5 - height / 2.8)[1]
end

for _, distance in ipairs({8, 25, 60}) do
    local dark, lit = shot(distance, 0), shot(distance, 1.33)
    local background, spot = brightness(dark, 0), brightness(lit, 0)
    local beside, pane = brightness(lit, -0.25), brightness(lit, below)
    print(("lamp at %d m: below the glass %.0f -> %.0f, further down %.0f, glass %.0f"):format(
        distance, background, spot, beside, pane))
    local glow = spot - background
    assert(glow > 1 and glow < 45, "The glow should be faint in clear air")
    assert(spot < beside + 12, "A second bright spot hangs below the glass")
    assert(pane > spot + 100, "The glass is not the brightest part of the lamp")
end

-- A small front centred at z can cover either end of the view or just the air in between.
local function front(kind, z)
    local cell = {kind = kind, born = 0, stop = 600, x = -120, z = z, vx = 1, vz = 0, radius = 40, power = 1}
    return {base = clear, seconds = 120, cells = {cell}}
end

-- Just outside the dry halo, only moisture around the lamp should scatter any light.
local function rim(now, showFronts)
    return brightness(shot(60, 1.33, {climate = now, fronts = showFronts}), -1.3)
end

local dark = brightness(shot(60, 0), -1.3)
for _, kind in ipairs({1, 3}) do
    local lamp, eye = front(kind, -60), front(kind, 0)
    local inside, outside = rim(lamp), rim(eye)
    print(("lamp in %s: rim %.0f, looking out %.0f, background %.0f"):format(Cells.kinds[kind], inside, outside, dark))
    assert(inside > dark + 10, "A lamp in a front has no wider glow")
    assert(outside < dark + 2, "Moisture around the viewer widens a dry lamp")
    assert(rim(lamp, false) < dark + 2 and rim(eye, false) > dark + 7, "Disabling fronts must use the viewer's weather")
end

-- A bank halfway along the view dims the point. Rain at the lamp should not shrink it below the angular minimum.
local far = shot(300, 1.33)
local mist = shot(300, 1.33, {climate = front(3, -150)})
local rain = shot(300, 1.33, {climate = front(1, -300)})
print(("distant lamp: clear %.0f, through fog %.0f, in rain %.0f at centre and %.0f beside it"):format(
    brightness(far, 0), brightness(mist, 0), brightness(rain, 0), brightness(rain, -0.21)))
assert(brightness(far, 0) > brightness(shot(300, 0), 0) + 60, "A distant lamp has no bright centre")
assert(brightness(mist, 0) < brightness(far, 0) - 8, "Fog in the line of sight leaves a lamp undimmed")
assert(brightness(rain, -0.21) > 0.7 * brightness(rain, 0), "Rain shrinks a distant light to a pinprick")

-- The wall stands beyond the lamp's reach and must hide the whole halo.
local wall = Geometry.new()
wall:box(0, 0, 0, 6, 6, 0.2, 0x53504c)
wall:upload()
local blocked = {climate = front(1, -60), wall = wall}
assert(shot(60, 1.33, blocked).pixels == shot(60, 0, blocked).pixels, "The glow shines through a wall")

-- Walk past the red light at Ruby Rooms looking east. Isolate its glow against black as it crosses the near plane.
local function doorwayGlow(x)
    local y, z = 1.85, 11870.86
    renderer:atmosphere(0, -0.4, 0.5, 1, unpack(Weather.types.rain))
    renderer:light(-228.35, 2.1, 11870.28, 5.8, 0xe52029, 1.86, true)
    renderer:illuminate(x, y, z)
    window.begin()
    renderer:begin(x, y, z, x + 10, y, z, 58, 0, 0, 0, 7000)
    renderer:halos()
    renderer:finish()
    return brightness(Picture.take(), 0)
end

-- Cross the near plane in five millimetres, then step back three centimetres at a time.
local last, jump, peak = doorwayGlow(-228.630), 0, 0
assert(last < 1, "The halo reaches past the near plane")
for step = 0, 36 do
    local red = doorwayGlow(-228.635 - step * 0.03)
    jump = math.max(jump, math.abs(red - last))
    peak, last = math.max(peak, red), red
end
print(("doorway glow: largest step %.1f, peak %.1f"):format(jump, peak))
assert(jump < 4, "The entire halo disappears at the near plane")
assert(peak > 38, "The doorway light fades too soon")
print("PASS lamp_glass")
