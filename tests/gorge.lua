-- Between towers the walls get darker towards the street without an edge. A single tower keeps its light, and
-- walking on does not change the light of a place.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(420, 560, "Gorge test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if not window.backend then
    print("SKIP gorge | the picture is measured with the film only")
    return
end
local tall, eye = 84, {-5, 40, 0}

-- A tower in front of the camera, and the opposite side of the street behind it.
local function street(narrow)
    local geometry = Geometry.new()
    geometry:box(0, -0.05, 0, 400, 0.1, 400, 0x909090)
    geometry:box(23, tall / 2, 0, 30, tall, 120, 0xb0b0b0)
    if narrow then geometry:box(-23, tall / 2, 0, 30, tall, 120, 0xb0b0b0) end
    geometry:upload()
    return geometry
end

-- Bake the sky around a place of the player, then look at the tower.
local function shot(geometry, x, y, z)
    renderer:film({hdr = true})
    renderer:atmosphere(0.3, 0.9, 0.2, 0, 1, 0, 0, 0)
    window.begin()
    renderer:beginCover(x, y, z)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:endCover()
    for _ = 1, 12 do renderer:bakeSky() end
    renderer:beginShadow(0, 0, 0.3, 0.9, 0.2, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(eye[1], eye[2], eye[3], 8, eye[2], eye[3], 140, 0x8898a8, 0x8898a8, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- The brightness of the wall at a height.
local function wall(picture, height)
    local v = 0.5 - 0.5 * (height - eye[2]) / (8 - eye[1]) / math.tan(math.rad(70))
    return Picture.tone(picture, 0.5, v)[2]
end

local function column(picture)
    local tones = {}
    for height = 8, 72, 4 do tones[#tones + 1] = wall(picture, height) end
    return tones
end

local narrow, single = street(true), street(false)
local deep, free = column(shot(narrow, 0, 0, 0)), column(shot(single, 0, 0, 0))
local step, spread = 0, 0
for i = 2, #deep do
    step = math.max(step, math.abs(deep[i] - deep[i - 1]))
    spread = math.max(spread, math.abs(free[i] - free[1]))
end
print(("gorge wall %.1f at the street, %.1f near the roof, largest step %.1f | single tower varies by %.1f"):format(
    deep[1], deep[#deep], step, spread))
assert(deep[#deep] > 1.15 * deep[1], "The street between the towers is as light as their roofs")
assert(step < 0.35 * (deep[#deep] - deep[1]), "The light changes along an edge")
assert(spread < 0.25 * (deep[#deep] - deep[1]), "A single tower lost light")

-- The block of air begins a little below the player, so leave out the lowest places.
local function moved(x, y, z)
    local there, most = column(shot(narrow, x, y, z)), 0
    for i = 3, #deep do most = math.max(most, math.abs(there[i] - deep[i])) end
    return most
end
local walk, climb = math.max(moved(0, 0, 12), moved(0, 0, 36)), math.max(moved(0, 7, 0), moved(0, 13, 0))
print(("gorge after walking on differs by %.2f, after climbing by %.2f"):format(walk, climb))
assert(walk < 0.6 and climb < 3, "The light of a place depends on the player")
print("PASS gorge")
