-- Put a thin red facing over a green wall, in both draw orders and on both sides of the island.
local shader = require("engine.client.shader")
assert(os.ensureDirectory("build"))
window.open(320, 200, "Tiefenprobe", true)
window.limit(0)
assert(not window.visible())
local renderer = Renderer.new(256, shader)
renderer:atmosphere(0, 1, 0.7, 0, 0, 0, 0, 0)
renderer:sight(7000)
local path = "build/depth-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
local gap = window.backend and 0.001 or 0.1

-- Keep the physical distance fixed while the chart fills the same part of the screen.
local function panels(distance)
    local chart = Geometry.new()
    for _, side in ipairs({-1, 1}) do
        for _, layer in ipairs({side, -side}) do
            chart:box(side * 0.3 * distance, 0, layer > 0 and gap or 0, distance * 0.5, distance * 0.5, 0.02,
                      layer > 0 and 0xee281c or 0x17ed30)
        end
    end
    chart:upload()
    return chart
end

local function probe(chart, distance, sign)
    local x, z = sign * 1180.01032, sign * 3800.00543
    window.begin()
    renderer:begin(x, 1.6, z, x, 1.6, z - 1, 58, 0, 0, 0, 7000)
    renderer:draw(chart, x, 1.6, z - distance, 0, 0, 0)
    renderer:finish()
    assert(window.screenshot(path))
    window.finish()
    local file = assert(io.open(path, "rb"))
    local pixels = assert(file:read("*a"))
    file:close()
    assert(os.remove(path))
    local width, height = window.renderSize()
    local w, h = window.size()
    if window.backend then
        local u, v, depth = renderer:project(x, 1.6, z - 2.8)
        assert(math.abs(depth - 2.8) < 1e-6 and math.abs(u - w / 2) < 0.0001 and math.abs(v - h / 2) < 0.0001,
               "Camera and tracked point moved apart during projection")
    end
    for _, side in ipairs({-1, 1}) do
        for offset = -2, 2 do
            local dx = (side * 0.3 + offset * 0.08) * distance
            local u, v = renderer:project(x + dx, 1.6 + offset * distance * 0.06, z - distance)
            local at = 4 * (math.floor(v * height / h) * width + math.floor(u * width / w))
            local r, g = pixels:byte(at + 1, at + 2)
            assert(r - g > 40, ("Rear surface won at %.2f m (%d, %d)"):format(distance, r, g))
        end
    end
end
for _, d in ipairs({1, 13, 30, 50, 80, 100, 120, 160, 200}) do
    local chart = panels(d)
    probe(chart, d, -1)
    probe(chart, d, 1)
end
print(("PASS depth | %.1f mm spacing, both orders up to 200 m"):format(gap * 1000))
