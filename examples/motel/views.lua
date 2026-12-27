-- Fixed camera paths through the actual scene. No replacement materials or mock meshes.
local Game = require("games.linden")

return function(scene, style, directory)
    local objects, loaded = scene.world.objects, 0
    for _, id in ipairs(storage.folders("assets/objects")) do
        if id:match("^motel_") then
            local shape = objects.library[id] or objects:define(id, {})
            assert(scene.objects:asset(shape).model, id)
            loaded = loaded + 1
        end
    end
    assert(loaded > 0)
    print("PASS " .. loaded .. " motel GLBs in the native renderer")

    local function view(name, eye, target, fov, actors)
        local camera = {
            eye = {x = eye[1], y = eye[2], z = eye[3]},
            target = {x = target[1], y = target[2], z = target[3]},
            yaw = math.atan2(target[1] - eye[1], eye[3] - target[3]),
        }
        local focus = {id = 0, x = eye[1], z = eye[3]}
        style.fov = fov
        scene:update(focus, actors or {}, 6, true)
        scene:render(focus, actors or {}, camera, 6)
        assert(window.screenshot(directory .. "/" .. name .. ".png"), name)
        window.finish()
        print("PASS " .. name)
    end
    view("kueste", {-18.8, 7.64, 28.1}, {-5.6, 1.51, -0.5}, 44)
    view("schild", {-15.7, 2.43, 15.53}, {-14.02, 3.39, 0.4}, 51)
    view("gang", {-8.715, 1.66, 1.85}, {-3.36, 1.33, 0.78}, 64)
    view("empfang", {-13.044, 1.604, -1.51}, {-11.745, 1.372, -5.85}, 53)
    view("duene", {-6.354, 1.54, -1.844}, {-4.95, 1.183, -5.39}, 57)
    view("reede", {-1.694, 1.53, -1.609}, {1.329, 1.075, -4.315}, 63)
    view("bad", {-7.22, 1.524, -4.619}, {-7.94, 1.238, -6.325}, 77)
    view("gepaeck", {-5.197, 1.493, -3.769}, {-8.01, 1.068, -1.89}, 51)
    local guest = Game.spawn(1, "Tom")
    guest.x, guest.z, guest.distance = -4.724, -1.807, 0
    assert(Game.action(scene.world, guest, {guest}, "use") and guest.state.sitting)
    view("sitzplatz", {-7.587, 1.46, -3.75}, {-4.39, 1.015, -1.11}, 44, {guest})
    view("fern", {12, 12.5, 70}, {-3.15, 1.5, 0}, 22)
    view("giebel", {21.55, 2.92, 6.04}, {11, 1.9, -1.52}, 52)
    view("rueckseite", {8, 7.3, -19.55}, {1, 1.5, -2.35}, 59)
    view("rueckschild", {-16.63, 2.29, -3.64}, {-16.41, 3.11, 5.79}, 49)
end
