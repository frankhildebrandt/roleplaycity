-- Wall bases and steel take spray in the open. Cover, frost and missing wall coordinates keep them dry.
local shader = require("engine.client.shader")
local Materials = require("games.linden.scenery.materials")
local Picture = require("tests.picture")
window.open(840, 420, "Rain at the foot of a wall", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
renderer:film({})

-- The front at z = -0.45 puts the shelter probe at the centre of a sky voxel under a 1.6 m arcade.
local walls, roof = Geometry.new(), Geometry.new()
local clean = Materials.concrete + 0xb8b2a7
local aged = Materials.exterior(clean)
walls:box(0, 2.5, -0.55, 1, 3, 0.2, aged)
walls:box(1, 2.5, -0.55, 1, 3, 0.2, Materials.iron + 0x879597)
walls:wallUV(0, 1.5, 1, -0.55, 4, 0.2)
walls:box(2, 2.5, -0.55, 1, 3, 0.2, aged)
walls:box(3, 2.5, -0.55, 1, 3, 0.2, clean)
walls:upload()
roof:box(1.5, 4, 0.35, 10, 0.2, 1.6, 0x808080)
roof:upload()

-- Frame exactly four metres at two metres from the wall, even if the window was resized.
local width, height = window.renderSize()
local fov = math.deg(2 * math.atan(height / width))

-- Vary residual wetness after rain so daylight and haze stay identical in each pair.
-- Put either face at the same depth and light it from the side for the north/south comparison.
local function shot(covered, frost, wet, north)
    renderer:atmosphere(0.3, 0.8, 0, 0, 1, 0, 0, wet)
    renderer:snow(frost)
    window.begin()
    renderer:beginCover(0, 1, 0)
    if covered then renderer:draw(roof, 0, 0, 0, 0, 0, 0) end
    renderer:endCover()
    for _ = 1, 9 do renderer:bakeSky() end
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(1.5, 1.04, north and -2.45 or 1.55, 1.5, 1.04, -0.45, fov, 0x8090a0, 0x8090a0, 5, 7000)
    renderer:draw(walls, 0, 0, north and 0.2 or 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

local function darkening(covered, frost)
    local dry, wet = shot(covered, frost, 0), shot(covered, frost, 1)
    local function change(u)
        return Picture.tone(dry, u, 0.5)[2] - Picture.tone(wet, u, 0.5)[2]
    end
    local wall, steel = change(0.125), change(0.375)
    print(("cover %s, frost %.1f, darkening on concrete %.2f and steel %.2f"):format(tostring(covered), frost, wall, steel))
    assert(math.abs(change(0.625)) < 0.5 and math.abs(change(0.875)) < 0.5, "Spray reached an unmarked or clean wall")
    if covered or frost > 0 then
        assert(math.abs(wall) < 0.5 and math.abs(steel) < 0.5, "Fresh spray under cover or in frost")
    else
        assert(wall > 1 and steel > 1, "Exposed surfaces stayed dry")
    end
    return Picture.tone(dry, 0.125, 0.5)[2], wall
end

-- Measure each face against its own dry and soaked colours so old stains cannot pass the drying test.
local function concrete(north, wet)
    return Picture.tone(shot(false, 0, wet, north), north and 0.875 or 0.125, 0.5)[2]
end

local south, southChange = darkening(false, 0)
local north = concrete(true, 0)
local northChange = north - concrete(true, 1)
assert(northChange > 1, "The north wall stayed dry")
local southHalf = (south - concrete(false, 0.5)) / southChange
local northHalf = (north - concrete(true, 0.5)) / northChange
print(("Remaining darkening at half wetness: south %.3f, north %.3f"):format(southHalf, northHalf))
assert(northHalf > southHalf + 0.10, "The south wall should dry faster after rain")
local difference = south - north
print(("South minus north on dry concrete: %.2f"):format(difference))
darkening(false, 0.1)
darkening(true, 0)
darkening(true, 0.1)
assert(difference > 1, "The north wall should retain more moisture")
print("PASS facade wetness")
