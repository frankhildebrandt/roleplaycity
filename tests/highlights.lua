-- On a display that can do so a lamp shines beyond the white of menus. Menus stay at white, a wall in the
-- sun goes a little further, and ordinary displays keep their picture.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(560, 420, "Highlights test", true)
window.limit(0)
if not window.backend then
    print("SKIP highlights | the reference renderer has no film")
    return
end
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
local function box(x, size, color)
    local g = Geometry.new()
    g:box(x, 0, -6, size, 2, 0.2, color)
    g:upload()
    return g
end
local wall, lamp = box(-2, 2, 0xffffff), box(2, 2, 0xf0e0d0)
local width, height = window.renderSize()
local lampAt, wallAt = 0.75, 0.25

-- A white wall in the sun, a wall right behind a bright lamp and a white line of the menu across both.
local function draw(edges)
    renderer:antialias(edges)
    for i = 1, 12 do
        window.begin()
        renderer:atmosphere(0, 0.8, 0.5, 1, 0, 0, 0, 0)
        renderer:light(2, 0, -4.8, 2.5, 0xffd0a0, 6, true)
        renderer:illuminate(0, 0, 0)
        renderer:beginLayer(0, 0, 0, 0, 0.1, 0.6, 0.8, 40)
        renderer:endShadow()
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        renderer:begin(0, 0, 0, 0, 0, -10, 45, 0x101828, 0x101828, 0, 200)
        renderer:draw(wall, 0, 0, 0, 0, 0, 0)
        renderer:draw(lamp, 0, 0, 0, 0, 0, 0)
        renderer:halos()
        renderer:finish()
        renderer:endEffects()
        overlay.rect(0, 200, 560, 20, 0, 0xffffff)
        if i < 12 then window.finish() end
    end
end

-- The light that reaches the display, as the largest channel around a point.
local file = (arg[3] or "build") .. "/highlights-" .. tostring(clock.now()):gsub("%.", "") .. ".light"
local function light()
    assert(window.screenshot(file))
    local stream = assert(io.open(file, "rb"))
    local bytes = assert(stream:read("*a"))
    stream:close()
    assert(os.remove(file) and #bytes == width * height * 8)
    return function(u, v)
        local at, top = 8 * (math.floor(v * height) * width + math.floor(u * width)), 0
        for i = at + 1, at + 5, 2 do
            local low, high = bytes:byte(i, i + 1)
            local half = low + 256 * high
            top = math.max(top, math.ldexp(1 + half % 1024 / 1024, math.floor(half / 1024) - 15))
        end
        return top
    end
end

-- Return the largest difference and how many of a thousand colour values differ by more than rounding.
local function compare(a, b)
    local most, count = 0, 0
    for i = 1, #a.pixels do
        local gap = i % 4 == 0 and 0 or math.abs(a.pixels:byte(i) - b.pixels:byte(i))
        most, count = math.max(most, gap), count + (gap > 2 and 1 or 0)
    end
    return most, 1000 * count / #a.pixels
end

for edges, name in ipairs({"plain", "FXAA", "SMAA", "TAA"}) do
    window.pretendHeadroom(1)
    renderer:film({hdr = true, bloom = true, emission = true})
    draw(edges - 1)
    local usual = Picture.take()
    renderer:film({hdr = true, bloom = true, emission = true, highlights = true})
    draw(edges - 1)
    local most, share = compare(usual, Picture.take())
    -- TAA never repeats a picture exactly, even without any change.
    assert(name == "TAA" and share < 1 or most == 0, "An ordinary display must not change " .. name)
    window.pretendHeadroom(4)
    draw(edges - 1)
    local shown = light()
    local seen = {lamp = shown(lampAt, 0.42), wall = shown(wallAt, 0.42), menu = shown(lampAt, 0.5)}
    local marked = Picture.take()
    print(("highlights %-5s lamp %.2f wall %.2f menu %.2f, saved picture differs by %d of 255 in %.2f of 1000 values"):format(
        name, seen.lamp, seen.wall, seen.menu, compare(usual, marked)))
    assert(seen.lamp > 2 and seen.lamp <= 4.01, "The lamp does not shine beyond white")
    assert(seen.wall < 1.5, "A white wall in the sun goes a little beyond paper, but it is no lamp")
    assert(math.abs(seen.menu - 1) < 0.01, "The menu dazzles")
    assert(select(2, compare(usual, marked)) < 1, "A saved picture stays ordinary")
end
window.pretendHeadroom(2)
draw(1)
local half = light()(lampAt, 0.42)
window.finish()
print(("highlights lamp at half the headroom %.2f"):format(half))
assert(half > 1.4 and half <= 2.01)
print("PASS highlights")
