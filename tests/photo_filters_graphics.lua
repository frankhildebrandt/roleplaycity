local Fixture = require("tests.admin.fixture")
local Filters = require("games.linden.photos.filters")
local Sender = require("engine.photos.client")

-- check3d photo_filters [scene|ansicht|messung]. Photographs synthetic scenes, saves every filter of each and shows the review.
-- RPC_PHOTO_DIRECTORY receives the pictures. tests/photo_filters.py compares them and builds the overviews.
return function(client, game)
    local directory = assert(os.getenv("RPC_PHOTO_DIRECTORY"))
    assert(os.ensureDirectory(directory))
    local _, me, inbox = Fixture()
    local session = {game=game, managed=true, id=1, count=1, players={me}, inbox=inbox, photos=Sender.new()}
    function session:action() error("No test may send a photo") end
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    client.session = session
    client.editor:sync(session)
    local photo, camera = client.photos, client.camera
    local longest, before = 0, nil

    local function draw(name)
        if not client.scene.still then client.actors:update(session.players, 1) end
        photo:update(client)
        client:render(clock.now(), name and directory .. "/" .. name .. ".png")
        local now = clock.now()
        if before and not name then longest = math.max(longest, now - before) end
        before = not name and now or nil
    end
    local function wait(ready)
        local untilTime = clock.now() + 60
        repeat
            draw()
            assert(clock.now() < untilTime, "Timeout")
        until ready()
    end
    local function settled() return photo.darkroom:settled() end
    local function saved() return not photo.darkroom.saving end

    local function shoot(size, factor)
        photo.size, photo.factor, photo.ultra = size, window.photoTarget and factor or 4, true
        photo:act(client, "shutter")
        wait(function() return not photo.shot and not photo.pending end)
        assert(photo.last and photo.last.share, photo.toast)
        photo.mode = "review"
        for _ = 1, 30 do draw() end
    end
    local function keep(label)
        photo.darkroom:save()
        assert(photo.darkroom.saving, label)
        wait(saved)
        assert(photo.toast:find("Gespeichert", 1, true), photo.toast)
        print("VERSION", label, photo.last.path, photo.toast:match("(%S+)$"))
    end

    local scenes = {
        portrait = {hour=14.5, x=1303, z=-2402, yaw=0, eye={1302.52, 1.62, -2403.15}, turn=2.75, fov=38},
        strasse = {hour=16, x=-110.4, z=53.5, yaw=math.pi, eye={-108, 1.7, 60}, turn=-0.12, fov=55},
        nacht = {hour=22, x=375.5, z=11596.6, yaw=0.15, eye={375, 1.6, 11593}, turn=math.pi, fov=52},
    }
    local function stage(scene)
        client.world.environment = game.environment.preview(scene.hour, 7254)
        me.x, me.z, me.yaw = scene.x, scene.z, scene.yaw
        photo.camera, photo.mode, photo.toast = nil, nil, nil
        camera.yaw, camera.pitch, camera.zoom = scene.turn, 0.1, 3
        for _ = 1, 20 do draw() end
        photo:act(client, "finder")
        draw()
        local eye, view = scene.eye, photo.camera
        view.eye = {x=eye[1], y=client.world:height(eye[1], eye[3])+eye[2], z=eye[3]}
        view.yaw, view.pitch, view.fov = scene.turn, 0.03, scene.fov
        for _ = 1, 20 do draw() end
    end

    local function views()
        stage(scenes.strasse)
        shoot(1, 2)
        local room = photo.darkroom
        room:choose(7)
        wait(settled)
        draw("gross-stimmung")
        room:choose(1)
        wait(settled)
        draw("gross-filme")
        room.tab, room.contrast, room.warmth = 3, 0.25, -0.4
        wait(settled)
        draw("gross-regler")
        photo:act(client, "share")
        assert(photo.mode == "confirm")
        client:render(clock.now(), directory .. "/gross-freigabe.png")
        photo:act(client, "back")
        window.resize(560, 420)
        for _ = 1, 3 do draw() end
        draw("klein-regler")
        room:choose(8)
        wait(settled)
        draw("klein-stimmung")
        window.resize(1280, 800)
    end

    local function measure(name, work)
        before, longest = nil, 0
        local start, frames = clock.now(), 0
        local done = work(function() frames = frames + 1 draw() end)
        print(("TIME %s %.3f s, %d frames, longest %.1f ms"):format(name, clock.now() - start, done or frames, longest * 1000))
    end
    local function timings()
        io.stdout:setvbuf("no")
        stage(scenes.strasse)
        measure("idle finder", function(step) for _ = 1, 200 do step() end end)
        shoot(3, 1)
        assert(photo.last.w == (window.photoTarget and 7680 or photo.last.w))
        local room = photo.darkroom
        measure("idle review", function(step) for _ = 1, 300 do step() end end)
        measure("20 previews", function(step)
            for index = 1, 20 do
                room:choose((index - 1) % #Filters + 1)
                repeat step() until settled()
            end
        end)
        for _, index in ipairs({5, 7, 12}) do
            room:choose(index)
            wait(settled)
            room:save()
            measure("8K version " .. Filters[index].file, function(step) repeat step() until saved() end)
            assert(photo.toast:find("Gespeichert", 1, true), photo.toast)
        end
    end

    window.limit(0)
    window.resize(1280, 800)
    local wanted = arg[3]
    if wanted == "ansicht" then return views() end
    if wanted == "messung" then return timings() end
    for _, name in ipairs(wanted and {wanted} or {"portrait", "strasse", "nacht"}) do
        stage(assert(scenes[name], name))
        shoot(1, 2)
        local original = photo.last.path
        for index = 1, #Filters do
            photo.darkroom:choose(index)
            wait(settled)
            keep(name .. " " .. index)
            local file = assert(io.open(directory .. "/" .. photo.toast:match("(%S+)%.png$") .. ".jpg", "wb"))
            assert(file:write(pictures.attachment()) and file:close())
        end
        assert(photo.last.path == original)
    end
end
