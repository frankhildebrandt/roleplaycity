-- Real camera positions through the model instances, in game metres.
local Game = require("games.linden")
local Bench = require("tests.bench_objects")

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

    local function view(name, eye, target, fov, floor, actors, hour)
        local camera = {
            eye = {x = eye[1], y = eye[2], z = eye[3]},
            target = {x = target[1], y = target[2], z = target[3]},
            yaw = math.atan2(target[1] - eye[1], eye[3] - target[3]),
            floor = floor == 1 and 3.84 or 0,
        }
        local focus = {id = 0, x = eye[1], z = eye[3], state = {floor = floor or 0}}
        if name == "kueste" then focus.x, focus.z = 0, 9.4 end
        style.fov, style.preview = fov, Game.environment.preview(hour or 14)
        scene:update(focus, actors or {}, 6, true)
        local measure = Bench.measure(scene)
        scene:render(focus, actors or {}, camera, 6)
        local stats = measure()
        assert(window.screenshot(directory .. "/" .. name .. ".png"), name)
        window.finish()
        print(("PASS %s   %d instances   %d batches   %d triangles   LOD %s"):format(
            name, stats.instances, stats.batches, stats.triangles, table.concat(stats.lod, "/")))
    end

    view("kueste", {-1.15, 15.9, 44.6}, {0, 2.37, 1.3}, 43)
    view("hof", {.78, 2.32, 13.925}, {.235, 3.04, 0}, 62)
    view("treppe", {-2.19, 1.69, 7.685}, {-6.3, 3.284, .67}, 60)
    view("schild", {-4.9, 2.43, 20.86}, {-7.91, 3.29, 6.4}, 49)
    view("rueckschild", {-9.16, 2.4, 1.1}, {-7.91, 3.38, 10.515}, 50)
    view("gang", {-11.952, 5.493, 10.884}, {-12.984, 5.031, 5.15}, 60, 1)
    view("empfang", {-11.54, 1.604, -5.89}, {-10.245, 1.442, -10.23}, 53)
    view("duene", {.671, 1.59, -6.216}, {1.487, 1.196, -10.21}, 54)
    view("reede", {-5.26, 1.53, -6.02}, {-3.535, 1.075, -8.976}, 61)
    view("bad", {-.54, 1.524, -9.007}, {-1.218, 1.238, -10.705}, 77)
    view("schrank", {1.46, 1.497, -8.902}, {-1.783, 1.186, -7.46}, 53)
    view("kueche", {-16.65, 1.5, 10.02}, {-16.95, 1.173, 6.57}, 53)
    view("koje", {-15.31, 5.383, 8.928}, {-17.743, 5.043, 7.389}, 62, 1)
    local guest = Game.spawn(1, "Tom")
    guest.x, guest.z, guest.distance, guest.state.floor = 1.203, -6.164, 0, 1
    assert(Game.action(scene.world, guest, {guest}, "use") and guest.state.sitting)
    view("sitzplatz", {-1.176, 5.299, -8.13}, {1.843, 4.855, -5.49}, 44, 1, {guest})
    view("fern", {18, 15.5, 83}, {0, 2.1, 0}, 22)
    view("giebel", {23.55, 3.42, 18.04}, {13.1, 3.57, 8.52}, 52)
    view("rueckseite", {18, 9.3, -34.55}, {1, 2.5, -4.35}, 53)
    view("abend", {-1.6, 3.89, 21.1}, {-1.6, 3.43, 0}, 59, 0, nil, 18.355)
end
