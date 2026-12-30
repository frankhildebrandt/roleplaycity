-- The light of an hour colours the sky: a warm band towards the sun, another colour above it, a belt opposite, and high
-- clouds that still shine after sunset. Hazy air makes a pale noon. Without a mood nothing of it is left behind.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Environment = require("games.linden.environment")
local Mood = require("games.linden.environment.mood")
window.open(480, 320, "Mood test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
local film = window.backend ~= nil and renderer:effects(shader("post.fs"))
renderer:antialias(0)
renderer:film({hdr = film})
-- Four walls of sky that face inwards.
local sky = Geometry.new()
for quarter = 0, 3 do
    local c, s = math.cos(quarter * math.pi / 2), math.sin(quarter * math.pi / 2)
    local function corner(x, y) return x * c + 900 * s, y, x * s - 900 * c end
    local ax, ay, az = corner(-4000, -10)
    local bx, by, bz = corner(4000, -10)
    local tx, ty, tz = corner(0, 5000)
    sky:triangle(ax, ay, az, bx, by, bz, tx, ty, tz, 0x08ffffff)
    sky:triangle(bx, by, bz, ax, ay, az, tx, ty, tz, 0x08ffffff)
end
sky:upload()

local function moody(values)
    local mood = {glow = {0.72, 0.22, 0.07}, haze = 0, after = {0.34, 0.11, 0.26}, veil = 0, ripples = 0}
    for key, value in pairs(values) do mood[key] = value end
    return Mood.numbers({mood = mood})
end

-- Look towards the sun, or away from it with a negative side. Return the sky at this height above the horizon.
local function seen(hour, mood, side, height)
    local climate = Environment.preview(hour, 0, {0, 0, 0, 0})
    local sun = climate.sun
    local flat = side / math.sqrt(sun[1]^2 + sun[3]^2)
    renderer:atmosphere(sun[1], sun[2], sun[3], 0, 0, 0, 0, 0)
    if mood then renderer:mood(mood) end
    window.begin()
    if film then renderer:beginEffects(0, 0, 2, 0, 1 / 60) end
    renderer:begin(0, 2, 0, sun[1] * flat, 2 + height, sun[3] * flat, 50, 0x101828, 0x101828, 40, 7000)
    renderer:draw(sky, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    if film then renderer:endEffects() end
    return Picture.take()
end

local function middle(picture) return Picture.tone(picture, 0.5, 0.5) end
local function light(tone) return 0.299 * tone[1] + 0.587 * tone[2] + 0.114 * tone[3] end
local function differing(a, b)
    local count = 0
    for i = 1, #a.pixels, 4 do
        if math.abs(a.pixels:byte(i) - b.pixels:byte(i)) > 6 then count = count + 1 end
    end
    return count / (a.width * a.height)
end

local violet = moody({})
local low, high = middle(seen(18.7, violet, 1, 0.04)), middle(seen(18.7, violet, 1, 0.5))
print(("moods at the sun %.0f %.0f %.0f, above it %.0f %.0f %.0f"):format(low[1], low[2], low[3], unpack(high)))
assert(low[1] > 1.3 * low[3] and high[3] > high[2] and light(low) > light(high), "The sunset has no colours of its own")

local plain, belt = middle(seen(18.7, nil, -1, 0.16)), middle(seen(18.7, violet, -1, 0.16))
print(("moods opposite: red %.0f, on a plain evening %.0f"):format(belt[1], plain[1]))
assert(belt[1] > plain[1] + 8, "No belt opposite the sun")

local bare, veiled = seen(18.7, violet, 1, 0.6), seen(18.7, moody({veil = 0.9}), 1, 0.6)
local flakes = seen(18.7, moody({veil = 0.9, ripples = 1}), 1, 0.6)
local covered, shapes = differing(bare, veiled), differing(veiled, flakes)
print(("moods high clouds %.2f of the view, flakes instead of streaks %.2f"):format(covered, shapes))
assert(covered > 0.25 and shapes > 0.25, "High clouds are missing")

local clear, hazy = middle(seen(12.5, moody({haze = -0.4}), -1, 0.7)), middle(seen(12.5, moody({haze = 0.8}), -1, 0.7))
print(("moods red at noon %.0f in clear air, %.0f in haze"):format(clear[1], hazy[1]))
assert(hazy[1] > clear[1] + 12, "Haze does not whiten the sky")
assert(differing(seen(18.7, nil, 1, 0.3), seen(18.7, nil, 1, 0.3)) == 0)
print("PASS moods")
