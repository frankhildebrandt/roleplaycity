-- The exposure follows the picture like an eye: a dim room gains light after a while, the street behind its door dazzles
-- for a moment, nights stay dark and a single lamp changes nothing.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(420, 320, "Iris test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if not window.backend then
    print("SKIP iris | the reference renderer has no film")
    return
end
local function wall(color)
    local g = Geometry.new()
    g:box(0, 0, -6, 60, 60, 0.2, color)
    g:upload()
    return g
end
local dim, sunny, dark = wall(0x3c3834), wall(0xd8d0c4), wall(0x202428)
local place = 0

-- Look at a wall for a number of frames and return the brightness of its middle and of its left side.
local function look(view)
    place = view.place or place
    for i = 1, view.frames do
        window.begin()
        renderer:atmosphere(0, view.night and -0.4 or 0.8, 0.5, view.night and 1 or 0, 0, 0, 0, 0)
        if view.lamp then renderer:light(place + 3.6, 1.6, -5, 9, 0xffe0b0, 3, true) end
        renderer:illuminate(place, 0, 0)
        renderer:beginLayer(0, place, 0, 0, 0.1, 0.6, 0.8, 40)
        renderer:endShadow()
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        if view.studio then
            renderer:studio(3, 0, 40, 210, 160)
        else
            renderer:begin(place, 0, 0, place, 0, -10, 60, 0x101828, 0x101828, 0, 200)
        end
        renderer:draw(view.wall, view.studio and 0 or place, 0, 0, 0, 0, 0)
        renderer:halos()
        renderer:finish()
        renderer:endEffects()
        if i < view.frames then window.finish() end
    end
    local picture = Picture.take()
    return Picture.tone(picture, 0.5, 0.5)[2], Picture.tone(picture, 0.08, 0.5)[2]
end

local function switch(on) renderer:film({hdr = true, iris = on}) end

switch(false)
local plain, bright, black = look({wall = dim, frames = 2}), look({wall = sunny, frames = 2}), look({wall = dark, night = true, frames = 2})
local _, beside = look({wall = dim, night = true, lamp = true, frames = 2})
local shown = look({wall = dim, studio = true, frames = 2})
switch(true)

look({wall = sunny, frames = 400})
local seen = {}
for i = 1, 12 do seen[i] = look({wall = dim, frames = i == 1 and 1 or 20}) end
print(("iris dim room %.0f -> %.0f, without %.0f"):format(seen[1], seen[12], plain))
assert(seen[12] > seen[1] + 5 and seen[12] > plain + 3, "A dim room does not gain light")
for i = 2, 12 do assert(seen[i] >= seen[i - 1] - 0.1, "The exposure swings") end
assert(seen[2] - seen[1] < 0.5 * (seen[12] - seen[1]), "The eye does not take its time")

local first = look({wall = sunny, frames = 1})
local last = look({wall = sunny, frames = 300})
print(("iris street %.0f -> %.0f, without %.0f"):format(first, last, bright))
assert(first > last + 3, "The street does not dazzle")

look({wall = dim, frames = 1})
local jump = look({wall = dim, place = 100, frames = 1})
local stayed = look({wall = dim, frames = 200})
print(("iris after a jump %.0f -> %.0f"):format(jump, stayed))
assert(math.abs(jump - stayed) < 1.5, "After a jump the eye is not used to the place")

local night = look({wall = dark, place = 0, night = true, frames = 300})
print(("iris night %.1f, without %.1f"):format(night, black))
assert(math.abs(night - black) < 1, "The night loses its darkness")
look({wall = dim, night = true, frames = 300})
local _, lit = look({wall = dim, night = true, lamp = true, frames = 200})
print(("iris beside a lamp at the edge %.1f, without %.1f"):format(lit, beside))
assert(math.abs(lit - beside) < 1.5, "A lamp at the edge pulls the picture along")
assert(math.abs(look({wall = dim, studio = true, frames = 30}) - shown) < 0.5, "The studio changes")
print("PASS iris")
