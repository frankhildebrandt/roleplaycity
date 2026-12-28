-- Only render.sh installs this file as tests.graphics in a private resource tree.
local ids = require("tests.inselgut")
local shader = require("engine.client.shader")
local Placement = require("engine.world.objects")
local Objects = require("engine.client.objects")
local Bench = require("tests.bench_objects")

window.open(1200, 900, "Inselgut", true)
window.limit(0)
if window.renderSize() > 1500 then window.resize(600, 450) end
assert(not window.visible())
local renderer = Renderer.new(2048, shader)
renderer:atmosphere(-.54, 1, .52, 0, 0, 0, 0, 0)
renderer:sight(100)

local floor = Geometry.new()
floor:box(0, -.051, 0, 60, .1, 60, 0xb9b2a1)
floor:box(0, 3, -9, 60, 6, .3, 0x94afba)
floor:upload()

-- Two complete sets exercise the actual client batching, GLB loading and LOD selection.
local placements = Placement.new(48, function() return 0 end)
local scene = {objects = Objects.new(placements), renderer = renderer}
for i, id in ipairs(ids) do
    for copy = 0, 1 do
        placements:place("inselgut_" .. id, {
            x = ((i-1)%5 - 2)*2.8, z = (math.floor((i-1)/5) + 3*copy - 2.5)*2,
        })
    end
end

local function measure(lod, distance)
    local camera = {eye = {x = 0, y = 2, z = distance}, yaw = 0}
    scene.objects:update(camera.eye)
    local totals = Bench.measure(scene)
    renderer:beginShadow(0, 0, -.54, 1, .52, 11, .7, 14)
    scene.objects:draw(renderer, camera, 100)
    renderer:endShadow()
    window.begin()
    renderer:begin(0, 2, distance, 0, .7, 0, 52, 0x829cc6, 0xcacdd0, 1, 90)
    scene.objects:draw(renderer, camera)
    renderer:finish()
    window.finish()
    local stats = totals()
    local triangles = 0
    for _, item in ipairs(placements.all) do
        triangles = triangles + item.shape.levels[lod + 1].triangles
    end
    assert(stats.instances == #placements.all and stats.batches == #ids)
    assert(stats.lod[lod+1] == stats.instances and stats.triangles == triangles)
    print(("LOD%d at %d m, %d instances, %d batches, %d triangles"):format(
        lod, distance, stats.instances, stats.batches, stats.triangles))
end

for index, distance in ipairs({8, 28, 72}) do measure(index-1, distance) end

local function model(id)
    local shape = assert(placements.library["inselgut_" .. id], id)
    return assert(scene.objects.cache[shape].model), shape.bounds
end

local function shot(name, group, lod, eye, aim, fov)
    local batches = {}
    for _, item in ipairs(group) do
        local asset = model(item[1])
        local stream = batches[asset] or {}
        local index = #stream
        stream[index+1], stream[index+2], stream[index+3] = item[2] or 0, 0, item[3] or 0
        stream[index+4], stream[index+5] = math.rad(item[4] or 0), 1
        batches[asset] = stream
    end
    local function draw()
        for asset, stream in pairs(batches) do renderer:objects(asset, lod, stream) end
    end
    renderer:beginShadow(0, 0, -.54, 1, .52, 3, .7, 4)
    draw()
    renderer:endShadow()
    window.begin()
    renderer:begin(eye[1], eye[2], eye[3], aim[1], aim[2], aim[3], fov or 35, 0x829cc6, 0xcacdd0, 1, 90)
    renderer:draw(floor, 0, 0, 0, 0, 0, 0)
    draw()
    renderer:finish()
    assert(not window.visible())
    assert(window.screenshot("views/" .. name .. ".png"))
    window.finish()
end

local function study(id)
    local _, b = model(id)
    local d = math.max(b.w*.77, b.h, b.d)*1.84
    if id == "reusen" or id == "taukiste" then d = d*1.3 end
    local target = {0, b.h*.48, 0}
    for lod = 0, 2 do
        shot(id .. lod, {{id, 0, 0, -24}}, lod, {0, b.h*.53+.24*d, d}, target)
    end
    shot(id .. "-front", {{id}}, 0, {0, b.h*.49+.07*d, d*.93}, target)
    shot(id .. "-back", {{id, 0, 0, 142}}, 0, {0, b.h*.5+.27*d, d}, target)
    shot(id .. "-eye", {{id, 0, 0, 14}}, 0, {0, 1.64, d*.88}, target, 37)
end

local function groups()
    local harbour = {{"reusen", -.41, -.1, 16}, {"taukiste", .739, .236, -13}}
    shot("kai", harbour, 0, {.721, 1.58, 2.733}, {.06, .42, .04}, 36)

    local square = {{"ortsplan", -.33, -.08, 7}, {"wegweiser", 1.58, 0, -6}, {"briefkasten", -1.73, .4, 17}}
    shot("weg", square, 0, {.83, 1.64, 5.46}, {.217, 1.23, .1}, 39)
    shot("karte", {{"ortsplan"}}, 0, {.175, 1.607, 1.69}, {0, 1.447, .05}, 37)

    local stands = {{"blumenstand", -1.56, 0, 8}, {"marktstand", 1.56, 0, -8}}
    shot("markt", stands, 0, {1.71, 1.64, 6.53}, {0, 1.23, .1}, 42)
    for _, name in ipairs({"blumenstand", "marktstand"}) do
        shot(name .. "-waren", {{name}}, 0, {.49, 1.64, 2.77}, {0, 1.08, .46}, 43)
        shot(name .. "-dach", {{name}}, 0, {1.94, 3.54, 2.62}, {0, 2.21, .08}, 39)
    end

    local garden = {{"rosen_rosa", -1.2, -.44}, {"rosen_rot", 1.2, -.44},
                    {"zaun", -1.2, -.97}, {"zaun", 1.2, -.97}, {"bank", -.24, .58}, {"rad_mint", 1.57, .82, 35}}
    shot("garten", garden, 0, {3.9, 1.64, 5.75}, {.3, .53, .17}, 35)
    shot("rosen", {{"rosen_rot", -1.2}, {"rosen_rosa", 1.2}}, 0, {1.87, 1.64, 4.58}, {.21, .53, .10}, 43)
    shot("rosen-ende", {{"rosen_rosa"}}, 0, {2.71, 1.16, .89}, {.68, .47, 0}, 34)
    local benches = {{"zaun", -1.2, -.63}, {"zaun", 1.2, -.63}, {"bank_weiss", 1.14}, {"bank", -1.14}}
    shot("bankreihe", benches, 0, {-2.15, 1.64, 4.85}, {-.26, .49, -.05}, 42)

    local bikes = {{"radstaender"}, {"rad_rot", -.78, .86, 90}, {"rad_mint", 0, .86, 90}, {"rad_rot", .78, .86, 90}}
    shot("raeder", bikes, 0, {2.7, 1.64, 3.8}, {0, .58, .7}, 31)
    shot("halter", bikes, 0, {1.8, .99, -.92}, {0, .28, .08}, 36)
end

groups()
if #arg == 1 then
    for _, id in ipairs(ids) do study(id) end
else
    for i = 2, #arg do study(arg[i]) end
end
print("Inselgut rendering passed")
