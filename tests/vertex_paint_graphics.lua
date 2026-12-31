local Picture = require("tests.picture")
assert(os.ensureDirectory("build"))
window.open(400, 320, "Vertex colours", true)
assert(not window.visible())
local renderer = Renderer.new(256, require("engine.client.shader"))
renderer:atmosphere(0, 1, 0.7, 0, 0, 0, 0, 0)
local mesh = Geometry.new()
mesh:triangle(-1,-0.5,0, 1,-0.5,0, 0,1,0, mesh:vertexColors(0xff0000, 0x00ff00, 0x0000ff))
mesh:upload()

window.begin()
renderer:begin(0, 0, 2.2, 0, 0, 0, 55, 0, 0, 0, 7000)
renderer:draw(mesh, 0, 0, 0, 0, 0, 0)
renderer:finish()
local picture = Picture.take()
local width, height = window.size()

-- Sample inside each corner to avoid edge pixels. Only its own channel should rise from the centroid.
local function tone(x, y)
    local u, v = renderer:project(x, y, 0)
    local rgb = Picture.tone(picture, u / width, v / height)
    print(("Vertex paint at %.1f, %.1f: %.1f %.1f %.1f"):format(x, y, unpack(rgb)))
    return rgb
end

local centre = tone(0, 0)
for corner, rgb in ipairs({tone(-0.8, -0.4), tone(0.8, -0.4), tone(0, 0.8)}) do
    for channel, value in ipairs(rgb) do
        local delta = value - centre[channel]
        assert(channel == corner and delta > 40 or channel ~= corner and delta < -10,
               ("Unexpected channel %d at corner %d"):format(channel, corner))
    end
end
print("PASS vertex_paint")
