-- Two lamps over a patch of road. Only the water should move when another drop falls.
local shader = require("engine.client.shader")
local Materials = require("games.linden.scenery.materials")
local Picture = require("tests.picture")
window.open(720, 480, "Rain on paving", true)
window.limit(0)
local renderer = Renderer.new(512, shader)
renderer:grain(512)
renderer:antialias(0)

local function slab(color)
    local geometry = Geometry.new()
    geometry:box(0, -0.05, 0, 100, 0.1, 100, color)
    geometry:upload()
    return geometry
end

local road = slab(Materials.road + 0x414244)
local stone = slab(Materials.flags + 0x414244)
local paint = slab(Materials.chalk + 0xe7e2ce)
local wood = slab(Materials.planks + 0xab7848)

-- Change the reflected sky independently of the light that reaches the ground.
local function shot(ground, view)
    local x, time = view.shift or 0, view.time or 10
    renderer:atmosphere(0, -0.4, 0.9, 1, 1, view.rain or 0, 0, view.wet or 1)
    renderer:light(-1.4, 3.2, -2, 12, 0xffc882, 1.8, true)
    renderer:light(1.7, 3.2, -4.7, 12, 0x99ccff, 1.5, true)
    renderer:illuminate(x, 1.65, 6)
    window.begin()
    if view.roof then
        renderer:beginCover(0, 1, 0)
        renderer:draw(view.roof, 0, 0, 0, 0, 0, 0)
        renderer:endCover()
        for _ = 1, 9 do renderer:bakeSky() end
    end
    if view.sky then
        assert(renderer:beginReflection(0, 640))
        renderer:begin(x, -1.65, 6, x, 0.35, 0, 53, view.sky, view.sky, time, 7000)
        renderer:endReflection()
    end
    renderer:begin(x, 1.65, 6, x, -0.35, 0, 53, 0x172638, 0x172638, time, 7000)
    renderer:draw(ground, 0, 0, 0, 0, view.pitch or 0, 0)
    renderer:finish()
    return Picture.take()
end

-- Share of the ground that changes by more than the given number of red levels.
local function changed(a, b, threshold)
    local first, count = math.floor(0.28 * a.height) * a.width, 0
    for i = 4 * first + 1, #a.pixels, 4 do
        if math.abs(a.pixels:byte(i) - b.pixels:byte(i)) > threshold then count = count + 1 end
    end
    return count / (a.width * a.height - first)
end

-- Isolate the strong mirror response from the colour and texture of each slab.
local function reflected(ground, wet)
    return changed(shot(ground, {wet = wet, sky = 0xff0808}), shot(ground, {wet = wet, sky = 0x010101}), 80)
end

-- Keep the same world positions and vary only the signed distance to the edge of the road.
local function verge(style, distance)
    local geometry, samples = Geometry.new(), {}
    local color = style == -1 and 0x10beb9ac or 0x10879e58
    for _ = 1, 4 do
        for _, value in ipairs({0, color, distance, 5, 0, style}) do samples[#samples + 1] = value end
    end
    geometry:grid(-50, -50, 100, 2, samples)
    geometry:upload()
    return shot(geometry, {rain = 1})
end

for _, style in ipairs({-1, 0}) do
    local seam = changed(verge(style, -1e-8), verge(style, 1e-8), 3)
    assert(seam < 0.00005, ("Wear jumps at road edge %d on %.4f of the ground"):format(style, seam))
end

local still = shot(road, {})
assert(changed(still, shot(road, {time = 14}), 3) == 0, "The puddles move after the rain")
local jitter = changed(still, shot(road, {shift = 0.00025}), 3)
assert(jitter < 0.003, "The edges flicker")
local grain = changed(shot(road, {wet = 0}), shot(road, {wet = 0, shift = 0.00025}), 3)
assert(grain < 0.003, ("The dry grain flickers on %.4f of the ground"):format(grain))
local drops = changed(shot(road, {rain = 1}), shot(road, {rain = 1, time = 14}), 3)
local slope = changed(shot(road, {rain = 1, pitch = 0.16}), shot(road, {rain = 1, pitch = 0.16, time = 14}), 3)
assert(drops > 0.00005 and slope == 0, "Raindrops need standing water")

-- A gradient drains the pools. Measure just the reflected red light at fixed ground moisture.
local function hillside(rain, wet)
    local view = {rain = rain, wet = wet, pitch = math.atan(0.10), sky = 0xff0808}
    local bright = shot(road, view).pixels
    view.sky = 0x010101
    local dark = shot(road, view).pixels
    local red = 0
    for i = 1, #bright, 4 do red = red + bright:byte(i) - dark:byte(i) end
    return red
end

local after, shower, downpour = hillside(0, 1), hillside(0.3, 1), hillside(1, 1)
assert(after < shower and shower < downpour and downpour > 1.25 * after, "Rain should renew the film on a slope")
assert(hillside(1, 0.5) > hillside(0, 0.5), "Rain should reach a partly wet road")

local full, half, paving = reflected(road, 1), reflected(road, 0.5), reflected(stone, 1)
print(("Strong reflections on asphalt %.3f, half dry %.3f, on stone %.3f"):format(full, half, paving))
assert(full > 0.1 and full < 0.7 and half < 0.4 * full, "Puddles should recede as the road dries")
assert(paving > 0 and paving < full, "Paving should drain faster than asphalt")
assert(reflected(paint, 1) < 0.3 * full, "The markings disappear under the water")
assert(reflected(wood, 1) == 0, "Puddles on wooden boards")

-- Residual rain outside must leave the grain of dry asphalt alone. Bake the roof only for the last pair.
local plain = slab(Materials.asphalt + 0x414244)
assert(changed(shot(plain, {wet = 0}), shot(plain, {wet = 1}), 1) == 0, "Rain changed plain asphalt")
local roof = Geometry.new()
roof:box(0, 5, 0, 128, 0.2, 128, 0x808080)
roof:upload()
local dry = shot(road, {wet = 0, roof = roof})
assert(changed(dry, shot(road, {wet = 1, roof = roof}), 1) == 0, "Rain changed a sheltered road")
print("PASS wet_ground")
