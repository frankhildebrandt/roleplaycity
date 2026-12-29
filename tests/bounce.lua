-- A coloured wall tints what stands beside it. A grey wall and open ground keep their colour, and the tint fades
-- softly when the wall leaves the picture.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(560, 420, "Bounce test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if not window.backend then
    print("SKIP bounce | the reference renderer develops no film")
    return
end

local eye, fov = {0.6, 1.8, 1.5}, 50
local shade, open = {-1.25, 0, -4.75}, {2.2, 0, -4}

-- A bright floor with the shadow of a pillar and a wall of the given colour to the left of it.
local function yard(rgb)
    local geometry = Geometry.new()
    geometry:box(0, -0.05, -4, 14, 0.1, 14, 0xc8c8c8)
    geometry:box(-2, 1.5, -4, 0.2, 3, 6, rgb)
    geometry:box(-0.6, 0.6, -4.6, 0.5, 1.2, 0.5, 0xc8c8c8)
    geometry:upload()
    return geometry
end

-- Look horizontally along the wall, turned to the right by this angle.
local function shot(geometry, bounce, yaw)
    renderer:film({hdr = true, occlusion = true, bounce = bounce})
    renderer:atmosphere(0.7, 0.8, 0.2, 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginLayer(0, 0, 1, -4, 0.7, 0.8, 0.2, 40)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(eye[1], eye[2], eye[3], eye[1] + math.sin(yaw), eye[2], eye[3] - math.cos(yaw), fov,
                   0x4888ba, 0xeecf8a, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Where a point shows in the picture, as shares of its width and height.
local function place(point, yaw, picture)
    local x, y, z = point[1] - eye[1], point[2] - eye[2], point[3] - eye[3]
    local right, ahead = x * math.cos(yaw) + z * math.sin(yaw), x * math.sin(yaw) - z * math.cos(yaw)
    local half = math.tan(math.rad(fov / 2)) * ahead
    return 0.5 + 0.5 * right / half * picture.height / picture.width, 0.5 - 0.5 * y / half
end

local function warmth(picture, point, yaw)
    return Picture.warmth(picture, place(point, yaw, picture))
end

local red, grey = yard(0xb02018), yard(0x808080)
local plain, tinted = shot(red, false, 0), shot(red, true, 0)
local before, after = shot(grey, false, 0), shot(grey, true, 0)
local gain = warmth(tinted, shade, 0) - warmth(plain, shade, 0)
local sunlit = warmth(before, open, 0)
print(("bounce shade beside red %.3f -> %.3f, beside grey %.3f -> %.3f, in the sun %.3f"):format(
    warmth(plain, shade, 0), warmth(tinted, shade, 0), warmth(before, shade, 0), warmth(after, shade, 0), sunlit))
assert(gain > 0.15, "The red wall sends no light into the shade beside it")
-- The sky colours the shade blue. Sunlight from a grey wall leads back to the tone of the open ground at most.
assert(warmth(after, shade, 0) < sunlit, "A grey wall tints the shade")
assert(gain > 3 * (warmth(after, shade, 0) - warmth(before, shade, 0)), "The colour of the wall does not matter")
local ground, same = Picture.tone(plain, place(open, 0, plain)), Picture.tone(tinted, place(open, 0, tinted))
for i = 1, 3 do assert(math.abs(ground[i] - same[i]) < 0.6, "Open ground changed") end

-- The wall leaves on the left while the shaded ground stays in the picture.
local last, largest, final
for step = 0, 14 do
    local yaw = math.rad(step)
    final = warmth(shot(red, true, yaw), shade, yaw) - warmth(shot(red, false, yaw), shade, yaw)
    if last then largest = math.max(largest or 0, math.abs(final - last)) end
    last = final
end
print(("bounce while turning: %+.3f at the end, at most %.3f in one degree"):format(final, largest))
assert(largest < 0.25 * gain, "The tint jumps while the camera turns")
print("PASS bounce")
