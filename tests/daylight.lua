-- The sky lights a room through its clear pane, most of all beside it. A room without a window, the night, the street and
-- the pane between two rooms change nothing, and nothing jumps while the player walks.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Materials = require("games.linden.scenery.materials")
if not window.backend then
    print("SKIP daylight | the reference renderer has no such light")
    return
end
window.open(560, 420, "Daylight test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
local grey = 0x9a9a9a

-- A room of 8 by 9 metres below a flat roof that opens to positive z. A second one without a window lies behind it.
local function house(options)
    local geometry = Geometry.new()
    geometry:box(0, -0.5, 0, 200, 1, 200, grey)
    geometry:box(0, 3.1, -9, 8.4, 0.2, 18.4, grey)
    for side = -1, 1, 2 do geometry:box(4.1 * side, 1.5, -9, 0.2, 3, 18.4, grey) end
    geometry:box(0, 1.5, -18.1, 8.4, 3, 0.2, grey)
    if options.inner then geometry:box(0, 1.5, -9, 8, 3, 0.012, Materials.pane + 0xf2f6f4)
    else geometry:box(0, 1.5, -9, 8, 3, 0.2, grey) end
    if options.open then
        geometry:box(0, 0.3, 0, 8.4, 0.6, 0.2, grey)
        geometry:box(0, 1.8, 0, 7.6, 2.4, 0.012, Materials.pane + 0xf2f6f4)
    else
        geometry:box(0, 1.5, 0, 8.4, 3, 0.2, grey)
    end
    geometry:upload()
    return geometry
end

local shut, open, inner = house({}), house({open = true}), house({inner = true})

-- Bake the light around a player at x and look down at the floor from below the roof.
local function shot(geometry, daylight, z, options)
    options = options or {}
    renderer:film({hdr = true, daylight = daylight})
    renderer:atmosphere(-0.2, options.night and -0.6 or 0.8, options.sun or -0.5, 0, options.night and 1 or 0, 0, 0, 0)
    window.begin()
    renderer:beginCover(options.x or 0, 0, 0)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:endCover()
    for _ = 1, 9 do renderer:bakeSky() end
    renderer:beginShadow(0, 0, -0.2, 0.8, -0.5, 16)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, 2.6, z, 0, 0, z - 0.01, 60, 0x101828, 0x101828, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Green light that the effect adds in the middle of the floor.
local function gain(geometry, z, options)
    local before, after = shot(geometry, false, z, options), shot(geometry, true, z, options)
    return Picture.tone(after, 0.5, 0.5)[2] - Picture.tone(before, 0.5, 0.5)[2]
end

local near, back, behind = gain(open, -1.8), gain(open, -7.5), gain(open, -14)
local street, night = gain(open, 3), gain(open, -1.8, {night = true})
print(("daylight: at the window %.1f, at the back wall %.1f, behind it %.1f, on the street %.1f, at night %.1f"):format(
    near, back, behind, street, night))
assert(near > 12 and near > 1.8 * back and back > 1, "The room does not get darker with the distance to the window")
assert(math.abs(behind) < 1.5, "Light comes through the wall")
assert(math.abs(street) < 0.5 and night < 0.4 * near, "The light does not come from the sky")
assert(math.abs(gain(shut, -1.8)) < 0.5, "A room without a window has daylight")
assert(math.abs(gain(inner, -7.5)) < 0.5, "A pane between two rooms shines")

local here, there = shot(open, true, -3), shot(open, true, -3, {x = 18})
local worst = 0
for i = 2, #here.pixels, 4 do worst = math.max(worst, math.abs(here.pixels:byte(i) - there.pixels:byte(i))) end
print("largest change after a step of the block: " .. worst)
assert(worst <= 2, "The light jumps while walking")
print("PASS daylight")
