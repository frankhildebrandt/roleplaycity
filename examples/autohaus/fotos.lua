-- Render the shipped GLBs with the same Lua scene, streaming, lighting and avatars as the demo.
package.path = arg[1] .. "/?.lua;" .. arg[1] .. "/?/init.lua"
local Demo = require("games.autohaus")
local style = setmetatable({}, {__index = require("games.autohaus.client")})
local Templates = require("games.linden.editor.templates")
local World = require("engine.world")
local Scene = require("engine.client.scene")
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
    scene:render(eye, actors or {}, camera, 1)
    assert(window.screenshot(arg[2] .. "/" .. name .. ".png"))
    window.finish()
    print("OK " .. name)
end

local function discussion()
    local players = {Demo.spawn(1, "Mira"), Demo.spawn(2, "Frank")}
    for i, p in ipairs(players) do
        p.x, p.z = x + 6.65 + (2*i - 3), z - 3.2
        p.state.look = Templates.codes[i == 1 and 2 or 5]
        assert(not world:blocked(p.x, p.z, Demo.radius))
        assert(Demo.action(world, p, players, "use") and p.state.sitting)
    end
    return players
end

shot("aussen", point(-18.53, 5.86, 20), point(0, 2.44, -5.84), 41.3)
shot("front", point(3.21, 2.61, 22.34), point(1.43, 2.99, -1.02), 44.1)
shot("seite", point(23.1, 7.09, 19.98), point(0, 2.27, -4.92), 41)
shot("eingang", point(0, 2.2, 9.91), point(0, 2.89, 0), 52)
shot("schauraum", point(-.63, 1.91, -.08), point(-2.69, 1.42, -10.22), 84.4)
shot("ensemble", point(10.13, 1.99, -1.04), point(1.18, 1.17, -9.49), 65, discussion())
shot("podest", point(.4, 1.69, -4.35), point(-6.33, .85, -4.74), 39)
shot("angebot", point(-2.42, 1.46, -.951), point(-6.07, .96, -4.52), 42)
shot("empfang", point(1.92, 1.566, -7.04), point(-.1, 1.475, -12.98), 42)
shot("felgen", point(-5.71, 1.61, -11.62), point(-6.75, 1.029, -15.27), 49)
shot("uebergabe", point(10.21, 1.88, -7.29), point(7.21, 1.27, -11.55), 49)
shot("beratung", point(5.52, 1.663, -.98), point(6.65, .898, -4.29), 47, discussion())
