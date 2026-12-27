local Game = require("games.linden")
local Client = require("engine.client")
local Look = require("games.linden.character.look")
local Editor = require("games.linden.editor")
local Layout = require("games.linden.editor.layout")
local Voice = require("engine.voice")

local me = Game.spawn(1, "Frank")
local original = me.state.look
local previousInput, previousStorage, size, focused = input, storage, window.size, window.focused
local stored, sent = {}, {}
storage = {
    read = function(k) return stored[k] end,
    write = function(k, v) stored[k] = v return true end,
}
local width, height, focus = 1280, 800, true
window.size = function() return width, height end
window.focused = function() return focus end
local event = {}
input = {
    down = function(key) return event.key == key or key == 86 or key == 87 end,
    pressed = function(key) return event.key == key end,
    mouse = function() return event.drag end,
    clicked = function(button) return button == 0 and event.click or button == 1 and event.right end,
    delta = function() return event.dx or 0, 0 end,
    wheel = function() return event.wheel or 0 end,
    position = function() return event.x or 0, event.y or 0 end,
}
local session = {id = 1, players = {me}, host = {flush = function() end}}
function session:action(action) sent[#sent + 1] = action end
function session:move(x, z, run) assert(x == 0 and z == 0 and not run) end
local config = {name = me.name}
local oldKey = "linden-v1-4672616e6b"
stored[oldKey] = "1113121165566222"
local previous = Editor.new(config, {})
assert(previous.desired == Look.upgrade(stored[oldKey]) and previous.key ~= oldKey)
previous:open(me)
assert(previous.draft.body == 1 and previous.draft.hair == 1 and previous.draft.height == 5)
assert(previous.draft.eyeSize == 3 and previous.draft.brows == 1 and previous.draft.pants == 1)
previous:set("jaw", 7)
previous:save()
assert(Editor.new(config, {}).desired == previous.desired and stored[oldKey] == "1113121165566222")
stored[oldKey], stored[previous.key] = "1113121165566229", nil
assert(not Editor.new(config, {}).desired)
stored[oldKey] = nil
local editor = Editor.new(config, {})
local devices = require("tests.devices").new(7)
local client = setmetatable({
    style = require("games.linden.client"), game = Game, editor = editor, session = session,
    voice = Voice.new(devices), help = true,
}, Client)
client.dispatch = function(action) client:action(action) end

local function step(keys)
    event = keys
    client:control(1 / 60)
end
local function press(k) step({key = k}) end
local function click(area, ratio)
    step({x = area.x + area.w * (ratio or 0.5), y = area.cy, click = true})
end

for _, bounds in ipairs({{560, 420}, {640, 480}, {1280, 800}, {1920, 1080}}) do
    width, height = unpack(bounds)
    press(string.byte("K"))
    assert(editor.active and not client.help and not client.quit)
    local layout = Layout.new(1)
    click(layout.rows[1], 0.75)
    assert(editor.template == 2 and me.state.look == original)
    press(string.byte("Z"))
    assert(editor.template == 1 and Look.encode(editor.draft) == original)
    press(string.byte("Y"))
    assert(editor.template == 2)
    click(layout.rows[1], 0.10)
    assert(Look.encode(editor.draft) == original)
    click(layout.rows[2], 0.75)
    click(layout.rows[3], 0.85)
    assert(editor.draft.body == 2 and editor.draft.profile == 3 and me.state.look == original)
    local colors = layout.rows[5]
    step({x = colors.x + colors.radius + 3 + colors.gap * 5, y = colors.cy, click = true})
    assert(editor.draft.skin == 6)
    click(layout.tabs[2])
    click(Layout.new(2).rows[1], 0.99)
    assert(editor.draft.height == 9 and editor.preview.zoom == 0)
    click(layout.tabs[3])
    local face = Layout.new(3)
    assert(editor.page == 3 and face.rows[5].y + face.rows[5].h <= face.footer)
    local prior = Look.encode(editor.draft)
    click(face.rows[1], 0.01)
    assert(editor.draft.shape == 1)
    step({x = width + 15, drag = true})
    assert(editor.draft.shape == 9)
    click(face.undo)
    assert(Look.encode(editor.draft) == prior)
    click(face.redo)
    assert(editor.draft.shape == 9)
    step({x = face.rows[1].cx, y = face.rows[1].cy, right = true})
    assert(editor.draft.shape == 5)
    click(face.sections[3])
    local nose = Layout.new(3, 3)
    click(nose.rows[4], 0.99)
    assert(editor.section == 3 and editor.draft.bridge == 7)
    press(string.byte("R"))
    assert(editor.draft.bridge == 4)
    press(string.byte("Q"))
    assert(editor.section == 2)
    click(face.angles[2])
    assert(editor.preview.player.yaw == math.pi * 0.5)
    local before = Look.encode(editor.draft)
    click(face.angles[3])
    local visible = Look.decode(editor.preview:selection(editor.draft, true))
    assert(visible.glasses == 1 and visible.hair == 9 and visible.beard == 1)
    assert(editor.preview:selection(editor.draft, false) == before and Look.encode(editor.draft) == before)
    press(string.byte("F"))
    assert(not editor.preview.clear)
    local saved = Look.decode(before)
    click(face.random)
    local rolled = Look.encode(editor.draft)
    assert(rolled ~= before)
    click(face.undo)
    assert(Look.encode(editor.draft) == before)
    click(face.redo)
    assert(Look.encode(editor.draft) == rolled)
    for _, field in ipairs({"profile", "skin", "age", "body", "height", "build", "fitness", "hair",
                           "beard", "beardColor", "color", "outfit", "pants", "dye", "glasses"}) do
        assert(editor.draft[field] == saved[field], field)
    end
    step({x = 30, y = 100, click = true})
    local yaw = editor.preview.player.yaw
    step({dx = 90, drag = true, wheel = -4})
    assert(editor.preview.player.yaw ~= yaw and editor.preview.zoom < 1)
    press(key.tab)
    assert(editor.page == 4 and editor.preview.zoom == 1)
    press(string.byte("Z"))
    assert(editor.page == 3 and editor.section == 2 and Look.encode(editor.draft) == before)
    press(string.byte("Y"))
    assert(editor.page == 4 and Look.encode(editor.draft) == rolled)
    local style = Layout.new(4)
    editor:set("hair", 1)
    editor:set("beard", 2)
    click(style.rows[1], 0.01)
    assert(editor.draft.hair == Look.limits.hair)
    assert(#editor.history.future == 0)
    click(style.zoom, 0.25)
    assert(editor.preview.zoom == 1)
    click(style.rows[3], 0.9)
    assert(editor.draft.beard == 3)
    click(style.tabs[5])
    assert(editor.page == 5 and editor.preview.zoom == 0)
    local outfit = Layout.new(5)
    editor:set("glasses", 2)
    editor:set("outfit", 1)
    click(outfit.rows[4], 0.8)
    assert(editor.draft.glasses == 3 and editor.preview.zoom == 1)
    click(outfit.rows[1], 0.8)
    assert(editor.draft.outfit == 2 and editor.preview.zoom == 0)
    press(key.space)
    assert(editor.preview.zoom == 1)
    focus = false
    press(key.enter)
    assert(editor.active)
    focus = true
    click(style.random)
    assert(Look.valid(Look.encode(editor.draft)))
    click(layout.tabs[1])
    local previousDraft = Look.encode(editor.draft)
    click(layout.random)
    click(layout.undo)
    assert(Look.encode(editor.draft) == previousDraft)
    click(layout.rows[1], 0.75)
    click(layout.redo)
    assert(editor.template == 2 and #editor.history.future == 0)
    press(key.escape)
    assert(not editor.active and not client.quit and not next(stored) and #sent == 0)
end

press(string.byte("K"))
assert(#editor.history.past == 0)
press(key.tab)
press(key.tab)
editor:set("cheeks", 5)
press(key.down)
press(key.left)
assert(editor.draft.cheeks == 4)
local changed = Look.encode(editor.draft)
press(key.enter)
assert(stored[editor.key] == changed and sent[1] == "look:" .. changed and not editor.active)
assert(devices.stats.opens == 0 and not client.voice.mic)
editor:sync(session)
assert(#sent == 1)
editor.nextSend = 0
editor:sync(session)
assert(#sent == 2)
assert(Game.action(nil, me, nil, sent[2]))
editor.nextSend = 0
editor:sync(session)
assert(#sent == 2 and me.state.look == changed)

local reopened = Editor.new(config, {})
reopened:open(Game.spawn(2, me.name))
assert(Look.encode(reopened.draft) == changed)
assert(not Editor.new({name = "frank"}, {}).desired and not Editor.new({name = "Mira"}, {}).desired)
assert(not Editor.new({name = me.name, hidden = true}, {}).desired)
stored[editor.key] = "damaged"
assert(not Editor.new(config, {}).desired)
storage.write = function() return false end
press(string.byte("K"))
click(Layout.new(1).save)
assert(not editor.active and editor.message:find("fehlgeschlagen"))
press(string.byte("K"))
editor:sync({closed = true})
assert(not editor.active)
press(key.escape)
assert(client.quit)
input, storage, window.size, window.focused = previousInput, previousStorage, size, focused
