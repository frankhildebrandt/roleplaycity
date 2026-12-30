-- The phase of the moon follows from where sun and moon stand. Clouds and rain hide the night sky, stars keep their
-- light while the view turns, and a night without a moon is almost as bright on the ground as one with a full moon.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Environment = require("games.linden.environment")
window.open(400, 400, "Night test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
local film = window.backend ~= nil and renderer:effects(shader("post.fs"))
renderer:antialias(0)
renderer:film({hdr = film})
local sky = Geometry.new()
-- Four walls of sky that face inwards and meet above.
for quarter = 0, 3 do
    local c, s = math.cos(quarter * math.pi / 2), math.sin(quarter * math.pi / 2)
    local function corner(x, y, z) return x * c - z * s, y, x * s + z * c end
    local ax, ay, az = corner(-3000, -10, -3000)
    local bx, by, bz = corner(3000, -10, -3000)
    sky:triangle(ax, ay, az, bx, by, bz, 0, 3000, 0, 0x08ffffff)
    sky:triangle(bx, by, bz, ax, ay, az, 0, 3000, 0, 0x08ffffff)
end
sky:upload()
local yard = Geometry.new()
yard:box(0, -0.5, 0, 200, 1, 200, 0x9a9a9a)
yard:box(0, 2, 0, 3, 4, 3, 0x9a9a9a)
yard:upload()

local function light(tone) return 0.299 * tone[1] + 0.587 * tone[2] + 0.114 * tone[3] end

local function shot(geometry, now, eye, target, fov, milky, fronts)
    local toward = now.light
    renderer:atmosphere(now.sun[1], now.sun[2], now.sun[3], 0, unpack(now.weather))
    renderer:moon(now.moon[1], now.moon[2], now.moon[3], now.moonlight, milky or 0)
    if fronts then renderer:fronts({0, 0, 0, 0, 0}, fronts) end
    window.begin()
    if geometry == yard then
        renderer:beginLayer(0, 0, 0, 0, toward[1], toward[2], toward[3], 60)
        renderer:draw(yard, 0, 0, 0, 0, 0, 0)
        renderer:endShadow()
    end
    if film then renderer:beginEffects(0, 0, 2, 0, 1 / 60) end
    renderer:begin(eye[1], eye[2], eye[3], target[1], target[2], target[3], fov, 0x101828, 0x101828, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    if film then renderer:endEffects() end
    return Picture.take()
end

local function lookUp(now, ray, fov, milky, fronts)
    return shot(sky, now, {0, 2, 0}, {ray[1], 2 + ray[2], ray[3]}, fov, milky, fronts)
end

-- The mean light of the picture and its centre of brightness, from -1 to 1 along both sides.
local function balance(picture)
    local sum, right, up = 0, 0, 0
    for y = 0, picture.height - 1, 2 do
        for x = 0, picture.width - 1, 2 do
            local bright = math.max(0, picture.pixels:byte(4 * (y * picture.width + x) + 2) - 70)
            sum = sum + bright
            right = right + bright * (2 * x / picture.width - 1)
            up = up + bright * (1 - 2 * y / picture.height)
        end
    end
    return 4 * sum / (picture.width * picture.height), right / math.max(sum, 1), up / math.max(sum, 1)
end

local clear = {0, 0, 0, 0, 0}
local full = Environment.preview(24, 0, clear, 0.5)
local whole = balance(lookUp(full, full.moon, 4))
local waxing, waning = Environment.preview(19, 0, clear, 0.25), Environment.preview(5, 0, clear, 0.75)
local half, right = balance(lookUp(waxing, waxing.moon, 4))
local other, left = balance(lookUp(waning, waning.moon, 4))
print(("night moon full %.0f, waxing %.0f at %+.2f, waning %.0f at %+.2f"):format(whole, half, right, other, left))
assert(half > 0.3 * whole and half < 0.7 * whole and other > 0.3 * whole and other < 0.7 * whole, "No half moon")
assert(right > 0.1 and left < -0.1, "The wrong side of the moon is lit")
local thin = Environment.preview(24, 0, clear, 0.5)
thin.weather = {1, 0, 0, 0, 0}
assert(balance(lookUp(thin, thin.moon, 4)) < 0.05 * whole, "The moon shines through a closed cover")
local curtain = {900 * full.moon[1], 900 * full.moon[3], 1000, 500, 1, 0, 0, 1, 0, 1, 0, 0}
local veiled = balance(lookUp(full, full.moon, 4, 0, curtain))
assert(veiled < 0.5 * whole, ("The moon shines through a shower, %.0f"):format(veiled))

-- The light of all stars in view, and how much of it changes while the camera turns by a fraction of a pixel.
local dark = Environment.preview(24, 0, clear, 0)
local function starlight(turn, now, milky)
    local picture, sum = lookUp(now, {0.35 * math.cos(turn), 1, 0.35 * math.sin(turn)}, 40, milky), 0
    for i = 2, #picture.pixels, 4 do
        local value = picture.pixels:byte(i) / 255
        sum = sum + math.max(0, value * value - 0.02)
    end
    return sum
end
local least, most = math.huge, 0
for step = 0, 24 do
    local now = starlight(1 + step * 0.0006, dark)
    least, most = math.min(least, now), math.max(most, now)
end
print(("night stars %.1f to %.1f while the camera turns"):format(least, most))
assert(least > 5 and most < 1.06 * least, "The stars flicker")

local band = lookUp(dark, {0, 1, 0.01}, 60, 1)
local none = lookUp(dark, {0, 1, 0.01}, 60, 0)
local gain = light(Picture.tone(band, 0.5, 0.5)) - light(Picture.tone(none, 0.5, 0.5))
dark.weather = {1, 0, 0, 0, 0}
local covered = light(Picture.tone(lookUp(dark, {0, 1, 0.01}, 60, 1), 0.5, 0.5)) - light(Picture.tone(lookUp(dark, {0, 1, 0.01}, 60, 0), 0.5, 0.5))
print(("night Milky Way +%.0f, behind clouds %+.1f"):format(gain, covered))
assert(gain > 8 and math.abs(covered) < 1, "The Milky Way is missing or shines through clouds")

-- Look down on a tower. Return the open ground and the darkest ground around the tower with its direction.
local function ground(hour, phase)
    local now = Environment.preview(hour, 0, clear, phase)
    local picture, metre = shot(yard, now, {0, 24, 0}, {0, 0, -0.01}, 60), 0.5 / (24 * math.tan(math.rad(30)))
    local open, darkest, way = light(Picture.tone(picture, 0.06, 0.06)), 255, 0
    for i = 0, 35 do
        local angle = i * math.pi / 18
        local tone = light(Picture.tone(picture, 0.5 + 2.9 * metre * math.cos(angle), 0.5 + 2.9 * metre * math.sin(angle)))
        if tone < darkest then darkest, way = tone, angle end
    end
    return open, darkest, way, now
end

local bright, shade, way, now = ground(21, 0.4)
local aside = math.cos(way - math.atan2(-now.moon[3], -now.moon[1]))
print(("night ground %.0f, shadow %.0f, %.2f away from the moon"):format(bright, shade, aside))
assert(bright > 1.25 * shade and aside > 0.8, "The shadow does not point away from the moon")
local moonlit, moonless = ground(24, 0.5), ground(24, 0)
print(("night ground at full moon %.0f, at new moon %.0f of 255"):format(moonlit, moonless))
assert(moonless > 0.75 * moonlit and moonless < 1.05 * moonlit, "Nights without a moon are too dark or too bright")

-- Dusk passes without a jump, whatever the moon does.
for _, phase in ipairs({0, 0.15, 0.3, 0.6}) do
    local before, steepest = ground(17.5, phase), 0
    for step = 1, 28 do
        local after = ground(17.5 + step / 8, phase)
        steepest, before = math.max(steepest, math.abs(after - before)), after
    end
    print(("night dusk at phase %.2f, largest step %.1f"):format(phase, steepest))
    assert(steepest < 15, "The dusk jumps")
end
print("PASS night")
