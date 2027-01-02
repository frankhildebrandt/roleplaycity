local Collector = require("tests.fuzz.collector")
local Crowd = require("tests.fuzz.crowd")
local EditorLayout = require("games.linden.editor.layout")
local GestureLayout = require("games.linden.gestures.layout")
local PhotoLayout = require("games.linden.photos.layout")
local Restart = require("games.linden.restart")
local Screen = require("tests.fuzz.screen")

local texts = {
    [300] = "Update in 5 Minuten, der Server startet kurz neu", [240.1] = "Update in 5 Minuten, der Server startet kurz neu",
    [61] = "Update in 2 Minuten, der Server startet kurz neu", [60] = "Update in 60 Sekunden, der Server startet kurz neu",
    [0.4] = "Update in 1 Sekunde, der Server startet kurz neu", [0] = "Update, der Server startet jetzt neu",
    [-9] = "Update, der Server startet jetzt neu",
}
for left, text in pairs(texts) do assert(Restart.text(left) == text, Restart.text(left)) end
assert(Restart.text(200, true) == "Update in 4 Minuten" and Restart.text(0, true) == "Neustart jetzt")

local crowd = Crowd.new(Collector.new(2))
local screen = Screen.new(crowd)
local client = screen.client
local session, log = client.session, {}
local pill, sentence

-- Remember the last box and the last words of each frame.
function overlay.rect(x, y, w, h) pill = {x = x, y = y, w = w, h = h} end
function client.fonts.bold.draw(_, text) sentence = text end
local draw = Restart.draw
function Restart.draw(...)
    log[#log + 1] = "notice"
    pill, sentence = nil, nil
    draw(...)
    log.pill, log.text = pill, sentence
end

local function frame(event)
    log = {}
    screen:step(event)
end

-- The notice stands inside the window and leaves these areas free.
local function visible(name, areas)
    frame()
    local p = assert(log.pill, name .. " shows no notice")
    assert(log.text:find("^Update in 2 Minuten"), name)
    assert(p.x >= 0 and p.y >= 0 and p.x + p.w <= screen.width and p.y + p.h <= screen.height, name .. " cuts the notice off")
    for id, r in pairs(areas or {}) do
        local apart = r.x >= p.x + p.w or p.x >= r.x + r.w or r.y >= p.y + p.h or p.y >= r.y + r.h
        assert(apart, ("%s: the notice covers %s"):format(name, id))
    end
end

frame()
assert(not log.pill, "No notice without a plan")

for _, size in ipairs({{1280, 800}, {890, 620}, {889, 619}, {560, 420}}) do
    screen.width, screen.height = unpack(size)
    session.restartAt = clock.now() + 100
    visible("game")
    frame({key = key.escape})
    visible("pause")
    client.pause:close()
    for _, app in ipairs({"phone", "tablet", "map"}) do
        client:action(app)
        visible(app)
        client.hud:dismiss()
    end
    client:action("settings")
    visible("settings")
    client.settings:cancel()
    client:action("gestures")
    visible("gestures", {GestureLayout.new().close})
    client.gestures:close()
    client.editor:prepare(crowd.players[1].state.look)
    local l = EditorLayout.new(1, 1)
    visible("editor", {undo = l.undo, redo = l.redo, random = l.random, zoom = l.zoom})
    client.editor:finish()
    client:action("sheet")
    visible("sheet", {undo = l.undo, redo = l.redo, zoom = l.zoom})
    client:action("pockets")
    l = client.editor.inventory:layout()
    visible("pockets", {l.switch, l.close, unpack(l.tabs)})
    client.editor:finish()
    for _, mode in ipairs({"finder", "review"}) do
        client.photos = {mode = mode}
        for _, method in ipairs({"update", "prepare", "render", "notice", "finish"}) do client.photos[method] = function() end end
        client.photos.control = function() return true end
        client.photos.expose = function() log[#log + 1] = "expose" end
        l = PhotoLayout.new()
        visible(mode, mode == "finder" and {l.title, l.close, l.last, l.factor, l.reset, l.lens, l.finder} or {l.title, l.close, l.review})
        assert(log[1] == "expose" and log[2] == "notice", "The notice must come after the picture was taken")
    end
    client.photos = nil
    session.inbox.paused = clock.now() + 50
    visible("unconscious")
    session.inbox.paused = nil
end

-- No input closes it, only the server takes it back.
for _, code in ipairs({key.escape, key.escape, key.enter, key.space}) do frame({key = code}) end
frame({x = 20, y = 15})
assert(log.pill)
session.closed = true
frame()
assert(not log.pill, "A closed connection needs no notice")
