-- A glowing tube lights the wall behind it and the street in its own colour, as a strip along its whole length. Nothing
-- arrives behind the wall, by day or where the game has already placed a lamp for it.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
if not window.backend then
    print("SKIP neon | the reference renderer has no such light")
    return
end
window.open(560, 420, "Neon test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
local font = require("engine.client.fonts").new().bold

local red = 0x18ff2010

-- A wall along x with a tube seven metres long in front of it. The street lies at positive z.
local function house(tube)
    local geometry = Geometry.new()
    geometry:box(0, -0.5, 0, 200, 1, 200, 0x9a9a9a)
    geometry:box(0, 3, -0.15, 40, 6, 0.3, 0x9a9a9a)
    if tube then geometry:box(0, 3, 0.08, 7, 0.05, 0.05, tube) end
    geometry:upload()
    return geometry
end

-- Bake the light around a player at x and look at the house from the street, from above or from behind.
local function frame(geometry, options)
    renderer:film({hdr = true, windows = not options.off})
    renderer:atmosphere(0.4, options.day and 0.8 or -0.6, 0.3, options.day and 0 or 1, 0, 0, 0, 0)
    window.begin()
    if options.lamp then renderer:light(0, 3, 0.6, 4, options.lamp, 0.0001) end
    renderer:illuminate(0, 2, 0)
    renderer:beginCover(options.x or 0, 0, 0)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:endCover()
    for _ = 1, 9 do renderer:bakeSky() end
    renderer:beginShadow(0, 0, 0.4, 0.8, 0.3, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    local side = options.behind and -1 or 1
    renderer:begin(0, 4, 12 * side, 0, 2.5, 0, 60, 0x101828, 0x101828, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    overlay.beginSigns(0, 4, 12 * side, 1)
    if options.letters then font:sign("NEON", 0, 3, 0.1, 1, 0, 0x20ff40, 0.05, 3) end
    overlay.endSigns()
    renderer:finish()
    renderer:endEffects()
end

-- The red, green and blue that the effect adds at some places.
local function gains(geometry, places, options)
    options = options or {}
    local tones = {}
    for run = 1, 2 do
        options.off = run == 1
        -- Letters light the block that is baked after they have been drawn.
        frame(geometry, options)
        window.finish()
        frame(geometry, options)
        local w, h = window.size()
        local points = {}
        for i, place in ipairs(places) do
            local u, v = renderer:project(place[1], place[2], place[3])
            points[i] = {u / w, v / h}
        end
        local picture = Picture.take()
        tones[run] = {}
        for i, point in ipairs(points) do tones[run][i] = Picture.tone(picture, point[1], point[2]) end
    end
    local result = {}
    for i in ipairs(places) do
        result[i] = {tones[2][i][1] - tones[1][i][1], tones[2][i][2] - tones[1][i][2], tones[2][i][3] - tones[1][i][3]}
    end
    return result
end

local tube = house(red)
local middle, aside, above, past, street = unpack(gains(tube, {{0, 2.2, 0}, {2.8, 2.2, 0}, {0, 5.4, 0}, {6, 3, 0}, {0, 0, 1.5}}))
print(("neon: below the tube %.1f, near its end %.1f, two metres above %.1f, beyond its end %.1f, on the street %.1f"):format(
    middle[1], aside[1], above[1], past[1], street[1]))
assert(middle[1] > 25 and street[1] > 4, "The tube lights neither wall nor street")
assert(middle[1] > 3 * middle[2] and middle[1] > 3 * middle[3], "The light does not have the colour of the tube")
assert(aside[1] > 0.6 * middle[1] and above[1] < 0.6 * middle[1] and past[1] < 0.6 * middle[1], "A long tube shines as a round spot")

local function strongest(tone) return math.max(math.abs(tone[1]), math.abs(tone[2]), math.abs(tone[3])) end
local back = gains(tube, {{0, 3, -0.3}, {0, 0, -1.5}}, {behind = true})
assert(strongest(back[1]) < 1 and strongest(back[2]) < 1, "Light passes through the wall")
assert(strongest(gains(tube, {{0, 2.2, 0}}, {day = true})[1]) < 0.5, "The tube shines by day")
assert(strongest(gains(house(), {{0, 2.2, 0}})[1]) < 0.5, "A dark wall shines")

local replaced, other = gains(tube, {{0, 2.2, 0}}, {lamp = 0xff2010})[1], gains(tube, {{0, 2.2, 0}}, {lamp = 0x2040ff})[1]
print(("beside a lamp of its colour %.1f, beside another one %.1f"):format(replaced[1], other[1]))
assert(replaced[1] < 0.6 * middle[1] and other[1] > 0.9 * middle[1], "A lamp and its tube count twice")

local letters = gains(house(), {{0, 1.9, 0}}, {letters = true})[1]
print(("lit letters add %.1f green and %.1f red"):format(letters[2], letters[1]))
assert(letters[2] > 5 and letters[2] > 2 * letters[1], "Lit letters leave their wall dark")

-- The block of air follows the player in steps of twelve metres.
local here, there = gains(tube, {{0, 2.2, 0}})[1], gains(tube, {{0, 2.2, 0}}, {x = 18})[1]
assert(math.abs(here[1] - there[1]) <= 2, "The light jumps while walking")
print("PASS neon")
