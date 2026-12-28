local Scene = require("engine.client.scene")
local Environment = require("games.linden.environment")
local Stage = require("tests.coastline_scene")
local path = arg[3] or "build/coastline"
if not arg[3] then assert(os.ensureDirectory("build")) end
assert(os.ensureDirectory(path))
window.open(1280, 720, "Lindenholm", true)
window.limit(0)
assert(not window.visible())
local width, height = window.renderSize()
if width > 1600 then
    window.resize(math.floor(1280*1536/width), math.floor(720*864/height))
    window.begin()
    window.finish()
end

local style = {
    sky = 0x6ab2de, horizon = 0xf6e8d0, farPlane = 7000, shadowSize = 2048,
    scenery = {labels = Stage.labels, labelDetail = function() return 1 end},
}
local world = require("engine.world").new({size = 48, extent = 150})
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local cell = {x = 3216, z = -2112, doors = {}}
local tile = {cell = cell}
scene.tiles.loaded = {tile}
local time = 0

local function load(buildings, detail)
    if tile.mesh then tile.mesh:release() end
    cell.buildings = buildings
    local g = Geometry.new()
    Stage.draw(g, buildings, detail)
    print("LOD", detail, #buildings, buildings[1].kind, g:triangles())
    if arg[5] == "bare" then
        g:box(0, -0.21, 0, 1000, 0.42, 1000, 0xaaa18d)
    else
        Stage.street(g, buildings)
    end
    g:upload()
    tile.detail, tile.mesh = detail, g
    scene.tiles.batch = nil
    scene.shadows = require("engine.client.shadows").new()
end

local function frame(x, y, z, tx, ty, tz, fov, hour)
    local eye = {x = cell.x+x, y = y, z = cell.z+z}
    local aim = {x = cell.x+tx, y = ty, z = cell.z+tz}
    local camera = {eye = eye, target = aim, yaw = math.atan2(tx-x, z-tz), overview = true}
    world.environment = Environment.preview(hour or 14.8)
    style.fov = fov
    scene:render(eye, {}, camera, time)
end

if arg[4] == "flicker" then
    cell.x, cell.z = -96, 48
    return require("tests.coastline_flicker")(Stage, load, frame, path)
end

local function capture(name, ...)
    time = time+8
    frame(...)
    assert(window.screenshot(path .. "/" .. name .. ".png"))
    window.finish()
end

if arg[4] == "lod" then
    for level = 0, 3 do
        load(Stage.shops, level)
        capture("frontage-" .. level, -10.1, 7.1, 33.6, -1.3, 5.87, -3.1, 37.5)
        load(Stage.homes, level)
        capture("captain-" .. level, -22.3, 4.47, 32.9, -1.03, 3.53, -3.44, 37.1)
    end
    return
end

load(Stage.shops, 0)
capture("ladenzeile", -10.14, 3.75, 35.1, -1.22, 5.86, -2.86, 38.8)
capture("bummel", -19.17, 1.68, 7.61, -6.75, 3.52, -0.91, 48)
capture("schaufenster", -10.21, 1.67, 6.05, -5.84, 2.14, -0.4, 42)
capture("ausleger", -14.35, 1.68, 2.48, -9.76, 2.74, 0.46, 45)
capture("durchgang", -0.24, 1.65, 2.73, -1.23, 2.78, -6.39, 66)
capture("hof", 14.85, 4.83, -30.4, 0.17, 5.4, -10.86, 42, 10)
capture("dachlinien", 14.41, 18.06, 29.65, 1.33, 5.86, -4.26, 40)
capture("daemmerung", -9.1, 1.68, 13.16, -0.4, 4.76, 0, 47, 18.81)
load(Stage.homes, 0)
capture("reet", -13.1, 1.68, 14.9, -7.71, 3.48, -1.52, 36)
capture("haustuer", -7.91, 1.67, 6.82, -7.9, 1.76, 0, 40)
capture("kapitaenshaus", -31.4, 2.14, 14.814, -24, 3.41, -2.26, 34)
capture("friesengiebel", 16.26, 2.04, 15.72, 10.5, 3.5, -2.63, 36)
capture("neuengland", 19.48, 1.68, 15.21, 27.21, 3.3, -2.47, 33)
capture("dorfstrasse", -34.42, 2.24, 13.59, -8, 3.44, -0.58, 39.5)
load(Stage.lane, 0)
capture("gasse", -5.42, 1.68, -16.38, -1.926, 3.73, -4.1, 56, 14.43)
capture("verbund", -9.83, 2.84, -2.13, 0.21, 4.21, 1.27, 56, 16.1)
capture("gegenueber", -2.674, 1.68, 6.647, -11.951, 2.52, -0.7, 42, 9)
print("PASS coastline graphics")
