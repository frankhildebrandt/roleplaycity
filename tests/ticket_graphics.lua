local Fixture = require("tests.admin.fixture")
local Layout = require("games.linden.tickets.panel").layout
local Tickets = require("games.linden.tickets")
local Wire = require("engine.photos.wire")

-- check3d tickets. The window behind F9 with the real picture of the scene, in an isolated client without a network.
return function(client, game)
    local directory = os.getenv("RPC_TICKET_DIRECTORY") or "build/tickets"
    assert(os.ensureDirectory(directory))
    local f, me, inbox = Fixture()
    local friend = f:join(2, "Nora")
    local session = {game = game, managed = true, id = 1, count = 2, players = {me, friend}, inbox = inbox, tickets = Tickets.sender()}
    local sent = {}
    function session:action(data) sent[#sent + 1] = data end
    session.host = {flush = function() end}
    function session:move() end
    session.profile = game.characters.parse(game.characters.packet(me, "ready"))
    client.session = session
    client.editor:sync(session)
    client.world.environment = game.environment.preview(14.5, 7254)
    client.camera.pitch, client.camera.yaw, client.camera.zoom = 0.19, 0, 3.8
    me.x, me.z, me.yaw = 1303, -2402, 0
    friend.x, friend.z, friend.yaw = 1304.6, -2403.4, 2.4
    window.limit(0)

    local function draw(name)
        client.actors:update(session.players, 1)
        client:render(clock.now(), name and directory .. "/" .. name .. ".png")
    end
    -- One frame with a key, a click or typed text.
    local function act(code, text, spot)
        local old, focused, letters = input, window.focused, {(text or ""):byte(1, -1)}
        input = setmetatable({
            pressed = function(k) return k == code end, repeated = function() return false end,
            clicked = function() return spot ~= nil end, command = function() return false end,
            position = function() return spot and spot.cx or 0, spot and spot.cy or 0 end,
            codepoint = function() return table.remove(letters, 1) or 0 end,
        }, {__index = old})
        window.focused = function() return true end
        local taken = client.tickets:control(client)
        input, window.focused = old, focused
        draw()
        return taken
    end
    local function answer(text) session.tickets:receive(text, clock.now()) end
    local function develop()
        local limit = clock.now() + 20
        repeat
            clock.sleep(5)
            draw()
        until not pictures.snapshotResult() or clock.now() > limit
        local _, picture = pictures.snapshotResult()
        assert(picture:sub(1, 2) == "\255\216" and #picture <= Wire.limit, "No picture")
        return picture
    end

    window.resize(1280, 800)
    for _ = 1, 24 do draw() end
    assert(not act(nil) and act(key.f9) and sent[1] == "ticket open" and client.tickets.mode)
    draw("warten")
    act(key.enter)
    assert(#sent == 1, "Nothing leaves before the server has seen the scene")
    answer("open")
    local picture = develop()
    local copy = assert(io.open(directory .. "/versendetes-bild.jpg", "wb"))
    assert(copy:write(picture) and copy:close())
    draw("fenster-leer")
    act(nil, "Ich stecke hinter dem Zaun fest und komme nicht mehr heraus.")
    draw("fenster")
    window.resize(560, 420)
    draw()
    draw("fenster-klein")
    window.resize(1280, 800)
    draw()

    -- Sending closes the window at once and the game goes on. A failed ticket goes out again by itself.
    act(nil, nil, Layout().send)
    assert(not client.tickets.mode and sent[2]:find("^ticket text Ich stecke") and sent[3] == "ticket 1 start " .. #picture)
    answer("1 ack 0")
    draw("unterwegs")
    answer("1 offline")
    assert(not act(nil))
    draw("fehlgeschlagen")
    assert(not act(key.f9) and #sent == 3)
    client.tickets.retry = clock.now()
    act(nil)
    assert(sent[4] == sent[2] and sent[5] == "ticket 2 start " .. #picture)
    answer("2 ack 0")
    answer("2 posting")
    draw("zustellung")
    answer("2 sent")
    act(nil)
    draw("angekommen")
    client.tickets.noteEnds = 0
    act(nil)
    act(key.f9)
    answer("open")
    develop()
    act(key.enter)
    answer("3 ack 0")
    answer("3 posting")
    answer("3 kept")
    act(nil)
    draw("aufbewahrt")
    act(key.f9)
    assert(sent[#sent] == "ticket free" and not client.tickets.mode)
    answer("free done")
    act(nil)
    draw("freigestellt")
    assert(not client.tickets.field and pictures.drawSnapshot(0, 0, 1, 1) == false)

    -- Too soon, and unconscious on the ground.
    act(key.f9)
    answer("wait 75")
    draw("zu-frueh")
    act(key.escape)
    assert(not client.tickets.mode and sent[#sent] == "ticket drop")
    me.state.ragdoll = true
    inbox.paused = clock.now() + 90
    for _ = 1, 20 do draw() end
    local ok, trace = pcall(act, key.f9)
    assert(ok, trace)
    answer("open")
    develop()
    draw("bewusstlos")
    print("PASS tickets", directory)
end
