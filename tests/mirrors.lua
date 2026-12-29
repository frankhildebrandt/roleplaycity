-- Car paint mirrors the wall behind it. Dull ground stays as it is, and the image fades softly when the wall leaves
-- the picture.
local shader = require("engine.client.shader")
local Materials = require("games.linden.scenery.materials")
local Picture = require("tests.picture")
window.open(560, 420, "Mirror test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if not window.backend then
    print("SKIP mirrors | the reference renderer keeps no picture")
    return
end

local eye = {0, 1.0, 3}
local dark = 0x303030

-- A low plate of the given material before a bright red wall.
local function yard(plate)
    local geometry = Geometry.new()
    geometry:box(0, -0.05, -4, 14, 0.1, 14, plate)
    geometry:box(0, 1.5, -6, 14, 3, 0.2, 0xd01810)
    geometry:upload()
    return geometry
end

local function frame(geometry, mirrors, pitch)
    renderer:film({hdr = true, polish = true, mirrors = mirrors})
    renderer:atmosphere(0.3, 0.8, 0.6, 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginLayer(0, 0, 1, -4, 0.3, 0.8, 0.6, 40)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(eye[1], eye[2], eye[3], eye[1], eye[2] + math.sin(pitch), eye[3] - math.cos(pitch), 50,
                   0x4888ba, 0xeecf8a, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
end

-- The second frame can look back at the first one.
local function shot(geometry, mirrors, pitch)
    frame(geometry, mirrors, pitch)
    window.finish()
    frame(geometry, mirrors, pitch)
    return Picture.take()
end

-- The plate two metres before the wall, wherever this pitch shows it.
local function warmth(picture, pitch)
    local angle = math.atan(-eye[2] / (eye[3] + 4)) - pitch
    return Picture.warmth(picture, 0.5, 0.5 - 0.5 * math.tan(angle) / math.tan(math.rad(25)))
end

local paint, dull = yard(Materials.lacquer + dark), yard(dark)
local plain, mirrored = warmth(shot(paint, false, 0), 0), warmth(shot(paint, true, 0), 0)
local before, after = warmth(shot(dull, false, 0), 0), warmth(shot(dull, true, 0), 0)
print(("mirrors red on paint %.3f -> %.3f, on dull ground %.3f -> %.3f"):format(plain, mirrored, before, after))
assert(mirrored > 1.15 * plain, "The paint does not mirror the red wall")
assert(math.abs(after - before) < 0.005, "Dull ground mirrors the wall")

-- The wall leaves at the top while the plate stays in the picture.
local last, largest, final = nil, 0, nil
for step = 0, 34 do
    local pitch = -math.rad(step)
    final = warmth(shot(paint, true, pitch), pitch) - warmth(shot(paint, false, pitch), pitch)
    if last then largest = math.max(largest, math.abs(final - last)) end
    last = final
end
print(("mirrors while looking down: %+.3f at the end, at most %.3f in one degree"):format(final, largest))
assert(largest < 0.35 * (mirrored - plain), "The image jumps while the camera turns")
print("PASS mirrors")
