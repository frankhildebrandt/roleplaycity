-- Finishes of imported objects: slopes, gloss, metal and occlusion on a panel lit by one sun.
-- The panels come from tests/polish_models.py.
window.open(320, 240, "Polish test", true)
window.limit(0)
local renderer = Renderer.new(256, require("engine.client.shader"))
local file = (arg[3] or "build") .. "/polish.raw"
local models = {}
for _, name in ipairs({"matte", "right", "up", "gloss", "packed", "metal", "hollow"}) do
    models[name] = StaticModel.new("tests/polish/" .. name .. ".glb")
end

window.begin()
renderer:atmosphere(0, 1, 1, 0, 0, 0, 0, 0)
renderer:beginShadow(0, -9, 0, 1, 1, 16)
renderer:endShadow()
window.finish()

-- Brightness of the middle of the panel, seen from the side of the given sun.
local function shade(name, polish, sunX, sunY, yaw)
    window.begin()
    renderer:film({polish = polish})
    renderer:atmosphere(sunX, sunY, 1, 0, 0, 0, 0, 0)
    renderer:beginShadow(0, -9, sunX, sunY, 1, 16)
    renderer:endShadow()
    renderer:begin(0, 0, 2, 0, 0, 0, 40, 0x4888ba, 0xeecf8a, 0, 7000)
    renderer:objects(models[name], 0, {0, 0, 0, yaw or 0, 1})
    renderer:finish()
    local width, height = window.renderSize()
    assert(window.screenshot(file))
    window.finish()
    local stream = assert(io.open(file, "rb"))
    local pixels = stream:read("*a")
    stream:close()
    assert(os.remove(file))
    local at = 4 * (math.floor(height / 2) * width + math.floor(width / 2))
    local r, g, b = pixels:byte(at + 1, at + 3)
    return r + g + b, r - b
end

local function brighter(a, b, what)
    assert(a > b + 6, ("%s: %d is not brighter than %d"):format(what, a, b))
end

-- Without the effect every map and factor is ignored.
local plain = shade("matte", false, 1, 0.4)
for name in pairs(models) do
    assert(shade(name, false, 1, 0.4) == plain, name .. " changed the efficient picture")
end
assert(shade("matte", true, 1, 0.4) == plain, "A matte panel must stay as it was")

-- Red leans to the right of the image and green to its top, also after turning the panel.
brighter(shade("right", true, 1, 0.1), shade("matte", true, 1, 0.1), "Slope towards the sun")
brighter(shade("matte", true, -1, 0.1), shade("right", true, -1, 0.1), "Slope away from the sun")
brighter(shade("up", true, 0, 1), shade("matte", true, 0, 1), "Slope up")
brighter(shade("right", true, 1, 0.1, 0.4), shade("right", true, -1, 0.1, 0.4), "Turned slope")

-- The sun behind the viewer mirrors in a smooth panel. The packed map multiplies the factors.
brighter(shade("gloss", true, 0, 0.05), shade("matte", true, 0, 0.05), "Highlight")
assert(shade("packed", true, 0, 0.05) == shade("gloss", true, 0, 0.05), "Packed roughness and metal")
brighter(shade("matte", true, 1, 0.4), shade("hollow", true, 1, 0.4), "Occlusion")
local _, gilded = shade("metal", true, 0, 0.05)
local _, white = shade("gloss", true, 0, 0.05)
brighter(gilded, white, "Metal tints its highlight")
print("PASS polish")
