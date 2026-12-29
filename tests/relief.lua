-- Joints and stones shift against each other close to the camera. Their tops stay on the surface, nothing swims, and
-- distant or smooth surfaces keep their picture.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Materials = require("games.linden.scenery.materials")
window.open(640, 480, "Relief test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)

-- A corner of two walls on level ground.
local function scene(material)
    local geometry = Geometry.new()
    geometry:box(0, -0.5, 0, 60, 1, 60, material)
    geometry:box(-2.5, 1.5, -4, 3, 3, 8, material)
    geometry:upload()
    return geometry
end

local function shot(geometry, relief, aside, back)
    renderer:film({relief = relief})
    renderer:atmosphere(0.4, 0.8, 0.4, 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginShadow(0, 0, 0.4, 0.8, 0.4, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    local x, z = aside or 0, 2.5 + (back or 0)
    renderer:begin(x, 1.7 + (back or 0), z, x - 0.35, 1.05, z - 3 - (back or 0), 60, 0x8898a8, 0x8898a8, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- The mean difference and the share of pixels that jump.
local function compare(a, b)
    local sum, jumps = 0, 0
    for i = 2, #a.pixels, 4 do
        local difference = math.abs(a.pixels:byte(i) - b.pixels:byte(i))
        sum, jumps = sum + difference, jumps + (difference > 40 and 1 or 0)
    end
    return sum / (#a.pixels / 4), jumps / (#a.pixels / 4)
end

local function save(picture, name)
    local folder = os.getenv("RPC_PICTURES")
    if not folder then return end
    local file = assert(io.open(("%s/%s.%dx%d.rgba"):format(folder, name, picture.width, picture.height), "wb"))
    file:write(picture.pixels)
    file:close()
end

for _, name in ipairs({"brick", "gravel", "rock", "pavers"}) do
    local geometry = scene(Materials[name] + (name == "brick" and 0xaa5e48 or 0x9a948a))
    local flat, deep = shot(geometry, false), shot(geometry, true)
    save(flat, name .. "-flat")
    save(deep, name .. "-deep")
    local depth = compare(flat, deep)
    -- Edges of stones move along with the camera. Only a surface that flickers jumps after a hundredth of a millimetre.
    local _, calm = compare(flat, shot(geometry, false, 0.00001))
    local _, moved = compare(deep, shot(geometry, true, 0.00001))
    local far = compare(shot(geometry, false, 0, 24), shot(geometry, true, 0, 24))
    print(("relief %-7s near %.2f, far %.2f, jumps %.5f -> %.5f"):format(name, depth, far, calm, moved))
    assert(depth > 0.8, "The stones stay flat")
    assert(far < depth / 6, "The depth does not fade out")
    assert(moved < calm + 0.0002, "The stones flicker")
end
for _, name in ipairs({"plaster", "planks", "concrete"}) do
    local geometry = scene(Materials[name] + 0x9a948a)
    assert(compare(shot(geometry, false), shot(geometry, true)) == 0, name .. " should stay flat")
end
print("PASS relief")
