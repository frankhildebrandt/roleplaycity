-- Real in-game stills from the same scene and the same model loader as the walkthrough.
local Game = require("games.linden")
local Bench = require("tests.bench_objects")
local regulars = require("examples.kneipe.guests")

-- Share the actual Lua placement list with the optional Cycles render.
local function saveLayout(objects)
    local file = assert(io.open("../ensemble.csv", "w"))
    for _, item in ipairs(objects.all) do
        assert(file:write(("%s,%.8f,%.8f,%.8f,%.8f,%.8f\n"):format(
            item.shape.id, item.x, item.y, item.z, item.yaw, item.scale)))
    end
    assert(file:close())
end

-- Use overview range so even the smallest props are actually decoded and submitted at LOD2.
local function checkLevels(scene)
    local placements = scene.world.objects
    local models = {}
    for _, item in ipairs(placements.all) do models[item.shape] = true end
    local focus = {id = 0, x = 0, z = 0}
    for lod, z in ipairs({0, 38, 130}) do
        local camera = {
            eye = {x = 0, y = 2.45, z = z}, target = {x = 0, y = 2.45, z = -4},
            yaw = 0, overview = true,
        }
        scene.style.fov = ({65, 12, 4})[lod]
        scene:update(focus, {}, 0, true)
        local measure = Bench.measure(scene)
        scene:render(focus, {}, camera, 0)
        local stats = measure()
        local expected = 0
        for shape in pairs(models) do expected = expected + shape.levels[lod].batches end
        assert(stats.lod[lod] == #placements.all and stats.batches == expected)
        assert(window.screenshot("../screens/lod" .. (lod-1) .. ".png"))
        window.finish()
        print(("LOD%d  %d instances, %d batches, %d triangles"):format(
            lod-1, stats.instances, stats.batches, stats.triangles))
    end
end

-- Drive the normal controls, HUD and camera through the front door and onto a stool.
local function walkIn(scene, guest, frame, camera)
    window.focused = function() return true end
    local held, pressed
    input.down = function(code) return code == held end
    input.pressed = function(code) return code == pressed end
    held = string.byte("W")
    for i = 1, 38 do
        frame(i / 10, 0.1)
        window.finish()
    end
    assert(guest.z < -4.8 and not guest.state.sitting)
    held, pressed = nil, string.byte("E")
    frame(3.9, 0.1)
    window.finish()
    assert(guest.state.sitting)
    pressed = string.byte("C")
    frame(4, 0.1)
    window.finish()
    assert(camera.first)
    pressed = nil
    frame(4.6, 0.1)
    assert(window.screenshot("../screens/blick.png"))
    window.finish()
    pressed = string.byte("E")
    frame(4.7, 0.1)
    window.finish()
    assert(not guest.state.sitting and guest.z > -5)
    pressed = string.byte("B")
    frame(5, 0.1)
    assert(scene.avatars[2] and scene.avatars[7])
    window.finish()
    frame(5.1, 0.1)
    assert(not scene.avatars[2])
    window.finish()
    pressed = string.byte("E")
    for i, x in ipairs({-4.84, -0.82}) do
        guest.x, guest.z = x, -10.73
        local verb, door = Game.interaction(scene.world, guest, {guest})
        assert(verb == "open")
        frame(4 + i * 2, 0.1)
        assert(scene.world.open[door.id] and door.object.x > x + 1.28)
        window.finish()
        frame(5 + i * 2, 0.1)
        assert(not scene.world.open[door.id] and math.abs(door.object.x - x) < 0.001)
        window.finish()
    end
    pressed = nil
end

local function photographer(scene, origin)
    local time = 6
    return function(name, x, y, z, tx, ty, tz, fov, actors)
        if origin then
            x, z, tx, tz = x + origin.x, z + origin.z, tx + origin.x, tz + origin.z
        end
        scene.style.fov = fov
        local camera = {
            eye = {x = x, y = y, z = z}, target = {x = tx, y = ty, z = tz},
            yaw = math.atan2(tx - x, z - tz),
        }
        local focus = {id = 0, x = x, z = z}
        scene:update(focus, actors or {}, time, true)
        scene:render(focus, actors or {}, camera, time)
        assert(window.screenshot("../screens/" .. name .. ".png"))
        window.finish()
        time = time + 1
    end
end

-- Check the actual island neighbours and the game lighting in a separate read-only world.
local function westhafen(fonts)
    local world = require("engine.world").new(Game.layout)
    world.environment = Game.environment.preview(17.5)
    local style = setmetatable({}, {__index = require("games.linden.client")})
    local scene = require("engine.client.scene").new(world, style, fonts)
    local view = photographer(scene, require("games.linden.island.atlas").targets.kneipe.origin)
    view("westhafen", -17.5, 9.812, -8.97, -1.346, 2.013, -7.973, 54)
    view("seiteneingang", -9.889, 1.738, -12.882, -5.672, 1.573, -10.967, 54)
    view("kontor", -1.253, 1.658, -11.754, 1.087, 1.254, -13.617, 68)
    view("westhafen_wc", -2.528, 1.512, -11.719, -3.705, 1.074, -13.979, 71)
    view("westhafen_flur", -5.56, 1.587, -9.847, -3.818, 1.987, -11.37, 79)
    view("westhafen_bar", 5.201, 1.737, -0.625, -0.324, 1.372, -6.082, 61)
end

return function(scene, guest, frame, camera)
    walkIn(scene, guest, frame, camera)
    saveLayout(scene.world.objects)
    checkLevels(scene)
    local view = photographer(scene)
    view("kai", -5.3, 3.06, 11.6, 0.1, 2.67, -1.42, 42)
    view("mole", -8.51, 2.27, 11.4, -0.5, 2.59, -1.92, 40)
    view("dach", 11.88, 9.03, 12.52, -0.3, 2.3, -3.58, 39)
    view("eingang", 0.12, 1.65, 6.03, 0, 1.83, -0.5, 58)
    view("schankraum", 5.201, 1.737, -0.625, -0.324, 1.372, -6.082, 61)
    view("tresen", -1.432, 1.56, -2.104, -0.525, 1.29, -7.283, 52)
    view("zapfhahn", -1.52, 1.51, -5.387, -0.622, 1.235, -6.79, 45)
    view("stammtisch", 0.48, 1.433, -3.105, 3.9, 1.172, -2.673, 55)
    view("dart", -3.283, 1.72, -4.126, -5.684, 1.658, -4.433, 39)
    view("flur", -5.56, 1.587, -9.847, -3.818, 1.987, -11.37, 79)
    view("buero", -1.253, 1.658, -11.754, 1.087, 1.254, -13.617, 68)
    view("wc", -2.528, 1.512, -11.719, -3.705, 1.074, -13.979, 71)
    view("waschbecken", -3.306, 1.532, -12.676, -4.94, 1.398, -14.013, 51)
    view("durchgang", -4.522, 1.642, -6.213, -4.282, 1.618, -9.641, 61)
    view("anbau", -11.775, 3.446, -17.86, -3.9, 1.874, -10.694, 53)
    local guests = {guest}
    guest.x, guest.z = 0.56, -12.764
    assert(Game.action(scene.world, guest, guests, "use") and guest.state.sitting)
    view("dienst", -0.861, 1.49, -12.476, 1.182, 1.175, -13.084, 62, guests)
    assert(Game.action(scene.world, guest, guests, "use"))
    guest.x, guest.z = -2.721, -12.98
    assert(Game.action(scene.world, guest, guests, "use") and guest.state.sitting)
    local passer = Game.spawn(2, "Ole")
    passer.x, passer.z = -4.84, -10.72
    assert(Game.action(scene.world, passer, {guest, passer}, "use"))
    view("sichtschutz", -4.732, 1.64, -10.443, -3.27, 1.395, -13.43, 61, guests)
    assert(Game.action(scene.world, passer, {guest, passer}, "use"))
    assert(Game.action(scene.world, guest, guests, "use"))
    guest.x, guest.z = 2.043, -3.175
    assert(Game.action(scene.world, guest, guests, "use") and guest.state.sitting)
    view("bank", 1.53, 1.221, -1.96, 3.4, 1.057, -2.739, 55, guests)
    assert(Game.action(scene.world, guest, guests, "use"))
    guest.x, guest.z = -1.55, -4.934
    assert(Game.action(scene.world, guest, guests, "use") and guest.state.sitting)
    view("hocker", -4.198, 1.201, -5.107, -1.545, 1.013, -5.976, 47, guests)
    assert(Game.action(scene.world, guest, guests, "use"))
    guest.x, guest.z = -5.083, -2.16
    assert(Game.action(scene.world, guest, guests, "use") and guest.state.sitting)
    view("fass", -3.9, 1.029, -4.242, -3.962, 0.95, -2.149, 56, guests)
    local crowd = regulars(scene.world)
    assert(#crowd == 12)
    view("feierabend", -5.338, 2.232, -8.891, -0.187, 1.018, -4.053, 64, crowd)
    view("runde", 0.336, 1.403, -2.391, 3.75, 1.063, -2.169, 53, crowd)
    view("schicht", -4.804, 1.65, -3.067, -0.412, 1.25, -6.397, 59, crowd)
    view("stube", 5.257, 2.11, -0.523, -0.59, 1.08, -5.3, 64, crowd)
    view("thekenablage", 1.22, 1.59, -5.58, 1.42, 0.91, -6.51, 38)
    westhafen(scene.fonts)
    print("PASS Kuttermond renders, including Westhafen")
end
