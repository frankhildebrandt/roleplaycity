-- Clear glass shows what stands behind it from both sides, mirrors more at a flat angle and casts no shadow.
local shader = require("engine.client.shader")
local Materials = require("games.linden.scenery.materials")
local Picture = require("tests.picture")
window.open(560, 420, "Pane test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if not window.backend then
    print("SKIP panes | the reference renderer leaves panes out")
    return
end
renderer:film({hdr = true, polish = true, mirrors = true})

local glass = Materials.pane + 0xffffff

local function mesh(build)
    local geometry = Geometry.new()
    build(geometry)
    geometry:upload()
    return geometry
end

-- Red walls on both sides of the pane and at the end behind it, and a leafy bush that needs a pipeline of its own.
local function walls(g)
    g:box(0, -0.05, 0, 30, 0.1, 30, 0x909090)
    g:box(0, 2, -6, 14, 4, 0.2, 0xd01810)
    g:box(0, 2, 6, 14, 4, 0.2, 0xd01810)
    g:box(7, 2, -3, 0.2, 4, 5.8, 0xd01810)
end
local function bush(g)
    g:plant(1.2, 0, -4, 1.5, 0.4)
    g:box(1.2, 0.9, -4, 0.8, 1.2, 0.8, Materials.leaves + 0x4f8a35)
    g:still()
end
local function pane(g) g:box(0, 1.5, 0, 6, 3, 0.02, glass) end
local function tinted(g) g:box(0, 1.5, 0, 6, 3, 0.02, Materials.pane + 0x808080) end

local function shot(list, eye, target)
    renderer:atmosphere(0.2, 0.7, -0.7, 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginLayer(0, 0, 1, 0, 0.2, 0.7, -0.7, 40)
    for _, geometry in ipairs(list) do renderer:draw(geometry, 0, 0, 0, 0, 0, 0) end
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(eye[1], eye[2], eye[3], target[1], target[2], target[3], 50, 0x4888ba, 0xeecf8a, 0, 7000)
    for _, geometry in ipairs(list) do
        renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
        renderer:submit()
    end
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

local function change(a, b, u, v)
    local first, second = Picture.tone(a, u, v), Picture.tone(b, u, v)
    return math.max(math.abs(first[1] - second[1]), math.abs(first[2] - second[2]), math.abs(first[3] - second[3]))
end

local open, closed = {mesh(walls), mesh(bush)}, {mesh(walls), mesh(bush), mesh(pane)}
local function compare(eye, target, u, v)
    return change(shot(open, eye, target), shot(closed, eye, target), u, v)
end

local outside = compare({-1, 1.5, 4}, {-1, 1.5, -6}, 0.5, 0.5)
local inside = compare({-1, 1.5, -4}, {-1, 1.5, 6}, 0.5, 0.5)
local flat = compare({-2.9, 1.5, 0.45}, {2, 1.5, -0.3}, 0.5, 0.5)
local ground = compare({0, 3.6, 4}, {0, 0, 1.4}, 0.5, 0.5)
print(("panes change the wall by %.1f and %.1f of 255, at a flat angle by %.1f, the sunny ground by %.1f"):format(
    outside, inside, flat, ground))
assert(outside < 26 and inside < 26, "The pane hides what stands behind it")
assert(outside > 0.5 and inside > 0.5, "The pane mirrors nothing")
assert(flat > 2 * outside, "The mirror image does not grow at a flat angle")
assert(ground < 1, "The pane casts a shadow")

local eye, target = {0, 1.5, 4}, {0.4, 1.2, -6}
local plain = Picture.tone(shot(closed, eye, target), 0.5, 0.5)[1]
local dark = Picture.tone(shot({open[1], open[2], mesh(tinted)}, eye, target), 0.5, 0.5)[1]
print(("panes in grey dim the wall from %.1f to %.1f"):format(plain, dark))
assert(dark < 0.8 * plain and dark > 0.1 * plain, "A tint does not dim what stands behind the pane")

-- Neither the order of the calls nor a shared mesh with leaves changes the picture.
local one = mesh(function(g) pane(g) bush(g) walls(g) end)
local wanted = shot(closed, eye, target)
for name, list in pairs({order = {closed[3], closed[2], closed[1]}, mesh = {one}}) do
    local seen, largest = shot(list, eye, target), 0
    for i = 1, #wanted.pixels do largest = math.max(largest, math.abs(wanted.pixels:byte(i) - seen.pixels:byte(i))) end
    print(("panes with another %s differ by at most %d of 255"):format(name, largest))
    assert(largest <= 2, "The picture depends on the " .. name)
end
print("PASS panes")
