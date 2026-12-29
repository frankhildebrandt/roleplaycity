-- Jets keep to their path while their drops move, tear on the way, ring the water where they land and vanish behind
-- what stands before them.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Water = require("games.linden.scenery.fountains.water")
window.open(640, 480, "Fountain test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
local stage = Geometry.new()
stage:box(0, -0.55, 0, 60, 1, 60, 0x03335154)
stage:upload()
local wall = Geometry.new()
wall:box(0, 1, 2.2, 6, 3, 0.1, 0x404040)
wall:upload()

local function jet(count)
    local w = Water.new(0, 0)
    local x = w:jet(-1.2, 0, 0, 1.3, 4.6, 0, -0.05, {count = count, width = 0.016, spread = 0.02, cover = 0.9})
    return w:finish(), x
end
local stream, landing = jet(300)
assert(math.abs(landing) < 0.05, "The jet misses its place")
local function rings()
    local w = Water.new(0, 0)
    w:splash(0, -0.05, 0, 1, 0.9)
    return w:finish()
end

local function shot(mesh, seconds, view)
    view = view or {}
    renderer:film({hdr = view.hdr ~= false})
    renderer:atmosphere(0.4, view.night and -0.4 or 0.8, 0.4, view.night and 1 or 0, 0, 0, 0, 0)
    window.begin()
    if view.lamp then renderer:light(0, 1.2, 1, 6, 0xffa050, 1.4, true) end
    renderer:illuminate(0, 1, 4)
    renderer:beginShadow(0, 0, 0.4, 0.8, 0.4, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, 1.3, 4, 0, 0.5, 0, 45, 0x101828, 0x101828, seconds, 200)
    renderer:draw(stage, 0, 0, 0, 0, 0, 0)
    if view.wall then renderer:draw(wall, 0, 0, 0, 0, 0, 0) end
    renderer:halos()
    if mesh then renderer:particles(mesh) end
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- The pixels that changed, their middle and the change of red against blue.
local function change(a, b)
    local count, across, down, red, blue = 0, 0, 0, 0, 0
    for i = 0, #a.pixels / 4 - 1 do
        local r = b.pixels:byte(4 * i + 1) - a.pixels:byte(4 * i + 1)
        local g = b.pixels:byte(4 * i + 2) - a.pixels:byte(4 * i + 2)
        if math.abs(g) + math.abs(r) > 12 then
            count, across, down = count + 1, across + i % a.width / a.width - 0.5, down + math.floor(i / a.width) / a.height
        end
        red, blue = red + r, blue + b.pixels:byte(4 * i + 3) - a.pixels:byte(4 * i + 3)
    end
    local n = math.max(1, count)
    return {count = count, across = across / n, down = down / n, warmth = red / math.max(1, blue)}
end

-- The water of the stage moves as well, so compare pictures of the same moment.
local clear, one, two = shot(nil, 3), shot(stream, 3), shot(stream, 3.05)
local first, second = change(clear, one), change(shot(nil, 3.05), two)
local moved = change(one, two)
print(("fountain jet %d and %d pixels at %.2f, moved %d"):format(first.count, second.count, first.across, moved.count))
assert(first.count > 900 and math.abs(first.count - second.count) < 0.25 * first.count, "The jet flickers or is missing")
assert(math.abs(first.across - second.across) < 0.02 and moved.count > 0.4 * first.count, "The drops stand still")
assert(change(shot(nil, 3, {hdr = false}), shot(stream, 3, {hdr = false})).count > 900, "Jets need no film")
assert(change(shot(nil, 3, {wall = true}), shot(stream, 3, {wall = true})).count == 0, "The jet shows through a wall")

local splash = rings()
local small, wide = change(clear, shot(splash, 3)), change(shot(nil, 3.6), shot(splash, 3.6))
print(("fountain rings %d and %d pixels"):format(small.count, wide.count))
assert(small.count > 800 and wide.count > 800 and small.down > 0.5, "No rings where the water lands")

local dark = change(shot(nil, 3, {night = true}), shot(stream, 3, {night = true}))
local lit = change(shot(nil, 3, {night = true, lamp = true}), shot(stream, 3, {night = true, lamp = true}))
print(("fountain warmth at night %.2f, beside a lamp %.2f"):format(dark.warmth, lit.warmth))
assert(lit.warmth > 1.3 * dark.warmth, "The lamp does not light the water")
print("PASS fountain")
