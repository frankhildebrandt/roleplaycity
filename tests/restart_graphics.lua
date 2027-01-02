-- check3d neustart [klein]. The notice of a planned restart on every screen, in the normal or in the smallest window.
-- The pictures go to build/neustart, the two photographs without the notice to RPC_PHOTO_DIRECTORY.
local Riders = require("games.linden.vehicles.riders")
local test = require("tests.device_client")
local client, me = test.client, test.me
local rack = require("games.linden.diving.stations")[1]
local session, inbox, photo = client.session, client.session.inbox, client.photos
local directory, size = "build/neustart/", ""
assert(os.ensureDirectory(directory))
client.editor.profile = {created = true, name = "Jonte Petersen", age = 29, code = me.state.look}
session.profile = client.editor.profile

local function shot(name, left, options)
    session.restartAt = clock.now() + left
    test.step(options, "neustart/" .. size .. name)
end

local function press(code) test.step({key = type(code) == "string" and code:byte() or code}) end

local function device(app)
    client:action(app)
    shot(app, 200)
    client.hud:dismiss()
end

local function photograph()
    client:action("photo")
    photo.size = 1
    test.step()
    shot("foto-sucher", 130)
    photo.ultra = false
    photo:act(client, "shutter")
    for _ = 1, 400 do
        test.step()
        if not photo.pending and not photo.shot then break end
        clock.sleep(10)
    end
    assert(photo.mode == "review" and photo.last, "The picture was not saved")
    print("PHOTO", photo.last.path)
    for _ = 1, 3 do test.step() end
    shot("foto-vorschau", 130)
    photo:act(client, "close")
    for _ = 1, 3 do test.step() end
    photo:act(client, "quick")
    while photo.shot or photo.pending do test.step() end
    print("PHOTO", photo.last.path)
end

local function tour()
    for _ = 1, 60 do test.step() end
    shot("spiel", 299)
    shot("spiel-sekunden", 42)
    shot("spiel-jetzt", -2)
    inbox.conditions = {hunger = 2, thirst = 1}
    shot("spiel-hunger", 240)
    inbox.conditions = nil
    inbox.admin = {debug = true, mode = "off", version = "Test"}
    shot("diagnose", 240)
    inbox.admin = nil
    local x, z = me.x, me.z
    me.x, me.z = rack.x, rack.z
    for _ = 1, 20 do test.step() end
    shot("tauchverleih", 240)
    me.x, me.z = x, z
    for _ = 1, 20 do test.step() end
    for _, app in ipairs({"phone", "tablet", "map", "help"}) do device(app) end
    client:action("gestures")
    shot("gesten", 200)
    client.gestures:close()
    client:action("settings")
    shot("einstellungen", 200)
    client.settings:cancel()
    press(key.escape)
    for _ = 1, 90 do test.step() end
    shot("pause", 170)
    client.pause:close()
    for _ = 1, 90 do test.step() end
    client.editor:prepare(me.state.look)
    shot("editor", 180)
    client.editor:finish()
    client:action("sheet")
    shot("kleidung", 180)
    client.editor:finish()
    client.editor.economy = true
    client:action("pockets")
    for _ = 1, 3 do test.step() end
    shot("taschen", 180)
    client.editor:finish()
    client.editor:prepare(me.state.look)
    client.editor.form = require("games.linden.editor.terms").new(client.editor)
    shot("regeln", 180)
    client.editor:finish()
    client.editor.form = nil
    inbox.garage.role = "local"
    local car, stand = client.world.vehicles.list[1], {me.x, me.z}
    Riders.board(car, me, 1)
    client.hud:tune(car, inbox)
    for _ = 1, 3 do test.step() end
    assert(client.hud.preview, "The workshop did not open")
    shot("werkstatt", 180)
    client.hud:dismiss()
    Riders.leave(car, me)
    me.x, me.z = unpack(stand)
    photograph()
    inbox.paused = clock.now() + 100
    shot("bewusstlos", 120)
    inbox.paused = nil
    test.step()
end

if arg[3] == "klein" then
    window.minimum(200, 150)
    window.resize(560, 420)
    size = "klein-"
end
tour()
print("PASS neustart")
