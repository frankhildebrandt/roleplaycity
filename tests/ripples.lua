-- Rings open on the sea around their middle, carry foam and fade away. A storm swallows them, dry land shows none, and
-- nothing trails behind with temporal smoothing. Drops fly up once and fall back.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Terrain = require("games.linden.island.terrain")
local Sea = require("games.linden.scenery.sea")
local Splash = require("games.linden.scenery.wakes.splash")
if not window.backend then
    print("SKIP ripples | the OpenGL reference has no rings")
    return
end
window.open(480, 480, "Ripple test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:film({hdr = true})
renderer:sight(3140)
local X, Z, height, angle = 3352, -2200, 5, 60
local step, n, calm, storm = Terrain.step, 17, {0.17, 0, 0.035, 0, 0}, {1, 1, 0.3, 0, 1}

local function water()
    local left, back = math.floor(X / step) * step - 8 * step, math.floor(Z / step) * step - 8 * step
    local g, beds, shores = Geometry.new(), {}, {}
    for row = 0, n - 1 do
        for col = 0, n - 1 do
            local y, _, distance = Terrain.sample(left + col * step, back + row * step)
            beds[#beds + 1], shores[#shores + 1] = y, distance
        end
    end
    Sea.patch(g, {x = left, z = back, size = 16 * step, near = true}, step, n, beds, shores)
    g:upload()
    return g
end
local sea = water()
local sand = Geometry.new()
sand:box(0, -0.5, 0, 30, 1, 30, 0xc8b890)
sand:upload()

-- Look straight down on the place.
local function shot(time, view)
    view = view or {}
    renderer:atmosphere(0.3, 0.9, 0.2, 0, unpack(view.weather or calm))
    if view.ring then renderer:ripple(view.ring) end
    window.begin()
    renderer:beginShadow(X, Z, 0.3, 0.9, 0.2, 16)
    renderer:endShadow()
    renderer:beginEffects(X, Z, 2, 0, 1 / 60)
    renderer:begin(X, Terrain.sea + height, Z + 0.01, X, Terrain.sea, Z, angle, 0x8898a8, 0x8898a8, time, 7000)
    if view.dry then renderer:draw(sand, X, Terrain.sea, Z, 0, 0, 0) else renderer:draw(sea, 0, 0, 0, 0, 0, 0) end
    if view.splash then view.splash:draw(renderer, time) end
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- How much two pictures differ at each distance from the middle, in steps of twenty centimetres.
local function change(a, b)
    local sums, counts, brighter = {}, {}, 0
    local metres = 2 * height * math.tan(math.rad(angle / 2)) / a.height
    for y = 0, a.height - 1 do
        for x = 0, a.width - 1 do
            local at = 4 * (y * a.width + x)
            local away = math.sqrt((x - a.width / 2)^2 + (y - a.height / 2)^2) * metres
            local bin, d = math.floor(away / 0.2) + 1, b.pixels:byte(at + 2) - a.pixels:byte(at + 2)
            sums[bin], counts[bin] = (sums[bin] or 0) + math.abs(d), (counts[bin] or 0) + 1
            if away < 0.4 then brighter = brighter + d end
        end
    end
    local best, all = 1, 0
    for i = 1, #sums do
        all, sums[i] = all + sums[i], sums[i] / counts[i]
        if sums[i] > sums[best] then best = i end
    end
    return {all = all / (a.width * a.height), radius = (best - 0.5) * 0.2, brighter = brighter / (counts[1] + counts[2]), bins = sums}
end

local ring, foam = {X, Z, 0.2, 0.6, 0.6, 0, 4}, {X, Z, 0.3, 0, 0.6, 1, 4}
local time = 100
renderer:antialias(0)
for _ = 1, 3 do shot(time) end

-- The sea moves on, so every moment needs a picture of its own without a ring. All of them come first.
local plain = {}
for _, later in ipairs({0.6, 1.6, 4.5}) do plain[later] = shot(time + later) end
shot(time)
shot(time, {ring = ring})
local early, late = change(plain[0.6], shot(time + 0.6)), change(plain[1.6], shot(time + 1.6))
print(("ripples %.2f m after 0.6 s, %.2f m after 1.6 s, change %.2f"):format(early.radius, late.radius, early.all))
assert(early.all > 0.2, "The ring does not show")
assert(math.abs(early.radius - 0.62) < 0.3 and math.abs(late.radius - 1.32) < 0.35, "The ring has another size")

-- The light needs some frames after a change of the weather.
local function stormy(seconds, ring)
    local picture
    shot(150, {weather = storm})
    shot(150, {weather = storm, ring = ring})
    for _ = 1, 4 do picture = shot(150 + seconds, {weather = storm}) end
    return picture
end
local drowned = change(stormy(1.6), stormy(1.6, ring))
for _ = 1, 4 do shot(time) end
print(("ripples in a storm %.2f, in calm water %.2f"):format(drowned.all, late.all))
assert(drowned.all < 0.45 * late.all, "The storm does not swallow the ring")
assert(change(shot(time + 1.6, {dry = true}), shot(time + 1.6, {dry = true})).all == 0)
assert(change(plain[4.5], shot(time + 4.5)).all == 0, "The ring stays")

time = 200
local before, sandy = shot(time + 0.8), shot(time + 0.8, {dry = true})
shot(time)
shot(time, {ring = foam})
local white = change(before, shot(time + 0.8))
print(("ripples foam brightens the middle by %.1f"):format(white.brighter))
assert(white.brighter > 12, "No foam")
assert(change(sandy, shot(time + 0.8, {dry = true})).all == 0, "Foam lies on dry land")

-- A crown of drops rises around the middle and has gone when it has landed.
time = 300
local splash = Splash.new()
local empty = shot(time + 0.25)
splash:throw(X, Terrain.sea, Z, 0, 0, 0.8, time)
local flying = change(empty, shot(time + 0.25, {splash = splash}))
print(("ripples drops %.3f"):format(flying.all))
assert(flying.all > 0.002, "No drops")
empty = shot(time + 1)
assert(change(empty, shot(time + 1, {splash = splash})).all == 0 and #splash.drops == 0, "Drops hang in the air")

-- Temporal smoothing collects some frames. A ring that has gone must not stay in them.
renderer:antialias(3)
local function settle(from, view)
    local picture
    for i = 1, 24 do
        picture = shot(from + i / 60, view)
        view = nil
    end
    return picture
end
settle(400)
local clean = settle(400)
settle(400)
settle(400, {ring = {X, Z, 0.2, 0.6, 0.6, 1, 0.3}})
local ghost = change(clean, settle(400))
print(("ripples ghost %.3f"):format(ghost.all))
assert(ghost.all < 0.05, "The ring trails behind")
print("PASS ripples")
