-- A shower opposite the low sun carries a bow at 42 degrees with red outside, and a fainter one in reverse if it rains
-- hard. High sun, clouds overhead or no rain leave nothing of it, and a wall in front hides it.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Cells = require("games.linden.environment.cells")
local View = require("games.linden.environment.view")
window.open(400, 400, "Rainbow test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
local film = window.backend ~= nil and renderer:effects(shader("post.fs"))
renderer:antialias(0)
renderer:film({hdr = film})
local sky = Geometry.new()
sky:triangle(900, -200, -9000, 900, -200, 9000, 900, 9000, 0, 0x08ffffff)
sky:triangle(900, -200, 9000, 900, -200, -9000, 900, 9000, 0, 0x08ffffff)
sky:upload()
local wall = Geometry.new()
wall:box(30, 0, 0, 1, 200, 200, 0x9a9a9a)
wall:upload()

-- The sun stands in the west at this height in degrees, the shower in the east.
local function climate(height, power, clouds)
    local base = {clouds or 0, 0, 0, 0, 0}
    local cell = {kind = 1, born = 0, stop = 900, x = 1100, z = 0, vx = 1, vz = 0, radius = 1000, power = power or 1}
    local now = {seconds = 400, base = base, cells = {cell}, sun = {-math.cos(math.rad(height)), math.sin(math.rad(height)), 0}}
    now.weather = Cells.at(now, 0, 0)
    return now
end

-- Look east, this many degrees above the horizon.
local function shot(now, up, strength, house)
    renderer:atmosphere(now.sun[1], now.sun[2], 0, 0, unpack(now.weather))
    renderer:fronts(now.base, View.fronts(now, 0, 0))
    renderer:rainbow(strength)
    window.begin()
    if film then renderer:beginEffects(0, 0, 2, 0, 1 / 60) end
    renderer:begin(0, 2, 0, math.cos(math.rad(up)), 2 + math.sin(math.rad(up)), 0, 60, 0x8898a8, 0x8898a8, 0, 7000)
    renderer:draw(house or sky, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    if film then renderer:endEffects() end
    return Picture.take()
end

-- What the bow adds to the middle column of the picture, by the angle from the point opposite the sun.
local function added(now, up, house)
    local plain, seen = shot(now, up, 0, house), shot(now, up, View.rainbow(now), house)
    local below, most, rows = math.deg(math.asin(now.sun[2])), 0, {}
    for y = 0, seen.height - 1 do
        local share = 1 - 2 * (y + 0.5) / seen.height
        local row, at = {angle = up + math.deg(math.atan(share * math.tan(math.rad(30)))) + below}, 4 * (y * seen.width + seen.width / 2)
        for i = 1, 3 do
            row[i] = seen.pixels:byte(at + i) - plain.pixels:byte(at + i)
            most = math.max(most, math.abs(row[i]))
        end
        rows[#rows + 1] = row
    end
    return rows, most
end

-- The angle at which a colour is strongest within a range, and how strong it is there.
local function peak(rows, colour, low, high)
    local best = {0, 0, 0, angle = 0}
    for _, row in ipairs(rows) do
        if row.angle > low and row.angle < high and row[colour] > best[colour] then best = row end
    end
    return best.angle, best[colour]
end

local rows, strong = added(climate(8), 36)
local red, green, blue = peak(rows, 1, 36, 47), peak(rows, 2, 36, 47), peak(rows, 3, 36, 47)
local red2, faint = peak(rows, 1, 47, 57)
local blue2 = peak(rows, 3, 47, 57)
print(("rainbow blue %.1f, green %.1f, red %.1f, then red %.1f, blue %.1f degrees, +%d and +%d of 255"):format(
    blue, green, red, red2, blue2, strong, faint))
assert(math.abs(red - 42.3) < 0.4 and math.abs(blue - 40.8) < 0.4 and green > blue and green < red, "The first bow is wrong")
assert(math.abs(red2 - 50.6) < 0.6 and blue2 > red2 + 1.5, "The second bow is wrong")
assert(strong > 25 and faint > 5 and faint < 0.5 * strong, "The bows have the wrong strength")

local lightRows, light = added(climate(8, 0.35), 36)
local _, second = peak(lightRows, 1, 47, 57)
print(("rainbow in light rain +%d and +%d"):format(light, second))
assert(light > 6 and light < 0.8 * strong and second < 2, "Light rain makes the same bow")

for name, now in pairs({["high sun"] = climate(43), night = climate(-10), overcast = climate(8, 1, 0.76)}) do
    local _, most = added(now, 20)
    assert(View.rainbow(now) == 0 and most == 0, "A bow with " .. name)
end
local dry = climate(8, 0)
local _, without = added(dry, 36)
assert(View.rainbow(dry) == 1 and without == 0, "A bow without rain")
local _, hidden = added(climate(8), 36, wall)
assert(hidden <= 1, "The bow stands in front of a house")

-- The sun sinks from too high to below the horizon. The bow comes and goes little by little.
local last, step, best = 0, 0, 0
for height = 45, -2, -0.25 do
    local now = View.rainbow(climate(height))
    step, last, best = math.max(step, math.abs(now - last)), now, math.max(best, now)
end
assert(best == 1 and last == 0 and step < 0.12, "The bow appears at once")
print("PASS rainbow")
