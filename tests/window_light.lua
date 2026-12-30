-- A lit window throws light on the ground in front of it and on the side of a box that faces it. Nothing changes behind
-- the wall, by day, beside a dark window or while the player walks.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Materials = require("games.linden.scenery.materials")
if not window.backend then
    print("SKIP window_light | the reference renderer has no such light")
    return
end
window.open(560, 420, "Window light test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)

-- A wall along x with a pane 1.4 m wide and 1.8 m high at each of these places. The street lies at positive z.
local function house(panes)
    local geometry = Geometry.new()
    geometry:box(0, -0.5, 0, 200, 1, 200, 0x9a9a9a)
    geometry:box(0, 2, -0.5, 40, 4, 1, 0x9a9a9a)
    for _, pane in ipairs(panes) do
        local lower, upper = Materials.window(pane.color + 0x567385)
        local a, b, lo, hi, z = pane.x - 0.7, pane.x + 0.7, 0.8, 2.6, pane.back and -1.05 or 0.05
        if pane.back then a, b = b, a end
        geometry:triangle(a, lo, z, b, lo, z, b, hi, z, lower)
        geometry:triangle(a, lo, z, b, hi, z, a, hi, z, upper)
    end
    geometry:box(8, 0.5, 3, 1, 1, 1, 0x9a9a9a)
    geometry:upload()
    return geometry
end

-- Bake the light around a player at x and look down on the street or on what lies behind the wall.
local function shot(geometry, glow, options)
    options = options or {}
    renderer:film({hdr = true, windows = glow})
    renderer:atmosphere(0.4, options.day and 0.8 or -0.6, 0.3, 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginCover(options.x or 0, 0, 0)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:endCover()
    for _ = 1, 9 do renderer:bakeSky() end
    renderer:beginShadow(0, 0, 0.4, 0.8, 0.3, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    local z = options.z or 0
    renderer:begin(0, 14, z, 0, 0, z - 0.01, 60, 0x101828, 0x101828, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

local metre = 0.5 / (14 * math.tan(math.rad(30)))
-- Brightness and warmth that the effect adds to the ground at this place.
local function gain(geometry, x, z, options)
    local before, after = shot(geometry, false, options), shot(geometry, true, options)
    local u, v = 0.5 + x * metre * before.height / before.width, 0.5 + (z - (options and options.z or 0)) * metre
    local dark, bright = Picture.tone(before, u, v), Picture.tone(after, u, v)
    return bright[2] - dark[2], (bright[1] - dark[1]) - (bright[3] - dark[3])
end

local lit = house({{x = 0, color = Materials.lit}})
local near, warmth = gain(lit, 0, 1.5)
local farther, beside, behind = gain(lit, 0, 5), gain(lit, 6, 1.5), gain(lit, 0, -3)
print(("window light: near %.1f, at five metres %.1f, beside %.1f, behind %.1f, warmth %.1f"):format(
    near, farther, beside, behind, warmth))
assert(near > 12 and near > 3 * farther and farther > 0.3, "The light does not fade along the pavement")
assert(near > 4 * beside and math.abs(behind) < 0.5, "Light goes where the window does not look")
assert(warmth > 4, "The light does not have the colour of the lamp")
assert(math.abs(gain(house({{x = 0, color = Materials.glass}}), 0, 1.5)) < 0.5, "A dark window shines")
assert(math.abs(gain(lit, 0, 1.5, {day = true})) < 0.5, "The window shines by day")
assert(gain(house({{x = 0, color = Materials.lit, back = true}}), 0, -2.6, {z = -2}) > 8, "The back of the house stays dark")

-- The block of air follows the player in steps of twelve metres. Nothing near it may change.
local here, there = shot(lit, true), shot(lit, true, {x = 18})
local worst = 0
for i = 2, #here.pixels, 4 do worst = math.max(worst, math.abs(here.pixels:byte(i) - there.pixels:byte(i))) end
print("largest change after a step of the block: " .. worst)
assert(worst <= 2, "The light jumps while walking")
print("PASS window_light")
