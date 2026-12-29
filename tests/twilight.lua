-- The light of an evening fades without a jump, turns blue after sunset and leaves a moon that casts shadows.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Environment = require("games.linden.environment")
window.open(420, 320, "Twilight test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
if window.backend then renderer:film({hdr = true}) end
local yard = Geometry.new()
yard:box(0, -0.5, 0, 200, 1, 200, 0x9a9a9a)
yard:box(0, 2, 0, 3, 4, 3, 0x9a9a9a)
yard:upload()

local function light(tone) return 0.299 * tone[1] + 0.587 * tone[2] + 0.114 * tone[3] end

-- Look down on a tower. Return the open ground, its shadow and the ground on the other side.
local function evening(hour, weather)
    local climate = Environment.preview(hour, 0, weather or {0, 0, 0, 0})
    local sun, toward = climate.sun, climate.light
    local flat = math.sqrt(toward[1] ^ 2 + toward[3] ^ 2)
    renderer:atmosphere(sun[1], sun[2], sun[3], 0, unpack(climate.weather))
    window.begin()
    renderer:beginLayer(0, 0, 0, 0, toward[1], toward[2], toward[3], 60)
    renderer:draw(yard, 0, 0, 0, 0, 0, 0)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, 24, 0, 0, 0, -0.01, 60, 0x101828, 0x101828, 0, 7000)
    renderer:draw(yard, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    local picture = Picture.take()
    local metre = 0.5 / (24 * math.tan(math.rad(30)))
    local function ground(side)
        local x, z = side * 2.9 * toward[1] / flat, side * 2.9 * toward[3] / flat
        return Picture.tone(picture, 0.5 + x * metre * picture.height / picture.width, 0.5 + z * metre)
    end
    return Picture.tone(picture, 0.1, 0.5), ground(-1), ground(1)
end

local before, steepest = light(evening(17.5)), 0
for step = 1, 42 do
    local now = light(evening(17.5 + step / 12))
    steepest, before = math.max(steepest, math.abs(now - before)), now
end
local blue, night = evening(19), evening(24)
local cover = evening(24, {1, 0, 0.1, 0})
local open, shaded = select(3, evening(22)), select(2, evening(22))
print(("twilight step %.1f, blue hour %.0f %.0f %.0f, night %.0f, covered %.0f, moon %.0f in the shadow %.0f"):format(
    steepest, blue[1], blue[2], blue[3], light(night), light(cover), light(open), light(shaded)))
assert(steepest < 10, "The evening jumps")
assert(blue[3] > 1.25 * blue[1], "The blue hour is not blue")
assert(light(blue) > light(night), "Night is brighter than dusk")
assert(light(night) > 1.2 * light(cover), "Clouds do not cover the moon")
assert(light(open) > 1.3 * light(shaded), "The moon casts no shadow")
print("PASS twilight")
