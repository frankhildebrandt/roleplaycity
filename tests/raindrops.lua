-- Rain leaves drops on clear panes. The wipers clear the view of a driver, a roof keeps panes dry, and nothing flickers
-- on distant ones.
local shader = require("engine.client.shader")
local Materials = require("games.linden.scenery.materials")
local Wipers = require("games.linden.vehicles.wipers")
local Picture = require("tests.picture")
window.open(1200, 700, "Drops on panes", true)
window.limit(0)
if not window.backend then
    print("SKIP raindrops | the reference renderer leaves panes out")
    return
end
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)

local function mesh(build)
    local geometry = Geometry.new()
    build(geometry)
    geometry:upload()
    return geometry
end

-- A windscreen of 1.6 by 0.8 metres that only faces away from the driver, before a wall with stripes.
local spacing, reach = 0.64, 0.64
local windscreen = mesh(function(g)
    local glass = Materials.pane + 0xf2f6f4
    g:triangle(0.8,0.6,0, -0.8,0.6,0, -0.8,1.4,0, glass)
    g:triangle(0.8,0.6,0, -0.8,1.4,0, 0.8,1.4,0, glass)
    g:windscreen(-0.59, 0.6, 0, 0, spacing, reach)
end)
local shopfront = mesh(function(g) g:box(0, 1, 0, 1.6, 0.8, 0.012, Materials.pane + 0xf2f6f4) end)
local wall = mesh(function(g)
    for i = -6, 6 do g:box(i, 1, -7, 0.5, 8, 0.1, i % 2 == 0 and 0xd8d2c0 or 0x7a3028) end
end)
local roof = mesh(function(g) g:box(0, 2.4, 0, 12, 0.2, 12, 0x808080) end)
local wiped, unwiped = Wipers.period + 1.2, Wipers.longest

-- Drops show the picture of the last frame, so draw two of them.
local function shot(pane, options)
    renderer:film({hdr = not options.plain, polish = true, mirrors = not options.plain, raindrops = not options.off})
    renderer:atmosphere(0.8, 0.1, 0.2, 0, 1, options.rain or 0, 0, options.rain or 0)
    local picture
    for _ = 1, 2 do
        window.begin()
        if options.covered ~= nil then
            renderer:beginCover(0, 1, 0)
            if options.covered then renderer:draw(roof, 0, 0, 0, 0, 0, 0) end
            renderer:endCover()
            for _ = 1, 12 do renderer:bakeSky() end
        end
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        renderer:begin(0, 1, options.z or 1, 0, 1, 0, 45, 0x8090a0, 0x8090a0, options.time or 0, 7000)
        renderer:draw(wall, 0, 0, 0, 0, 0, 0)
        if options.wet then
            renderer:weathered(options.wet, -1, Wipers.packed(options.clock or unwiped, 0) + (options.speed or 0))
        end
        renderer:draw(pane, 0, 0, 0, 0, 0, 0)
        renderer:weathered(0, 0, 0)
        renderer:finish()
        renderer:endEffects()
        picture = Picture.take()
    end
    return picture
end

-- The share of pixels that differ clearly, inside a part of the picture.
local function change(a, b, left, right, top, bottom)
    local clear, count = 0, 0
    for y = math.floor((top or 0) * a.height), math.floor((bottom or 1) * a.height) - 1 do
        for x = math.floor((left or 0) * a.width), math.floor((right or 1) * a.width) - 1 do
            local at = 4 * (y * a.width + x) + 2
            if math.abs(a.pixels:byte(at) - b.pixels:byte(at)) > 6 then clear = clear + 1 end
            count = count + 1
        end
    end
    return 100 * clear / count
end

-- The view of the driver through the middle of the field that both blades clear.
local function view(a, b) return change(a, b, 0.32, 0.50, 0.42, 0.62) end

for _, plain in ipairs({false, true}) do
    local dry = shot(windscreen, {wet = 1, rain = 1, off = true, plain = plain})
    local wet = shot(windscreen, {wet = 1, rain = 1, plain = plain})
    local clear = shot(windscreen, {wet = 1, rain = 1, clock = wiped, plain = plain})
    print(("%s: drops cover %.1f %% of the view, %.1f %% right behind a blade"):format(
        plain and "display values" or "HDR", view(dry, wet), view(dry, clear)))
    assert(view(dry, wet) > 8 and view(dry, clear) < 0.4 * view(dry, wet))
    assert(change(dry, shot(windscreen, {wet = 0, rain = 1, plain = plain})) == 0, "A dry car has drops")
end

local still, later = shot(windscreen, {wet = 1, rain = 1}), shot(windscreen, {wet = 1, rain = 1, time = 0.3})
local parked = change(still, later)
local driving = change(shot(windscreen, {wet = 1, rain = 1, speed = 0.99}),
                       shot(windscreen, {wet = 1, rain = 1, speed = 0.99, time = 0.3}))
local after = change(shot(windscreen, {wet = 0.5}), shot(windscreen, {wet = 0.5, time = 0.3}))
print(("within 0.3 s %.2f %% move on a parked car, %.2f %% on a moving one, %.2f %% after the rain"):format(
    parked, driving, after))
assert(parked > 0.05 and driving > 0.05 and after == 0)

-- A shop window gets wet from outside and shows its drops on both sides, but only where rain falls.
local function shop(options)
    options.off = true
    local dry = shot(shopfront, options)
    options.off = false
    return change(dry, shot(shopfront, options), 0.2, 0.8, 0.3, 0.7)
end
local front, back = shop({rain = 1}), shop({rain = 1, z = -1})
local free, below = shop({rain = 1, covered = false}), shop({rain = 1, covered = true})
print(("shop window: %.1f and %.1f %% from both sides, %.1f %% in the open, %.1f %% below a roof"):format(
    front, back, free, below))
assert(front > 4 and back > 4 and free > 4 and below == 0 and shop({rain = 0}) == 0)
assert(shop({rain = 1, z = 15}) == 0, "Drops on a distant pane")
print("PASS raindrops")
