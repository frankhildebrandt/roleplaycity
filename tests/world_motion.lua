local Game = require("games.linden")
local World = require("engine.world")
local Objects = require("engine.client.objects")
local Trees = require("games.linden.scenery.nature.trees")
local world = World.new(Game.layout)
Game.prepare(world)
local physics = world.dynamic
local view = Objects.new(world.objects)

window.open(720, 480, "Wind und Requisiten", true)
window.limit(0)
local renderer = Renderer.new(256, require("engine.client.shader"))
local output = (arg[3] or "build") .. "/motion-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
local function frame(t, p, paint)
    window.begin()
    renderer:atmosphere(.75, 1, .2, 0, 1, 1, 0, 0)
    renderer:illuminate(p.x, p.y, p.z)
    renderer:beginShadow(p.x, p.z, .75, 1, .2, 24, p.y)
    renderer:endShadow()
    renderer:begin(p.x, p.y, p.z + p.distance, p.x, p.y, p.z, 42,
                   0x22334b, 0x8eabbc, t, 7000)
    paint()
    renderer:finish()
    assert(window.screenshot(output))
    window.finish()
    local file = assert(io.open(output, "rb"))
    local pixels = file:read("*a")
    file:close()
    assert(os.remove(output))
    return pixels
end

local function changed(first, second)
    assert(#first == #second and #first > 0)
    local n = 0
    for i = 1, #first, 4 do
        if math.abs(first:byte(i+1) - second:byte(i+1)) > 12 then n = n+1 end
    end
    return n
end

-- A static control rules out camera, weather and exposure changes between samples.
local point = {x=0, y=4, z=0, distance=13}
local function growth(planted)
    local g = Geometry.new()
    if planted then
        Trees.broadleaf(g, 0, 0, 0, {variant=0, h=8, yaw=.7}, 0)
    else
        g:box(0, 4, 0, 2, 8, 2, 0x448833)
    end
    g:upload()
    local function draw() renderer:draw(g, 0, 0, 0, 0, 0, 0) end
    local a, b = frame(.52, point, draw), frame(3.35, point, draw)
    assert(frame(.52, point, draw) == a, "Wind is not deterministic")
    g:release()
    return changed(a, b)
end
local fixed, canopy = growth(false), growth(true)
print("Wind: changed pixels", fixed, canopy)
assert(fixed == 0 and canopy > 100)

-- The original footprint must disappear in the same frame the rotated instance becomes visible.
local chair
for _, body in ipairs(physics.list) do
    if body.item.shape.id == "bugholzstuhl" then chair = body break end
end
local p = {x=chair.x, y=chair.y, z=chair.z, distance=2.1}
local camera = {eye={x=p.x,y=p.y,z=p.z+p.distance},yaw=0}
view.nearby = {chair.item}
local function draw()
    view:poses(physics, {})
    view:draw(renderer,camera)
end
local old = frame(0, p, draw)
local function tip(x, angle)
    physics:set(chair.id, x, p.y, p.z, math.sin(angle/2), 0, 0, math.cos(angle/2))
    return frame(0, p, draw)
end
local upright = tip(p.x + .05, 0)
local fallen = tip(p.x + .05, math.pi/2)
local empty = tip(p.x + 5, 0)
assert(changed(upright,fallen) > 500 and changed(empty,fallen) > 500)
view.nearby = {}
assert(frame(0,p,draw) == empty, "Ghost of the original chair")
view.nearby = {chair.item}
physics:set(chair.id, p.x, p.y, p.z, 0, chair.home.qy, 0, chair.home.qw, nil, true)
assert(not physics.hidden[chair.item] and frame(0,p,draw) == old)
print("PASS world motion | anchored wind, rotated chair, distance and restore")
