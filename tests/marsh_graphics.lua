local Game = require("games.linden")
local Scene = require("engine.client.scene")
local Bench = require("tests.bench_objects")
local Templates = require("games.linden.editor.templates")
local style = setmetatable({}, {__index = require("games.linden.client")})
local world = require("engine.world").new(Game.layout)
local output = arg[3] or "build-marsh/views"
assert(os.ensureDirectory(output))
window.open(1280, 720, "Lindenholm · Weideland", true)
window.limit(0)
assert(not window.visible())
local scene = Scene.new(world, style, require("engine.client.fonts").new())
local player, count = Game.spawn(1, "Mira"), 0

-- Guests use the same poses and seat interaction as clients joining the island.
local function visitors(name, point, yaw, guests)
    local actors = {}
    for i, g in ipairs(guests or {}) do
        local actor, pos = Game.spawn(i+1, Templates.names[g[3]]), point(g[1], g[2], 0)
        actor.x, actor.z, actor.state.look = pos.x, pos.z, Templates.codes[g[3]]
        actors[actor.id] = actor
        assert(not world:blocked(actor.x, actor.z, Game.radius), name .. " guest blocked")
        if g[4] then
            actor.yaw = math.rad(g[4])-yaw
        else
            assert(Game.action(world, actor, actors, "use") and actor.state.sitting, name .. " seat")
        end
    end
    return actors
end

-- Use the real island, terrain horizons and model batching. Ground cameras must fit a player.
local function view(site)
    local target = site.target
    local c, s = math.cos(target.yaw), math.sin(target.yaw)
    local base = world:height(target.x, target.z)
    local function point(x, z, y)
        return {x = target.x + c*x - s*z, z = target.z + s*x + c*z, y = base + y}
    end
    return function(frame, x, z, tx, tz, ty, fov, hour, high, guests)
        local name = target.id .. "-" .. frame
        if arg[4] and arg[4] ~= target.id and arg[4] ~= name then return end
        local eye, aim = point(x, z, high or 1.64), point(tx, tz, ty)
        player.x, player.z = eye.x, eye.z
        if not high then
            assert(not world:blocked(eye.x, eye.z, Game.radius), name .. " camera blocked")
            eye.y = world:height(eye.x, eye.z) + 1.64
        end
        local camera = {eye = eye, target = aim, yaw = math.atan2(aim.x-eye.x, eye.z-aim.z)}
        style.fov = fov
        world.environment = Game.environment.preview(hour, 30)
        count = count + 1
        local actors = visitors(name, point, target.yaw, guests)
        scene:update(player, actors, count*2, true)
        for id, actor in pairs(actors) do
            for i = 1, 18 do scene.avatars[id]:animate(actor, count*2+i/10, actors, world) end
        end
        local measure = Bench.measure(scene)
        scene:render(player, actors, camera, count*2+1.8)
        local stats = measure()
        assert(window.screenshot(output .. "/" .. name .. ".png"))
        window.finish()
        assert(stats.instances > 0 and stats.triangles > 0, name)
        if frame == "fern" then assert(stats.lod[3] > 0, name) end
        if frame == "anreise" then assert(stats.lod[1] > 0, name) end
        print(("%s  %d instances, %d batches, %d triangles, LOD %s"):format(
            name, stats.instances, stats.batches, stats.triangles, table.concat(stats.lod, "/")))
    end
end

local function capture(site, shot)
    local id = site.target.id
    shot("fern", id == "windhuf" and -5 or -54, 140, 0, -12, 3.2, 15, 13, id == "windhuf" and 64 or 36)
    shot("anreise", 0, 0, 0, -13, 2.97, 63, 14)
    shot("abend", 1.82, 2.92, 0, -13, 2.25, 59, 21.3)
    if id == "windhuf" then
        shot("hof", 28, 5.3, 7.12, -12, 1.21, 58, 15, 9.73)
        shot("koppel", 14.15, -3.2, 15.26, -6.5, .735, 53, 15)
        shot("boxen", -.275, -9.83, .067, -17.58, 1.53, 69, 13)
        shot("kammer", -2.81, -21.32, -4.96, -19.77, 1.11, 72, 13)
        shot("weide", 9.91, -1.11, 13, .05, .91, 56, 14, nil, {{11.94, -.79, 2}, {12.86, -.79, 5}})
    elseif id == "renette" then
        shot("hof", -15, 12, -3, -11, 2.13, 53, 9.5, 6.5)
        shot("obst", -14.36, -.73, -17.45, -10.42, 1.82, 59, 10)
        shot("presse", 1.43, -11.42, -.52, -15.36, 1.31, 48, 10)
        shot("laden", 5.57, -11.31, 7.61, -14.92, 1.25, 62, 16)
        shot("pause", -14.75, -5.46, -17.58, -7.51, 1.06, 49, 15, nil, {{-17.12, -6.54, 6}})
    elseif id == "farbenrain" then
        shot("feld", 22.89, 2.34, 8.92, -10.84, 1.31, 55, 11, 4.93)
        shot("ernte", 11.39, -5.11, 9.18, -10.2, .79, 58, 16)
        shot("glas", 0, -11.73, .41, -18.22, 1.73, 71, 13)
        shot("kasse", -3.08, -2.05, -4.7, -4.92, 1.43, 52, 16)
        shot("bank", 8.46, -20.48, 10.77, -24.24, 1.02, 52, 12, nil, {{10.32, -23.31, 3}})
    elseif id == "luettentanz" then
        shot("fest", 17.83, 7.76, 0, -11.22, 1.111, 58, 18, 8.46)
        shot("diele", -3.85, -4.38, 0, -16.38, 2.03, 53, 20.45)
        shot("buehne", -1.52, -15.74, 0, -21.01, 1.19, 62, 19.7, nil, {{.65, -19.47, 2, 180}})
        shot("buden", -6.99, -1.27, -11.24, -6.27, 1.52, 62, 13)
        shot("bank", 7.35, -11.65, 11.23, -12.49, .99, 49, 18.9, nil,
             {{9.84, -13.49, 5}, {9.84, -11.51, 6}})
    else
        shot("siel", 26, -20, -8, -20, 1.12, 48, 14, 8.3)
        shot("wasser", -20.5, -14.56, -9.78, -24, 1.46, 63, 10.4)
        shot("steg", -9.48, -12.06, -10, -26, 1.26, 57, 14)
        shot("pegel", -8.44, -21.43, -4.41, -20.11, -.337, 48, 13)
        shot("pumpe", 2.487, -7.496, .467, -10.39, 1.31, 60, 16.8)
        shot("wache", -7.52, -15.08, -4.71, -12.96, 1.04, 54, 17.8, nil, {{-4.39, -13.86, 5}})
    end
end

local sites = require("tests.place_sites")(world, require("games.linden.places.marsh"))
for _, site in ipairs(sites) do capture(site, view(site)) end
assert(count > 0, "Unknown marsh view")
