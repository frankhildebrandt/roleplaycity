-- Headlights light the road ahead up to a line, leave everything behind them dark and stop at people and walls.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(560, 420, "Spot test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
renderer:film({hdr = true})

local function mesh(build)
    local geometry = Geometry.new()
    build(geometry)
    geometry:upload()
    return geometry
end

local wall = mesh(function(g)
    g:box(0, -0.05, 0, 60, 0.1, 60, 0x909090)
    g:box(0, 3, -12, 30, 6, 0.3, 0x909090)
end)
local post = mesh(function(g) g:box(0, 0.8, 0, 0.5, 1.6, 0.3, 0x909090) end)

local function contents(away)
    renderer:draw(wall, 0, 0, 0, 0, 0, 0)
    if away then renderer:draw(post, 0, 0, -away, 0, 0, 0) end
    renderer:submit()
end

-- The camera stands above the lamp, which shines toward the wall twelve metres ahead.
local function shot(options)
    renderer:lampShadows(options.shadows or false)
    renderer:atmosphere(0, -0.4, 0.9, 1, 0, 0, 0, 0)
    window.begin()
    if not options.off then
        renderer:spotLight(0, 0.65, 0, 0, 0, -1, 40, 0.62, 0xffffff, 22,
                           {lift = -0.012, twin = 0.6, stop = options.stop or 40})
    end
    for i = 1, options.faint or 0 do
        renderer:spotLight(0, 1.6, 0.001 * i, 0, 0, 1, 0.4, 0.6, 0xff0000, 1, {faint = true})
    end
    renderer:illuminate(0, 1.6, 0)
    local place, drawn = 0, 0
    while true do
        local _, _, _, range = renderer:beginSpot(place)
        if range == 0 then break end
        contents(options.post)
        place, drawn = renderer:endSpot(), drawn + 1
    end
    renderer:beginLayer(0, 0, 1, 0, 0.2, 0.9, 0.2, 40)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    local eye = options.back and {0, 5, -1, 0, 0, 6} or {0, 5, 3, 0, 1.2, -12}
    renderer:begin(eye[1], eye[2], eye[3], eye[4], eye[5], eye[6], 50, 0x4888ba, 0xeecf8a, 0, 7000)
    contents(options.post)
    renderer:finish()
    renderer:endEffects()
    local point = function(x, y, z)
        local u, v = renderer:project(x, y, z)
        local w, h = window.size()
        return {u / w, v / h}
    end
    local places = {road = point(1.2, 0, -7), low = point(2.5, 0.35, -11.8), high = point(-3, 2.6, -11.8),
                    behind = point(0, 0.3, -11.8), rear = point(0, 0, 5)}
    local picture, result = Picture.take(), {drawn = drawn}
    for name, at in pairs(places) do
        if at[1] > 0.02 and at[1] < 0.98 and at[2] > 0.02 and at[2] < 0.98 then
            local tone = Picture.tone(picture, at[1], at[2])
            result[name] = (tone[1] + tone[2] + tone[3]) / 3
        end
    end
    return result
end

local dark, lit = shot({off = true}), shot({})
print(("the road goes from %.0f to %.0f, the wall below the line from %.0f to %.0f, above it from %.0f to %.0f"):format(
    dark.road, lit.road, dark.low, lit.low, dark.high, lit.high))
assert(lit.road > dark.road + 25 and lit.low > dark.low + 25, "The headlights are too weak")
assert(math.abs(lit.high - dark.high) <= 1.5, "The light climbs above its line")
local before, after = shot({off = true, back = true}), shot({back = true})
assert(math.abs(before.rear - after.rear) <= 1.5, "The light reaches behind the lamp")
local stopped = shot({stop = 9})
assert(math.abs(stopped.low - dark.low) <= 1.5 and stopped.road > dark.road + 25, "The light passes its end")

local crowded = shot({faint = 40})
assert(math.abs(crowded.road - lit.road) <= 1.5, "Tail lamps take the place of a headlight")

if window.backend then
    local free, near, far = shot({shadows = true}), shot({shadows = true, post = 4}), shot({shadows = true, post = 9})
    print(("behind a person the wall drops from %.0f to %.0f"):format(free.behind, near.behind))
    assert(free.drawn == 1 and math.abs(free.low - lit.low) <= 2, "An empty road casts a shadow")
    assert(near.behind < dark.behind + 0.25 * (free.behind - dark.behind), "A person casts no shadow")
    assert(far.behind < dark.behind + 0.25 * (free.behind - dark.behind), "A person near the wall casts no shadow")
    local crowd = shot({shadows = true, post = 4, faint = 40})
    assert(crowd.drawn == 1 and math.abs(crowd.behind - near.behind) <= 1.5, "Tail lamps take the picture of a headlight")
end

-- Only the nearest lamps get a picture of their own.
renderer:lampShadows(true)
window.begin()
for i = 1, 40 do renderer:spotLight(3 * i, 0.65, 0, 0, 0, -1, 30, 0.6, 0xffffff, 10) end
renderer:illuminate(0, 1.6, 0)
local place, count = 0, 0
while true do
    local x, _, _, range = renderer:beginSpot(place)
    if range == 0 then break end
    assert(x < 14, "A distant lamp takes the place of a near one")
    place, count = renderer:endSpot(), count + 1
end
assert(count <= 4)
window.finish()
print("PASS spots")
