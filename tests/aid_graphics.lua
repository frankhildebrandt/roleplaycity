local Actors = require("engine.client.actors")
local Scenes = require("tests.render_scenes")
local Templates = require("games.linden.editor.templates")
local folder = "build/erste-hilfe/"

-- check3d erste-hilfe. Pictures of both poses, the panel and the hints go to build/erste-hilfe.
return function(client, game)
    os.ensureDirectory(folder:sub(1, -2))
    Scenes.resize(900, 700)
    Scenes.start(client, game)
    for _, item in ipairs(Scenes.list) do
        if item.name == "kai-mittag" then Scenes.enter(client, game, item) end
    end
    local session, me = client.session, client.session.players[1]
    local present, viewpoint = client.hud.present, client.style.viewpoint
    local ahead = {x = -math.sin(me.yaw), z = -math.cos(me.yaw)}
    local look = {Templates.codes[5], Templates.codes[2]}
    local function picture(name, view, patient, tend, frames, hud)
        client.hud.present = hud and present or function() end
        client.style.viewpoint = hud and viewpoint or nil
        local other = game.spawn(2, "Emil")
        other.x, other.z, other.yaw = me.x + 0.85 * ahead.x, me.z + 0.85 * ahead.z, me.yaw + (patient.turn or math.pi)
        other.created, other.speed = true, 0
        for key, value in pairs(patient.state) do other.state[key] = value end
        other.state.look = look[3 - (patient.body or 1)]
        me.state.look, me.state.tend = look[patient.body or 1], nil
        session.players[2] = other
        client.actors = Actors.new(client.style.snap)
        client.scene.avatars = {}
        client.camera.yaw, client.camera.pitch, client.camera.zoom = view - me.yaw, 0.16, 2.5
        for i = 0, 29 + frames do
            if i == 30 then me.state.tend = tend end
            client.actors:update(session.players, 1 / 60)
            client:render(100 + i / 60, i == 29 + frames and folder .. name .. ".png" or nil)
        end
    end
    local lying = {state = {ragdoll = true}, turn = math.pi / 2}
    for body = 1, 2 do
        lying.body = body
        picture("knien-seite-" .. body, 1.75, lying, 1, 60)
        picture("knien-vorn-" .. body, 2.6, lying, 1, 60)
        picture("stehend-" .. body, 1.75, {body = body, state = {influence = 6}}, 2, 60)
    end
    lying.body = 1
    picture("knien-weg", 1.75, lying, 1, 16)
    local inbox = session.inbox
    inbox:receive("aid begin bandage 6")
    inbox.aid.from = clock.now() - 3
    picture("fortschritt", 1.75, lying, 1, 60, true)
    inbox:receive("aid done look")
    picture("hinweis", 0.3, lying, nil, 30, true)
    inbox:receive("aid patient 2 0 3 1 0 1 wound 2 1 0 stanch:ok,bandage:item,defi:ok,treat:ward")
    client.hud.device, client.hud.app = "aid", "aid"
    client.hud.counter = require("games.linden.aid.panel").open(client.hud, inbox.findings)
    picture("untersuchung", 0.3, lying, nil, 10, true)
    client.hud:dismiss(true)
    inbox:receive("aid patient 2 1 3 0 0 1 - 1 1 0 bandage:item,treat:ward,relief:ok,seeruh:ok,windstille:ok,tiefblau:ok,germs:ok")
    client.hud.device, client.hud.app = "aid", "aid"
    client.hud.counter = require("games.linden.aid.panel").open(client.hud, inbox.findings)
    picture("rezeptzeile", 0.3, {state = {influence = 6}}, nil, 10, true)
    client.hud.counter.main, client.hud.counter.rows = {}, client.hud.counter.rows[3].list
    client.hud.counter.row = 2
    picture("rezepte", 0.3, {state = {influence = 6}}, nil, 10, true)
    client.hud:dismiss(true)
    client.hud.counter = {draw = function()
        local icon = require("games.linden.economy.ui.icons")
        overlay.rect(60, 80, 330, 170, 12, 0xff1b323a)
        icon("bandage", 140, 165, 110)
        icon("defi", 300, 165, 110)
        overlay.rect(60, 270, 650, 170, 12, 0xff1b323a)
        for i, id in ipairs({"tablets", "antibiotic", "seeruh", "windstille", "tiefblau",
            "painscript", "germscript", "seeruhscript", "windstillescript", "tiefblauscript"}) do
            icon(id, 120 + 118*((i-1)%5), 315 + 90*math.floor((i-1)/5), 80)
        end
    end}
    picture("symbole", 0.3, lying, nil, 10, true)
    client.hud.counter = nil
    -- At the locked door of a pharmacy the hint names the way to the hatch.
    local Night = require("games.linden.doors.night")
    require("games.linden.jobs.locks").prepare(client.world)
    local shop, x, z, yaw = Night[1], me.x, me.z, me.yaw
    local away = math.sqrt((shop.doors[1].x - shop.inner.x)^2 + (shop.doors[1].z - shop.inner.z)^2)
    me.x = shop.doors[1].x + 1.4*(shop.doors[1].x - shop.inner.x)/away
    me.z = shop.doors[1].z + 1.4*(shop.doors[1].z - shop.inner.z)/away
    me.yaw = math.atan2(me.x - shop.inner.x, me.z - shop.inner.z)
    client.world.environment = game.environment.preview(23)
    Night.step(client.world, function() return true end)
    inbox.findings = nil
    ahead = {x = -math.sin(me.yaw), z = -math.cos(me.yaw)}
    local focused = window.focused
    window.focused = function() return true end
    client.hud.counter = {draw = function()
        assert(require("games.linden.doors.prompt")({me = me, inbox = inbox, world = client.world}, client.hud.fonts))
    end}
    picture("nachts", 0, {state = {}, turn = 0}, nil, 30, true)
    window.focused, client.hud.counter = focused, nil
    -- One customer at the hatch, the other one waits out of sight.
    me.x, me.z, me.yaw = shop.hatch.x + 0.75, shop.hatch.z - 0.1, math.pi/2
    ahead = {x = 40, z = 0}
    picture("klappe", 0.75, {state = {}, turn = 0}, nil, 30)
    me.x, me.z, me.yaw = x, z, yaw
    inbox.findings, session.players[2], me.state.tend = nil, nil, nil
    print("PASS erste-hilfe")
end
