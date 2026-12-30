-- Rain drips from the edges of roofs, fewer drops follow after a shower, and a gutter carries the water away. Nothing
-- falls below a roof, from a garden wall, in dry weather or in frost.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(1200, 700, "Rain runs off", true)
window.limit(0)
if not window.backend then
    print("SKIP runoff | the reference renderer has no map of the roofs for its vertices")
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

local ground = mesh(function(g) g:box(0, -0.5, 0, 60, 1, 60, 0x504c48) end)
local roof = mesh(function(g) g:box(0, 2.9, 0, 6, 0.2, 4, 0x803028) end)
local wall = mesh(function(g) g:box(0, 1.5, 2, 6, 3, 0.3, 0x803028) end)
local gutter = mesh(function(g) g:stream(-4, 0.01, 3, 4, 0.01, 3, 0, 0.24, 9, 1, 0.8, 1) end)

local front = {eye = {0, 1.6, 9}, at = {0, 1.3, 0}}
local below = {eye = {0, 1.6, 1}, at = {0, 0, 0.2}}
local curb = {eye = {0, 1.5, 4.5}, at = {0, 0, 3}}

local function shot(options)
    local view = options.view or front
    renderer:film({hdr = true})
    renderer:atmosphere(0.3, 0.8, 0.2, 0, 1, options.rain or 0, 0, options.wet or options.rain or 0)
    renderer:snow(options.snow or 0)
    local picture
    for _ = 1, 2 do
        window.begin()
        renderer:beginCover(0, 1, 0)
        renderer:draw(ground, 0, 0, 0, 0, 0, 0)
        if options.over then renderer:draw(options.over, 0, 0, 0, 0, 0, 0) end
        renderer:endCover()
        renderer:bakeSky()
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        renderer:begin(view.eye[1], view.eye[2], view.eye[3], view.at[1], view.at[2], view.at[3], 45,
                       0x8090a0, 0x8090a0, options.time or 5, 7000)
        renderer:draw(ground, 0, 0, 0, 0, 0, 0)
        if options.over then renderer:draw(options.over, 0, 0, 0, 0, 0, 0) end
        if options.stream then renderer:particles(gutter) end
        if options.drops then renderer:runoff() end
        renderer:finish()
        renderer:endEffects()
        picture = Picture.take()
    end
    return picture
end

-- Per mille of the pixels that differ clearly.
local function change(a, b)
    local clear, count = 0, a.width * a.height
    for at = 2, 4 * count, 4 do
        if math.abs(a.pixels:byte(at) - b.pixels:byte(at)) > 6 then clear = clear + 1 end
    end
    return 1000 * clear / count
end

local function difference(options, what)
    options[what] = nil
    local without = shot(options)
    options[what] = true
    return change(without, shot(options))
end

-- What falls within two moments, without the damp ground.
local function falling(options)
    options.over, options.drops, options.time = roof, true, 5
    local first = shot(options)
    assert(change(first, shot(options)) == 0, "The same moment looks different")
    options.time = 5.3
    return change(first, shot(options))
end

local rain, after = falling({rain = 1}), falling({wet = 0.6})
local damp = difference({over = roof, wet = 0.2}, "drops")
print(("roof: %.2f per mille of the picture move in rain, %.2f after it, %.1f stay damp"):format(rain, after, damp))
assert(rain > 1 and after > 0.01 and after < 0.4 * rain and damp > 2)
assert(difference({over = roof}, "drops") == 0, "A dry roof drips")
assert(difference({over = roof, rain = 1, snow = 0.1}, "drops") == 0, "A frozen roof drips")
assert(difference({rain = 1}, "drops") == 0, "Drops without a roof")
assert(difference({over = wall, rain = 1}, "drops") == 0, "A garden wall drips")
assert(difference({over = roof, rain = 1, view = below}, "drops") == 0, "It drips below the roof")

local flow = difference({view = curb, rain = 1, stream = true}, "stream")
local thin = difference({view = curb, wet = 0.6, stream = true}, "stream")
print(("gutter: %.1f per mille in rain, %.1f after it"):format(flow, thin))
assert(flow > 4 and thin > 1 and thin < 0.8 * flow)
assert(difference({view = curb}, "stream") == 0 and difference({view = curb, rain = 1, snow = 0.1}, "stream") == 0)
local still, later = shot({view = curb, rain = 1, stream = true}), shot({view = curb, rain = 1, stream = true, time = 5.4})
assert(change(still, later) > 1, "The water stands still")
print("PASS runoff")
