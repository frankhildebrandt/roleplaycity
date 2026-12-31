-- Small lamps out of focus become even, round discs that get narrower towards the corners. A sharp plate keeps its
-- edge and does not shine into the blur behind it. A blurred plate in front fades over the sharp wall.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
if not window.backend then
    print("SKIP bokeh | the reference renderer keeps a simple blur")
    return
end
window.open(800, 500, "Depth of field", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:film({hdr = true})
renderer:antialias(0)
local across = 2 * math.tan(math.rad(30))

-- Place a box by its middle and size as shares of the picture height, seen from the origin.
local function plate(geometry, depth, x, y, w, h, color)
    local size = across * depth
    geometry:box(x * size, (y - h / 2) * size, -depth - 0.01, w * size, h * size, 0.02, color)
end

local function scene(build)
    local geometry = Geometry.new()
    plate(geometry, 40, 0, 0, 4, 3, 0x0a0a0a)
    build(geometry)
    geometry:upload()
    return geometry
end

local function shot(geometry, blur, focus)
    renderer:atmosphere(0, 0.3, 1, 0, 0, 0, 0, 0)
    window.begin()
    for layer, span in ipairs({40, 150, 620}) do
        renderer:beginLayer(layer - 1, 0, 0, 0, 0, 0.3, 1, span)
        renderer:endShadow()
    end
    renderer:beginEffects(0, blur, focus, 0, 1 / 60)
    renderer:begin(0, 0, 0, 0, 0, -1, 60, 0, 0, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Brightness at a place given like in plate(), moved by some pixels.
local function light(picture, x, y, dx, dy)
    local column = math.floor(picture.width / 2 + x * picture.height + (dx or 0))
    local row = math.floor(picture.height / 2 - y * picture.height + (dy or 0))
    return picture.pixels:byte(4 * (row * picture.width + column) + 2)
end

-- Pixels along a direction in which a disc is brighter than half its middle.
local function width(picture, x, y, dx, dy)
    local count, half = 0, light(picture, x, y) / 2
    for i = -40, 40 do if light(picture, x, y, i * dx, i * dy) > half then count = count + 1 end end
    return count
end

local lamps = scene(function(geometry)
    for _, place in ipairs({{0, 0}, {0.7, 0.42}}) do plate(geometry, 30, place[1], place[2], 0.008, 0.008, 0xffffff) end
end)
local off, blurred, weak = shot(lamps, 0, 1.5), shot(lamps, 1, 1.5), shot(lamps, 0.33, 1.5)
local scale = off.height / 500
local flat, high, slant = width(blurred, 0, 0, 1, 0), width(blurred, 0, 0, 0, 1), width(blurred, 0, 0, 0.707, 0.707)
local small, before = width(weak, 0, 0, 1, 0), width(off, 0, 0, 1, 0)
print(("disc: %d wide, %d high, %d slanted, %d at a third of the strength, %d in focus"):format(
    flat, high, slant, small, before))
assert(flat > 2.2 * before and flat > 9 * scale, "The lamp does not become a disc")
assert(math.abs(flat - high) <= 2 * scale and math.abs(flat - slant) <= 2 * scale, "The disc is not round")
assert(small > before and small < 0.8 * flat, "The disc ignores the strength")
local low, top = 255, 0
for i = -math.floor(flat / 4), math.floor(flat / 4) do
    local value = light(blurred, 0, 0, i, 0)
    low, top = math.min(low, value), math.max(top, value)
end
print(("light inside the disc: %d to %d"):format(low, top))
assert(low > 60 and low > 0.75 * top, "The disc has gaps")
local radial, crosswise = width(blurred, 0.7, 0.42, 0.857, -0.515), width(blurred, 0.7, 0.42, 0.515, 0.857)
print(("disc near the corner: %d towards it, %d across"):format(radial, crosswise))
assert(radial < 0.9 * crosswise, "The disc stays round near the corner")

-- The edge of the plate lies at 0.2. Nothing of it may show beyond, and nothing on it may change.
local sharp = scene(function(geometry) plate(geometry, 1.5, 0, 0, 0.4, 0.4, 0xffffff) end)
local hard, soft = shot(sharp, 0, 1.5), shot(sharp, 1, 1.5)
for i = 3, 20 do
    assert(light(soft, 0.2, 0, i) <= light(hard, 0.2, 0, i) + 2, "The sharp plate has a seam")
    assert(math.abs(light(soft, 0.2, 0, -i) - light(hard, 0.2, 0, -i)) <= 1, "The sharp plate changed")
end

-- Focus on the wall with the plate right in front of the lens. Its rim runs evenly into it on both sides of its edge.
local close = scene(function(geometry) plate(geometry, 0.7, 0, 0, 0.4, 0.4, 0xffffff) end)
local near = shot(close, 1, 32)
local inside, outside, last = light(near, 0.2, 0, -30), light(near, 0.2, 0, 30), 255
local steps = 0
for i = -30, 30 do
    local value = light(near, 0.2, 0, i)
    assert(value <= last + 2, "The soft rim has a ring")
    if value < inside - 10 and value > outside + 10 then steps = steps + 1 end
    last = value
end
print(("rim of the blurred plate: %d pixels, %d at its edge between %d and %d"):format(
    steps, light(near, 0.2, 0), outside, inside))
assert(steps > 6 * scale, "The foreground keeps a hard rim")
assert(light(near, 0.2, 0, -3) < inside and light(near, 0.2, 0, 3) > outside + 5, "The rim fades on one side only")
assert(shot(lamps, 0, 1.5).pixels == off.pixels, "The blur outlived its frame")

-- Collected frames shift the scene by parts of a pixel. The disc of a tiny lamp has to stay calm.
renderer:antialias(3)
for _ = 1, 24 do shot(lamps, 1, 1.5) end
low, top = 255, 0
for _ = 1, 8 do
    local value = light(shot(lamps, 1, 1.5), 0, 0, 2, 1)
    low, top = math.min(low, value), math.max(top, value)
end
print(("light of a resting disc with TAA: %d to %d"):format(low, top))
assert(low > 60 and top - low <= 3, "The disc flickers")
print("PASS bokeh")
