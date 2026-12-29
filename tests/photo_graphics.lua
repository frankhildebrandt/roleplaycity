local Fixture = require("tests.admin.fixture")
local Sender = require("engine.photos.client")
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
        client.actors:update(session.players, 1)
        client:render(clock.now(), name and directory .. "/" .. name .. ".png")
    end
    local function act(name) photo:act(client, name) end
    local function click(name)
        local box = Layout.new()[name]
        act(assert(Layout.click(photo.mode,box.cx,box.cy)))
    end
    local function confirm()
        click("share")
        photo.armed=0
        click("post")
        assert(#sent==1 and sent[1]:match("start ") and session.photos.data==pictures.attachment())
        return session.photos.data
    end
    local function press(code)
        local oldInput, focused = input, window.focused
        input = setmetatable({pressed=function(k) return k==code end, clicked=function() return false end},
                             {__index=input})
        window.focused = function() return true end
        local handled = photo:control(client, 1/60)
        input, window.focused = oldInput, focused
        return handled
    end
    local function expose(width)
        local untilTime = clock.now()+40
        repeat draw() assert(clock.now()<untilTime) until not photo.shot
        while photo.pending do
            clock.sleep(5)
            photo:update(client)
            assert(clock.now()<untilTime)
        end
        local result = assert(photo.last,photo.toast)
        assert(result.share and result.w==width, result.path)
        assert(scene.graphics==old and not scene.hidden and Options.pack(client.settings.values)==code)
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
    draw("sucher")
    local g = scene.graphics
    assert(g.range==5 and g.shadowSize==4096 and g.antialias==3 and g.grain==2048 and scene.hidden==me.id)
    assert(press(key.enter))
    expose(7680)
    assert(photo.mode=="review" and #sent==0)
    draw("vorschau")
    assert(photo.reviewed and photo:shareable(session))
    click("share")
    assert(photo.mode=="confirm" and #sent==0)
    draw("freigabe")
    click("post")
    assert(#sent==0, "double-click")
    local admin = inbox.admin
    inbox.admin = nil
    photo.mode = "confirm"
    photo.armed = 0
    click("post")
    assert(#sent==0)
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
    assert(confirm()~=approved, "old picture sent after retake")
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
