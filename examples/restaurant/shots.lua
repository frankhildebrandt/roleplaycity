local Game = require("games.linden")
local Templates = require("games.linden.editor.templates")

-- Export the exact transforms used in-game for the optional Blender section view.
local function export(objects, directory)
    local file = assert(io.open(directory .. "/layout.tsv", "w"))
    for _, item in ipairs(objects.all) do
        file:write(item.shape.id, "\t", item.x, "\t", item.y, "\t", item.z,
                   "\t", item.yaw, "\t", item.scale, "\n")
    end
    assert(file:close())
end

-- Exercise the native decoder and texture upload even for LODs outside the camera shots.
local function validate(scene)
    local count = 0
    for _, shape in pairs(scene.world.objects.library) do
        local model = scene.objects:asset(shape).model
        for level = 0, 2 do scene.renderer:objects(model, level, {0, -80, 0, 0, 1}) end
        count = count + 1
    end
    print(("PASS %d restaurant and shared GLBs × 3 LODs"):format(count))
end

-- Use the walkthrough's real movement, animation, seat selection, HUD and camera.
local function walkthrough(world, player, directory, step, dispatch, draw)
    local now = 0
    local function move(n, x, z)
        for _ = 1, n do
            now = now + 0.1
            step(now, 0.1, x, z)
        end
    end
    local function capture(name)
        draw(now)
        assert(window.screenshot(directory .. "/" .. name .. ".png"))
        window.finish()
    end
    move(1, 0, 0)
    capture("start")
    move(43, 0, -1)
    assert(player.z < -4 and player.distance > 13.9)
    move(4, 1, 0)
    dispatch("camera")
    dispatch("use")
    assert(player.state.sitting)
    move(6, 0, 0)
    capture("sitzblick")
    dispatch("use")
    move(6, 0, 0)
    assert(not player.state.sitting)

    local function use(verb)
        assert(Game.interaction(world, player, {player}) == verb, "Expected " .. verb)
        dispatch("use")
        move(1, 0, 0)
    end
    local function cross(steps, direction)
        use("open")
        move(steps, 0, direction)
        use("close")
    end
    move(4, -1, 0)
    move(3, 0, 1)
    move(12, -1, 0)
    move(6, 0, -1)
    move(16, -1, 0)
    move(1, 0, 1)
    cross(5, 1)
    move(2, 0, 1)
    use("sit")
    move(6, 0, 0)
    capture("arbeitsplatz")
    use("stand")
    move(2, 0, -1)
    cross(5, -1)
    move(3, 0, -1)
    cross(4, -1)
    move(3, 0, -1)
    move(4, -1, 0)
    use("sit")
    use("stand")
    move(4, 1, 0)
    move(3, 0, 1)
    cross(4, 1)
    assert(not player.state.sitting and not next(world.open))
    print("PASS walkthrough through both sliding doors, office chair and WC")
end

return function(scene, player, style, directory, step, dispatch, draw)
    walkthrough(scene.world, player, directory, step, dispatch, draw)
    export(scene.world.objects, directory)
    local guests, nextId = {}, 2
    local function seat(x, z, look)
        local guest = Game.spawn(nextId, Templates.names[look])
        guest.x, guest.z, guest.state.look = x, z, Templates.codes[look]
        assert(not scene.world:blocked(x, z, Game.radius))
        assert(Game.action(scene.world, guest, guests, "use") and guest.state.sitting)
        guests[nextId] = guest
        nextId = nextId + 1
    end
    local function capture(name, x, y, z, tx, ty, tz, fov)
        local camera = {
            eye = {x = x, y = y, z = z}, target = {x = tx, y = ty, z = tz},
            yaw = math.atan2(tx - x, z - tz), inside = true,
        }
        style.fov = fov
        scene:update(player, guests, 4, true)
        scene:render(player, guests, camera, 4, name == "front" and function() validate(scene) end)
        assert(window.screenshot(directory .. "/" .. name .. ".png"))
        window.finish()
    end
    player.x, player.z = 0, -4
    capture("front", 1.91, 3.35, 16.09, -0.642, 3.31, -0.61, 45.8)
    capture("innen", 0.10, 1.78, -1.32, -0.18, 1.51, -8, 68)
    capture("empfang", -0.66, 1.67, -0.26, -2.71, 1.16, -2.03, 44)
    capture("pass", 0.65, 1.75, -5.92, 0, 1.42, -10.14, 54)
    capture("kueche", -4.79, 1.83, -10.42, -0.842, 1.17, -13.04, 53)
    capture("gang", 0.055, 1.443, -9.061, 0.284, 1.139, -10.05, 29)
    capture("rueckseite", 9.91, 4.02, -27.54, 0, 2.85, -13.9, 44)
    capture("lieferung", 3.75, 2.06, -10.72, -0.79, 1.12, -13.09, 49)
    capture("seite", -14, 6, 12, 0, 2.8, -5, 45)
    capture("anbau", -18.23, 3.47, 0.51, -9.97, 2.43, -4.51, 56)
    capture("gedeck", 3.08, 1.53, -4.13, 2.22, 0.835, -5.13, 37)
    capture("bank", -3.48, 1.56, -1.02, -6.11, 0.863, -2.67, 45)
    player.x, player.z = -9.05, -5.1
    capture("zugang", -3.18, 1.68, -5.1, -7.63, 1.87, -5.1, 61)
    capture("vorraum", -7.06, 1.658, -5.1, -10.47, 1.75, -5.1, 83)
    capture("buero", -8.147, 1.662, -3.503, -10.74, 1.188, -2.144, 60)
    capture("ablage", -10.38, 1.609, -1.29, -8.19, 1.268, -2.29, 65)
    capture("schreibtisch", -9.83, 1.31, -2.865, -10.771, 1.137, -2.29, 49)
    capture("wc", -9.715, 1.64, -6.428, -9.325, 1.132, -9.091, 76)
    player.x, player.z = 0, -4
    seat(-6.923, -1.218, 2)
    seat(-4.324, -2.26, 5)
    seat(-6.923, -4.18, 8)
    seat(-4.324, -3.18, 3)
    capture("service", 0.092, 1.591, -11.286, -1.392, 1.217, -3.951, 58)
    capture("gespraech", -5.946, 1.498, -0.386, -6.026, 1.001, -2.81, 52)
    capture("sitzprobe", -5.93, 0.775, -0.342, -6.022, 0.693, -2.65, 53)
    capture("gaststube", 1.65, 1.794, -0.739, -4.1, 1.182, -5.08, 59)
end
