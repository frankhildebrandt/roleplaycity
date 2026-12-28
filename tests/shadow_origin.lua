window.open(320, 200, "Schatten", true)
window.limit(0)
assert(not window.visible())
local renderer = Renderer.new(512, require("engine.client.shader"))
local x, z = 3126, -2094
local floor, blocker = Geometry.new(), Geometry.new()
floor:box(0, -0.1, 0, 20, 0.2, 20, 0xcacaca)
blocker:box(0, 2, 0, 2, 2, 2, 0x888888)
floor:upload()
blocker:upload()
renderer:atmosphere(0.75, 1, 0, 0, 0, 0, 0, 0)
local output = arg[3] or "build"
assert(os.ensureDirectory(output))
local path = output .. "/shadow-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"

-- Only the depth pass sees the box. Its centre casts a shadow 1.5 m to the west.
local function probe(name, layer, dx, mirror)
    local shadow = layer == 1 and 1.5 or -1.5
    window.begin()
    renderer:illuminate(x, 0, z)
    if layer then
        renderer:beginLayer(layer, x, 0, z - 11, 0.75, 1, 0, 40 * 2^layer)
        renderer:draw(blocker, x + shadow + 1.5, 0, z, 0, 0, 0)
        renderer:endShadow()
    end
    if mirror then
        assert(renderer:beginReflection(0))
        renderer:begin(x + dx, -10, z + 2, x, 0, z, 53, 0, 0, 0)
        renderer:endReflection()
    end
    renderer:begin(x + dx, 10, z + 2, x, 0, z, 53, 0, 0, 0)
    renderer:draw(floor, x, 0, z, 0, 0, 0)
    renderer:finish()
    assert(window.screenshot(path))
    window.finish()
    local file = assert(io.open(path, "rb"))
    local pixels = assert(file:read("*a"))
    file:close()
    assert(os.remove(path))
    local width, height = window.renderSize()
    assert(#pixels == 4 * width * height)
    local w, h = window.size()
    local function red(offset)
        local u, v = renderer:project(x + offset, 0, z)
        return pixels:byte(4 * (math.floor(v * height / h) * width + math.floor(u * width / w)) + 1)
    end
    local shade, sun = red(shadow), red(-shadow)
    assert(sun - shade > 40, ("%s shadow misplaced (shade %d, sun %d)"):format(name, shade, sun))
end

-- Alternate sides to detect fallback to the previous, coarser layer.
for layer = 2, 0, -1 do probe("cascade " .. layer, layer, 0) end
probe("cached", nil, 0)
probe("moved", nil, 5)
probe("reflected", nil, 5, true)
print("PASS shadow origin", window.backend and window.backend() or "gl")
