local Game = require("games.linden")
local Client = require("engine.client")
local Look = require("games.linden.character.look")
local Editor = require("games.linden.editor")
local Layout = require("games.linden.editor.layout")
local Voice = require("engine.voice")

local me = Game.spawn(1, "Frank")
local original = me.state.look
for i = 1, Game.capacity do
    local code = Look.default(i)
    assert(Look.encode(Look.decode(code)) == code)
end
for i, field in ipairs(Look.fields) do
    for v = 0, 9 do
        local code = original:sub(1, i - 1) .. v .. original:sub(i + 1)
        local valid = v >= 1 and v <= Look.limits[field]
        assert(Look.valid(code) == valid)
        assert(Game.action(nil, me, nil, "look:" .. code) == valid)
        if valid then assert(me.state.look == code) end
    end
end
me.state.look = original
for _, data in ipairs({"", original .. "1", "x" .. original:sub(2), original:sub(2), "../skin", "1\n" .. original}) do
    assert(not Game.action(nil, me, nil, "look:" .. data))
    assert(me.state.look == original)
end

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
    clicked = function() return event.click end,
    delta = function() return event.dx or 0, 0 end,
    wheel = function() return event.wheel or 0 end,
    position = function() return event.x or 0, event.y or 0 end,
}
local session = {id = 1, players = {me}, host = {flush = function() end}}
function session:action(action) sent[#sent + 1] = action end
function session:move(x, z, run) assert(x == 0 and z == 0 and not run) end
local config = {name = me.name}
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
    click(layout.rows[2], 0.85)
    assert(editor.draft.body == 2 and editor.draft.profile == 3 and me.state.look == original)
    local colors = layout.rows[4]
    step({x = colors.x + colors.radius + 3 + colors.gap * 5, y = colors.cy, click = true})
    assert(editor.draft.skin == 6)
    click(layout.tabs[2])
    local face = Layout.new(2)
    assert(editor.page == 2 and face.rows[5].y + face.rows[5].h <= face.footer)
    click(face.rows[1], 0.01)
    assert(editor.draft.shape == 1)
    step({x = width + 15, drag = true})
    assert(editor.draft.shape == 9)
    step({x = 30, y = 100, click = true})
    local yaw = editor.preview.player.yaw
    step({dx = 90, drag = true, wheel = -4})
    assert(editor.preview.player.yaw ~= yaw and editor.preview.zoom < 1)
    press(key.tab)
    assert(editor.page == 3 and editor.preview.zoom == 1)
    local style = Layout.new(3)
    click(style.rows[1], 0.01)
    assert(editor.draft.hair == Look.limits.hair)
    click(style.zoom, 0.25)
    assert(editor.preview.zoom == 1)
    click(style.rows[3], 0.9)
    assert(editor.draft.beard == 3)
    click(style.tabs[4])
    assert(editor.page == 4 and editor.preview.zoom == 0)
    local outfit = Layout.new(4)
    click(outfit.rows[3], 0.8)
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
    press(key.escape)
    assert(not editor.active and not client.quit and not next(stored) and #sent == 0)
end

press(string.byte("K"))
press(key.tab)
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
