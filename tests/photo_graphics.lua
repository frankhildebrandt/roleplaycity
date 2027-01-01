local Fixture = require("tests.admin.fixture")
local Sender = require("engine.photos.client")
local Wire = require("engine.photos.wire")
local Options = require("games.linden.settings.options")
local Layout = require("games.linden.photos.layout")

-- The real camera, JPEG and review run in an isolated client. No network host is constructed.
return function(client, game)
    local directory = assert(os.getenv("RPC_PHOTO_DIRECTORY"))
    assert(os.ensureDirectory(directory))
    local _, me, inbox = Fixture()
    local session = {game=game, managed=true, id=1, count=1, players={me}, inbox=inbox, photos=Sender.new()}
    local sent = {}
    function session:action(data) sent[#sent+1] = data end
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    client.session = session
    client.editor:sync(session)
    client.world.environment = game.environment.preview(14.5, 7254)
    local camera, photo, scene = client.camera, client.photos, client.scene
    local old = scene.graphics
    local code = Options.pack(client.settings.values)
    local function draw(name)
        if not scene.still then client.actors:update(session.players, 1) end
        client:render(clock.now(), name and directory .. "/" .. name .. ".png")
    end
    local function act(name) photo:act(client, name) end
    local function click(name)
        local box = Layout.new()[name]
        local action = Layout.click(photo.mode,box.cx,box.cy)
        assert(action==name)
        act(action)
    end
    local function share()
        -- Saving the confirmation screen can take longer than the double-click guard.
        local before = clock.now()
        click("share")
        assert(photo.mode=="confirm" and #sent==0)
        click("post")
        assert(photo.mode=="confirm" and not session.photos.key and #sent==0, "double-click")
        assert(photo.armed >= before+0.4 and photo.armed <= clock.now()+0.4)
    end
    local function retry()
        while clock.now()<photo.armed do clock.sleep(5) end
        click("post")
    end
    local function confirm()
        share()
        retry()
        local data = pictures.attachment()
        assert(photo.mode=="review" and session.photos.data==data and #sent==1)
        assert(sent[1]==Wire.packet(session.photos.key, "start "..#data))
        return data
    end
    local function press(code, keys, wheel)
        local oldInput, focused = input, window.focused
        input = setmetatable({pressed=function(k) return k==code end, clicked=function() return false end,
                             down=function(k) return keys and keys[k] or false end, wheel=function() return wheel or 0 end},
                             {__index=input})
        window.focused = function() return true end
        local handled = photo:control(client, 1/60)
        input, window.focused = oldInput, focused
        return handled
    end
    local function expose(width)
        local untilTime = clock.now()+40
        local shot = photo.shot
        local time
        repeat
            draw()
            if shot.sampling then
                assert(not time or time == shot.time)
                time = shot.time
            end
            assert(clock.now()<untilTime)
        until not photo.shot
        if shot.sampling then
            local grid = (width == 7680 and 2 or 1) * shot.factor
            assert(shot.done == grid*grid and shot.done == shot.count)
            print("PASS spatial grid", width, shot.factor, shot.done)
        end
        while photo.pending do
            clock.sleep(5)
            photo:update(client)
            assert(clock.now()<untilTime)
        end
        local result = assert(photo.last,photo.toast)
        assert(result.share and result.w==width, result.path)
        assert(scene.graphics==old and not scene.hidden and not scene.still and not scene.photoCamera)
        assert(Options.pack(client.settings.values)==code)
        print("PASS PNG",result.w,result.h,result.path)
    end
    window.limit(0)
    window.resize(1280,800)
    me.x,me.z,me.yaw = 1303,-2402,0
    camera.pitch,camera.yaw,camera.zoom = 0.19,0,3.8
    for _=1,24 do draw() end
    local pw,ph = window.renderSize()
    photo:update(client)
    client.hud.device = "phone"
    assert(not press(key.f12) and not photo.shot)
    client.hud.device = nil
    assert(press(key.f12))
    expose(pw)
    assert(photo.last.h==ph and not photo.mode)
    assert(press(key.f6) and photo.mode=="review")
    assert(press(key.enter) and photo.mode=="finder")
    assert(press(string.byte("H")) and photo.hide)
    assert(press(string.byte("3")) and photo.size==3)
    draw()
    if window.photoTarget then
        assert(photo.factor==4 and press(string.byte("B")) and photo.factor==1)
        click("factor")
        assert(photo.factor==2 and press(string.byte("B")) and photo.factor==4)
    end
    local original = photo.camera
    for i=1,18 do
        assert(press(nil, {[string.byte("D")]=true, [key.up]=true, [string.byte("E")]=true}, i==1 and 2 or 0))
        draw()
    end
    assert(math.abs(photo.camera.roll-math.rad(14.4))<1e-6 and photo.camera.pitch < -0.07 and photo.camera.fov == old.fov-6)
    assert(math.abs(photo.camera.eye.x-camera.eye.x)>0.7)
    draw("neigung")
    assert(press(string.byte("X")) and photo.camera.roll==0)
    click("reset")
    draw()
    assert(photo.camera ~= original and math.abs(photo.camera.eye.x-camera.eye.x)<0.001)
    if window.photoTarget then
        assert(press(key.enter))
        draw("belichtung")
        assert(scene.still and pictures.busy() and pictures.attachment()=="")
        assert(press(key.escape) and not photo.mode)
        assert(not pictures.busy() and not scene.still and not scene.photoCamera and scene.graphics==old)
        assert(window.size()==1280)
        assert(press(key.f6) and photo.mode=="finder")
        draw()
        local admin = inbox.admin
        assert(photo.unrestricted and press(key.enter))
        draw()
        inbox.admin = nil
        photo:update(client)
        assert(not photo.mode and not pictures.busy() and not scene.still and scene.graphics==old)
        act("finder")
        draw()
        assert(not photo.unrestricted)
        local sim = client.sim
        client.sim = {}
        draw()
        assert(photo.unrestricted and not photo:shareable(session))
        client.sim, inbox.admin = sim, admin
    end
    for _=1,10 do
        assert(press(nil, {[string.byte("Q")]=true, [key.up]=true}))
        draw()
    end
    assert(math.abs(photo.camera.roll+math.rad(8))<1e-6)
    draw("sucher")
    local g = scene.graphics
    assert(g.range==5 and g.shadowSize==4096 and g.antialias==3 and g.grain==2048 and scene.hidden==me.id)
    assert(press(key.enter))
    expose(7680)
    assert(photo.mode=="review" and #sent==0)
    draw("vorschau")
    assert(photo.reviewed and photo:shareable(session))
    share()
    draw("freigabe")
    local admin = inbox.admin
    inbox.admin = nil
    retry()
    assert(#sent==0 and not session.photos.key)
    photo:update(client)
    assert(photo.mode=="review" and not photo:shareable(session))
    draw("privat")
    window.resize(560,420)
    inbox.admin = admin
    draw("klein")
    click("share")
    draw("klein-freigabe")
    click("back")
    assert(#sent==0 and photo.mode=="review")
    local approved = confirm()
    local copy = assert(io.open(directory .. "/bildkopie.jpg", "wb"))
    assert(copy:write(approved))
    assert(copy:close())
    session.photos:finish("sent")
    assert(not photo:shareable(session))
    sent = {}
    click("redo")
    act("hide")
    click(1)
    draw("klein-sucher")
    click("ultra")
    draw()
    assert(scene.graphics==old)
    click("shutter")
    expose(1920)
    assert(photo.last.h==1080 and #sent==0)
    draw()
    local plain = pictures.attachment()
    photo.darkroom:choose(7)
    assert(not photo.darkroom:settled())
    act("share")
    assert(photo.mode=="review", "shared before the filter was visible")
    while not photo.darkroom:settled() do
        clock.sleep(5)
        photo:update(client)
    end
    draw("klein-filter")
    local filtered = pictures.attachment()
    assert(filtered~="" and filtered~=plain)
    assert(filtered~=approved and confirm()==filtered, "another version was sent")
    session.photos:finish("sent")
    draw("gesendet")
    click("share")
    assert(not photo:shareable(session) and #sent==1 and photo.mode=="review")
    assert(press(key.escape))
    assert(not photo.mode and not scene.hidden and scene.graphics==old)
    assert(press(key.f6))
    draw()
    assert(scene.graphics==old)
    assert(press(string.byte("U")))
    draw()
    assert(scene.graphics~=old)
    session.closed=true
    photo:update(client)
    assert(not photo.mode and scene.graphics==old and not scene.hidden)
    client.session = {players={}}
    photo:update(client)
    assert(not photo.last)
    print("PASS photo mode | Ultra, 8K, hidden player, review, role, cancellation, single handoff")
end
