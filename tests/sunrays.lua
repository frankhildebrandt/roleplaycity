-- The sun shines through fog next to a tower, the air in its shadow stays darker, and rooms and clear days keep their look.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(560, 400, "Sun ray test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if not window.backend then
    print("SKIP sunrays | the reference renderer has no film")
    return
end
local tower, room = Geometry.new(), Geometry.new()
tower:box(0, -0.5, 0, 400, 1, 400, 0x707070)
tower:box(0, 12, -30, 8, 24, 8, 0x707070)
tower:upload()
room:box(0, -0.5, 0, 12, 1, 12, 0x707070)
room:box(0, 4, 0, 12.4, 0.4, 12.4, 0x707070)
for side = -1, 1, 2 do
    room:box(6.1 * side, 2, 0, 0.2, 4, 12.4, 0x707070)
    room:box(0, 2, 6.1 * side, 12.4, 4, 0.2, 0x707070)
end
room:upload()

-- Look towards a low sun behind the scene, from a place that can move a little to the side.
local function shot(geometry, fog, rays, aside, edges)
    renderer:film({hdr = true, sunrays = rays})
    renderer:antialias(edges or 0)
    local frames = edges == 3 and 8 or 1
    for i = 1, frames do
        renderer:atmosphere(0, 0.35, -0.94, 0, 0.1, 0, fog, 0)
        window.begin()
        renderer:beginLayer(0, 0, 0, 0, 0, 0.35, -0.94, 40)
        renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
        renderer:endShadow()
        renderer:beginLayer(1, 0, 0, 0, 0, 0.35, -0.94, 140)
        renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
        renderer:endShadow()
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        renderer:begin(aside or 0, 1.7, 5, aside or 0, 5, -10, 60, 0x9aa4b0, 0x9aa4b0, 0, 7000)
        renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
        renderer:finish()
        renderer:endEffects()
        if i < frames then window.finish() end
    end
    return Picture.take()
end

local function gain(geometry, fog, u, v)
    return Picture.tone(shot(geometry, fog, true), u, v)[2] - Picture.tone(shot(geometry, fog, false), u, v)[2]
end

local function largest(a, b)
    local most = 0
    for i = 2, #a.pixels, 4 do most = math.max(most, math.abs(a.pixels:byte(i) - b.pixels:byte(i))) end
    return most
end

local beside, behind = gain(tower, 1, 0.72, 0.3), gain(tower, 1, 0.5, 0.62)
local clear = gain(tower, 0, 0.72, 0.3)
print(("sunrays beside the tower %+.0f, in its shadow %+.0f, on a clear day %+.0f"):format(beside, behind, clear))
assert(beside > 10, "The sun does not light the fog")
assert(behind < beside - 10, "The tower casts no shadow into the fog")
assert(math.abs(clear) < beside / 2, "A clear day looks hazy")
assert(gain(room, 1, 0.5, 0.5) <= 0.5, "The sun shines into a room without windows")

-- A camera that moves by less than a pixel must not make the pattern of the search visible.
for _, edges in ipairs({1, 3}) do
    local moved = largest(shot(tower, 1, true, 30, edges), shot(tower, 1, true, 30.002, edges))
    print(("sunrays edge filter %d, largest change %d"):format(edges, moved))
    assert(moved < 26, "The rays crawl")
end
print("PASS sunrays")
