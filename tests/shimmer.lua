-- Hot air bends what lies far away or behind it. Close things and their edges keep still, nothing smears in collected
-- frames, and a hot road shows the sky far ahead only.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Materials = require("games.linden.scenery.materials")
window.open(800, 500, "Hot air", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)

-- A green and white striped wall 200 m ahead behind a red plate at 5 m, and a long road.
local walls, road = Geometry.new(), Geometry.new()
for i = -60, 60 do walls:box(0, i * 0.8, -200, 260, 0.4, 0.5, i % 2 == 0 and 0x00b000 or 0xe0ffe0) end
for i = -80, 80 do walls:box(i * 1.6, 0, -199.6, 0.5, 60, 0.2, 0x006000) end
walls:box(-1.2, 0.5, -5, 0.8, 1.6, 0.1, 0xff0000)
walls:upload()
road:box(0, -0.5, -400, 60, 1, 900, Materials.road + 0x303030)
road:upload()

local function shot(geometry, view)
    renderer:atmosphere(0.1, 0.9, 0.4, 0, 0, 0, 0, view.wet or 0)
    if view.heat or view.columns then renderer:heat(view.heat or 0, 0, view.columns or {}) end
    window.begin()
    for layer, span in ipairs({40, 150, 620}) do
        renderer:beginLayer(layer - 1, 0, 0, 0, 0.1, 0.9, 0.4, span)
        renderer:endShadow()
    end
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, 1.7, 0, 0, 1.7, -1, 60, 0x4888ba, 0xeecf8a, view.time or 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Mean difference in a region given as shares of the picture, from the upper left corner.
local function change(a, b, left, right, top, bottom)
    local sum, count = 0, 0
    for y = math.floor(top * a.height), math.ceil(bottom * a.height) - 1 do
        for x = math.floor(left * a.width), math.ceil(right * a.width) - 1 do
            local i = 4 * (y * a.width + x)
            for channel = 1, 3 do sum = sum + math.abs(a.pixels:byte(i + channel) - b.pixels:byte(i + channel)) end
            count = count + 3
        end
    end
    return sum / count
end

local cool = shot(road, {})
local mirage = shot(road, {heat = 1})
local far, near = change(cool, mirage, 0.48, 0.52, 0.504, 0.514), change(cool, mirage, 0.3, 0.7, 0.7, 1)
print(("hot road: %.1f far ahead, %.2f close by"):format(far, near))
assert(far > 8 and near < 0.02, "The road shows no sky or shows it too close")
local wet = shot(road, {wet = 1})
assert(change(wet, shot(road, {wet = 1, heat = 1}), 0.3, 0.7, 0.55, 1) < 0.02, "A wet road is hot")

-- The reference stops here, because its lens does not bend anything.
if not window.backend then
    print("PASS shimmer")
    return
end

local base = shot(walls, {})
assert(shot(walls, {heat = 0}).pixels == base.pixels, "Cool air changed the picture")
local function red(picture, i) return picture.pixels:byte(i + 1) > picture.pixels:byte(i + 2) + 25 end

-- The plate keeps every pixel, and no other pixel takes its colour.
local function keepsPlate(picture)
    for i = 0, 4 * (base.width * base.height - 1), 4 do
        local own = red(base, i)
        if own ~= red(picture, i) or own and picture.pixels:sub(i + 1, i + 3) ~= base.pixels:sub(i + 1, i + 3) then return false end
    end
    return true
end
local moved, last = 0, nil
for i = 1, 12 do
    local picture = shot(walls, {heat = 1, time = i / 20})
    moved = math.max(moved, change(base, picture, 0.6, 0.9, 0.46, 0.52))
    assert(keepsPlate(picture), "A close plate moves or its colour leaks")
    if last then assert(change(last, picture, 0.6, 0.9, 0.46, 0.52) > 0.05, "The air stands still") end
    last = picture
end
print(("far wall: %.2f"):format(moved))
assert(moved > 1.5, "The far wall does not shimmer")

-- A column 3 m ahead bends the wall behind it. The rest and a plate in front of it stay.
local function column(x, z) return {x, 1.2, z, 0, 1, 0, 0.5, 1} end
local pipe = shot(walls, {columns = column(0.8, -3), time = 0.3})
local behind, beside = change(base, pipe, 0.62, 0.68, 0.45, 0.62), change(base, pipe, 0.85, 1, 0, 1)
print(("behind a column: %.2f, beside it: %.2f"):format(behind, beside))
assert(behind > 1.5 and beside == 0, "The column bends the wrong part of the picture")
local hidden = shot(walls, {columns = column(-1.2 * 7 / 5, -7), time = 0.3})
assert(keepsPlate(hidden) and hidden.pixels ~= base.pixels, "Hot air bends what stands before it")

-- The lens bends the picture after the frames are collected, so they never remember it. The shifts repeat after
-- eight frames.
renderer:antialias(3)
local calm
for _ = 1, 24 do calm = shot(walls, {}) end
for i = 1, 7 do shot(walls, {heat = 1, columns = column(0.8, -3), time = i / 60}) end
local noise = change(calm, shot(walls, {}), 0, 1, 0, 1)
print(("left behind in collected frames: %.3f"):format(noise))
assert(noise < 0.25, "The shimmer smears")
print("PASS shimmer")
