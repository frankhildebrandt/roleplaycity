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
    client.hud.counter = {draw = function()
        local icon = require("games.linden.economy.ui.icons")
        overlay.rect(60, 80, 330, 170, 12, 0xff1b323a)
        icon("bandage", 140, 165, 110)
        icon("defi", 300, 165, 110)
    end}
    picture("symbole", 0.3, lying, nil, 10, true)
    client.hud.counter = nil
    inbox.findings, session.players[2], me.state.tend = nil, nil, nil
    print("PASS erste-hilfe")
end
