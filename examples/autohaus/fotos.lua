-- Render the shipped GLBs with the same Lua scene, streaming, lighting and avatars as the demo.
package.path = arg[1] .. "/?.lua;" .. arg[1] .. "/?/init.lua"
local Demo = require("games.autohaus")
local style = setmetatable({}, {__index = require("games.autohaus.client")})
local Templates = require("games.linden.editor.templates")
local World = require("engine.world")
local Scene = require("engine.client.scene")
local Bench = require("tests.bench_objects")
local Fonts = require("engine.client.fonts")
local world = World.new(Demo.layout)
local x, z = Demo.site.x, Demo.site.z
local base = world:height(x, z)

window.open(1600, 960, Demo.title, true)
local scene = Scene.new(world, style, Fonts.new())

local function point(a, b, c)
    return {x = x + a, y = base + b, z = z + c}
end

local function shot(name, eye, target, fov, actors)
    assert(not world:blocked(eye.x, eye.z, Demo.radius), "Camera in a collider: " .. name)
    style.fov = fov
    local camera = {
        eye = eye, target = target, inside = true,
        yaw = math.atan2(target.x - eye.x, eye.z - target.z),
    }
    scene:update(eye, actors or {}, 1, true)
    local measured = Bench.measure(scene)
    scene:render(eye, actors or {}, camera, 1)
    local stats = measured()
    assert(window.screenshot(arg[2] .. "/" .. name .. ".png"))
    window.finish()
    print(("OK %-14s %3d instances / %3d batches / %6d triangles / LOD %s"):format(
        name, stats.instances, stats.batches, stats.triangles, table.concat(stats.lod, "/")))
end

local function discussion(office)
    local players = {Demo.spawn(1, "Mira"), Demo.spawn(2, "Frank")}
    for i, p in ipairs(players) do
        if office then
            p.x, p.z = x + (i == 1 and -4.18 or -.21), z - 18.64
        else
            p.x, p.z = x + 6.65 + (2*i - 3), z - 3.2
        end
        p.state.look = Templates.codes[i == 1 and 2 or 5]
        assert(not world:blocked(p.x, p.z, Demo.radius))
        assert(Demo.action(world, p, players, "use") and p.state.sitting)
    end
    return players
end

shot("aussen", point(-18.53, 5.86, 20), point(0, 2.44, -5.84), 41.3)
shot("dach", point(-51, 35, -42), point(0, 2.4, -10.2), 25)
shot("ferne", point(-84, 55, 98), point(0, 2.2, -10.2), 13)
shot("front", point(3.21, 2.61, 22.34), point(1.43, 2.99, -1.02), 44.1)
shot("seite", point(23.1, 7.09, 19.98), point(0, 2.27, -4.92), 41)
shot("eingang", point(0, 2.2, 9.91), point(0, 2.89, 0), 52)
shot("schauraum", point(-.63, 1.91, -.08), point(-2.69, 1.42, -10.22), 84.4)
shot("ensemble", point(10.13, 1.99, -1.04), point(1.18, 1.17, -9.49), 65, discussion())
shot("podest", point(.4, 1.69, -4.35), point(-6.33, .85, -4.74), 39)
shot("angebot", point(-2.42, 1.46, -.951), point(-6.07, .96, -4.52), 42)
shot("empfang", point(.09, 1.566, -7.04), point(0, 1.541, -12.98), 49)
shot("felgen", point(-6.52, 1.61, -12.53), point(-8.14, 1.029, -15.27), 55)
shot("buero", point(-5.59, 1.61, -17.46), point(-1.96, 1.068, -18.68), 54, discussion(true))
shot("arbeitsplatz", point(-4.78, 1.65, -20.12), point(-1.72, 1.11, -18.09), 59)
shot("plan", point(-.36, 1.54, -19.51), point(-2.18, 1.21, -17.34), 62)
shot("wc", point(4.69, 1.49, -16.56), point(4.08, 1.17, -20.23), 58)
shot("anbau", point(-.46, 3.04, -25.72), point(0, 2.17, -19.98), 84)
shot("uebergabe", point(10.21, 1.88, -7.29), point(7.21, 1.27, -11.55), 49)
shot("beratung", point(5.52, 1.663, -.98), point(6.65, .898, -4.29), 47, discussion())
