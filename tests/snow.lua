-- Snow lies on open level ground and on what stands there, not on walls, under a roof or on a vehicle that has just been
-- driven. A thin cover has gaps, flakes fall slower than rain, and without winter nothing changes.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(560, 420, "Snow test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
local grey = 0x6a6a6a

local function solid(...)
    local geometry = Geometry.new()
    for _, box in ipairs({...}) do geometry:box(unpack(box)) end
    geometry:upload()
    return geometry
end
-- The roof stands on the left, a tall block in the middle and a crate on the right.
local yard = solid({0, -0.5, 0, 200, 1, 200, grey}, {-6, 3, 0, 6, 0.2, 6, grey}, {0, 1.5, -3, 3, 3, 1, grey})
local crate = solid({0, 0.5, 0, 2, 1, 2, grey})
local flakes = Geometry.new()
for i = 0, 1199 do flakes:particle(i % 30 / 5 - 3, 0, math.floor(i / 30) / 8 - 2, (i * 0.618) % 1, (i * 0.377) % 1) end
flakes:upload()

-- Look at the yard from the south, or straight down with "above".
local function shot(snow, options)
    options = options or {}
    renderer:film({hdr = window.backend and true or false})
    renderer:atmosphere(0.4, 0.8, 0.3, 0, options.rain or 0, options.rain or 0, 0, 0)
    if snow then renderer:snow(snow) end
    window.begin()
    renderer:beginCover(0, 0, 0)
    renderer:draw(yard, 0, 0, 0, 0, 0, 0)
    renderer:endCover()
    for _ = 1, 9 do renderer:bakeSky() end
    renderer:beginShadow(0, 0, 0.4, 0.8, 0.3, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    if options.front then renderer:begin(0, 1.5, 6, 0, 1.5, 0, 50, 0x8898a8, 0x8898a8, options.time or 0, 7000)
    else renderer:begin(0, 16, 0, 0, 0, -0.01, 60, 0x8898a8, 0x8898a8, 0, 7000) end
    renderer:draw(yard, 0, 0, 0, 0, 0, 0)
    renderer:weathered(options.bare and -options.bare or 0, 0, 0)
    renderer:draw(crate, 5, 0, 0, 0, 0, 0)
    renderer:weathered(0, 0, 0)
    if options.rain then renderer:particles(flakes) end
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

local metre = 0.5 / (16 * math.tan(math.rad(30)))
-- Brightness of the ground or of a top at this height.
local function light(picture, x, z, height)
    local metre = metre * 16 / (16 - (height or 0))
    return Picture.tone(picture, 0.5 + x * metre * picture.height / picture.width, 0.5 + z * metre)[2]
end

local function ground()
    local bare, white, plain = shot(0), shot(1), shot()
    assert(bare.pixels == plain.pixels, "Without winter the picture changes")
    local open, block = light(white, 0, 4) - light(bare, 0, 4), light(white, 0, -3, 3) - light(bare, 0, -3, 3)
    assert(open > 40 and block > 40, ("The snow gains %.0f and %.0f"):format(open, block))
    local wall = Picture.tone(shot(1, {front = true}), 0.5, 0.45)[2] - Picture.tone(shot(0, {front = true}), 0.5, 0.45)[2]
    assert(wall < 0.35 * open, ("Snow sticks to a wall: %.0f"):format(wall))
    print(("snow: open ground +%.0f, block +%.0f, wall +%.0f"):format(open, block, wall))
    return bare, white
end

-- A cover grows without a step from nothing, and leaves gaps before it closes.
local function growing(bare)
    local last, patchy = light(bare, 0, 4), 0
    for depth = 0.05, 1, 0.05 do
        local seen = shot(depth)
        local low, high = 255, 0
        for x = -3, 3, 0.5 do
            local value = light(seen, x, 5)
            low, high = math.min(low, value), math.max(high, value)
        end
        patchy = math.max(patchy, high - low)
        local now = light(seen, 0, 4)
        assert(now > last - 6, "The snow melts while it falls")
        last = now
    end
    assert(patchy > 25, "A thin cover has no gaps")
end

local function vehicle(bare, white)
    local parked = light(white, 5, 0, 1) - light(bare, 5, 0, 1)
    local driven = light(shot(1, {bare = 1}), 5, 0, 1) - light(bare, 5, 0, 1)
    assert(parked > 40 and driven < 0.3 * parked, ("A crate gains %.0f parked and %.0f driven"):format(parked, driven))
end

-- The share of pixels that a falling cover touches, and how many of them it leaves within a short time.
local function falling(snow)
    local function difference(a, b)
        local count = 0
        for i = 2, #a.pixels, 4 do if math.abs(a.pixels:byte(i) - b.pixels:byte(i)) > 6 then count = count + 1 end end
        return count
    end
    local pictures = {}
    for i, time in ipairs({10, 10.004, 12}) do pictures[i] = shot(snow, {front = true, rain = 1, time = time}) end
    return difference(pictures[1], pictures[2]), difference(pictures[1], pictures[3])
end

-- It stays dry under the roof, seen from the front.
local function covered()
    local function floor(snow, x) return Picture.tone(shot(snow, {front = true}), x, 0.72)[2] end
    local below, open = floor(1, 0.13) - floor(0, 0.13), floor(1, 0.60) - floor(0, 0.60)
    print(("snow: +%.0f under the roof, +%.0f beside it"):format(below, open))
    assert(below < 0.4 * open, "Snow falls through the roof")
end

local bare, white = ground()
growing(bare)
vehicle(bare, white)
local soon, late = falling(1)
local drops = falling(0)
print(("snow: flakes move %d pixels in 4 ms and %d in two seconds, drops %d in 4 ms"):format(soon, late, drops))
assert(late > 200 and soon < 0.6 * late, "Flakes do not float down")
if window.backend then covered() end
print("PASS snow")
