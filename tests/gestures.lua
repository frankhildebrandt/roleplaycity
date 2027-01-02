local Gestures = require("games.linden.gestures")
local Catalog = require("games.linden.gestures.catalog")
local Layout = require("games.linden.gestures.layout")
local previousInput, previousWindow = input, window
local width, height, event = 560, 420, {}
window = {
    size = function() return width, height end,
    focused = function() return not event.unfocused end,
}
input = {
    position = function() return event.x or 0, event.y or 0 end,
    clicked = function(button) return button == event.button end,
    pressed = function(code) return code == event.key end,
    repeated = function(code) return code == event.held end,
    wheel = function() return event.wheel or 0 end,
}

local player, menu, action = {state = {}}
menu = Gestures.new({}, function(name)
    assert(not menu.active and not action, "A choice must close the palette and dispatch exactly once")
    action = name
end)

local function step(keys, expected)
    event, action = keys, nil
    menu:input()
    assert(action == expected, tostring(action))
    if expected then assert(not menu.active) end
end

local function click(area, expected)
    step({x = area.cx, y = area.cy, button = 0}, expected)
end

local function command(i)
    if i < 13 then return "emote:" .. i end
    return i <= 21 and "walk:" .. (i - 15) or "seat:" .. (i - 21)
end

-- The three areas follow the twelve gestures.
local function paged(i) return i >= 13 and i <= 15 end

assert(#Catalog.emote == 12 and #Catalog.walk == 6)
assert(Catalog.area[1] == "Tanzen" and Catalog.area[2] == "Choreografie" and Catalog.area[3] == "Haltung" and #Catalog.area == 3)
assert( #require("games.linden.gestures.icons") == 12 + #Catalog.area)
assert(Catalog.emote[1] == "Winken" and Catalog.emote[12] == "Herz")
assert(#Catalog.seat == 3 and Catalog.seat[1] == "Automatisch" and Catalog.seat[3] == "Übereinander")
assert(Catalog.walk[1] == "Natürlich" and Catalog.walk[6] == "Wuchtig")
assert(menu.active == false)
menu:render()
step({key = key.enter})

-- Check the actual click target and wire ID of every cell in each aspect ratio.
for _, size in ipairs({{560, 420}, {640, 480}, {1240, 780}, {1920, 1080}, {560, 1000}, {1500, 420}}) do
    width, height = unpack(size)
    local l = Layout.new()
    assert(l.panel.x > 0 and l.panel.x + l.panel.w < width)
    assert(l.panel.y > 0 and l.panel.y + l.panel.h < height)
    assert(#l.items == 24)
    assert(math.abs(l.items[13].w - l.items[1].w) < 0.01)
    assert(l.items[13].y + l.items[13].h < l.headings.walk and l.headings.walk < l.items[16].y)
    for i, area in ipairs(l.items) do
        assert(area.w >= 120 and area.h >= 32)
        assert(Layout.itemAt(l, area.x, area.y) == i)
        assert(Layout.itemAt(l, area.x + area.w - 0.5, area.y + area.h - 0.5) == i)
        assert(not Layout.itemAt(l, area.x + area.w, area.cy))
        menu:open(player)
        assert(menu.active and menu.walk == 1 and menu.index == 1)
        click(area, not paged(i) and command(i) or nil)
        assert((menu.area ~= nil) == paged(i))
        assert(player.state.walk == nil)
    end
    menu:open(player)
    click(l.close)
    assert(not menu.active)
end

for i = 1, Layout.count do
    menu:open(player)
    for _ = 2, i do step({key = key.right}) end
    assert(menu.index == i)
    step({key = key.enter}, not paged(i) and command(i) or nil)
    assert((menu.area ~= nil) == paged(i))
    menu:close()
    menu:render()
end

-- Cross the buttons of the areas from each column.
for column = 1, 3 do
    menu:open(player)
    for _ = 2, column do step({key = key.right}) end
    for _ = 1, 4 do step({key = key.down}) end
    assert(menu.index == 12 + column)
    step({key = key.down})
    assert(menu.index == 15 + column)
    step({key = key.up})
    step({key = key.up})
    assert(menu.index == 9 + column)
end
local buttons = require("games.linden.gamepad.layouts")
assert(buttons.foot.rightshoulder == string.byte("J"))
menu:open(player)
for _ = 1, 4 do step({key = buttons.menu.dpdown}) end
step({key = buttons.menu.a})
assert(menu.area and menu.index == 13)
step({key = buttons.menu.b})
assert(menu.active and not menu.area and menu.index == 13, "The way back must lead to the button")
menu:close()

require("tests.gestures_area")(menu, step, click, function(w, h) width, height = w, h end)
require("tests.gestures_poses")(menu, step)
width, height = 560, 420

-- A newer snapshot can replace the dance while the old stop button still has focus.
local Game = require("games.linden")
local dancer = Game.spawn(1, "Mila")
local function send(name) return Game.action({}, dancer, {dancer}, name) end
assert(send("emote:13"))
menu:open({state = Game.state.decode(Game.state.encode(dancer.state))})
assert(menu.area and menu.area:runs(menu.area.item))
assert(send("wave"))
step({key = buttons.menu.a}, "dance:stop")
assert(not send(action) and dancer.state.emote == 1, "Late stop replaced a newer wave")
menu:open({state = {emote = 13, wave = 0.8}})
step({key = key.enter}, "dance:stop")
menu:open({state = {emote = 13, wave = 0.8}})
click(menu.area:layout().items[menu.area.item], "dance:stop")

-- Tab jumps to the server's saved style. Selection never writes to the player snapshot.
for id in ipairs(Catalog.walk) do
    player.state.walk = id
    menu:open(player)
    step({key = key.tab})
    assert(menu.index == 15 + id)
    step({key = key.enter}, "walk:" .. id)
    assert(player.state.walk == id)
end
-- The next press reaches the way of sitting, a third one returns to the gestures.
for id in ipairs(Catalog.seat) do
    player.state.legPose = id
    menu:open(player)
    step({key = key.tab})
    step({key = key.tab})
    assert(menu.index == 21 + id)
end
step({key = key.tab})
assert(menu.index == 1)
step({key = key.up})
assert(menu.index == 22)
step({key = key.down})
step({key = key.left})
assert(menu.index == 24)
step({key = key.right})
step({held = key.down})
step({key = key.space}, "emote:4")

-- Hover follows movement. A parked pointer cannot undo an arrow press.
width, height = 1240, 780
menu:open(player)
local area = Layout.new().items[11]
step({x = width / 2, y = height / 2})
assert(menu.index == 1)
step({x = area.cx, y = area.cy})
assert(menu.index == 11)
step({x = area.cx, y = area.cy, key = key.right})
step({x = area.cx, y = area.cy, key = key.enter}, "emote:12")
menu:open(player)
step({key = key.enter, unfocused = true})
step({button = 0, unfocused = true})
assert(menu.active)
step({key = string.byte("G")}, "emote:1")

for _, cancel in ipairs({{key = key.escape}, {key = string.byte("J")}, {button = 1}, {button = 0}}) do
    menu:open(player)
    step(cancel)
    assert(not menu.active)
end
menu:open(player)
width, height = 560, 420
click(Layout.new().items[20], "walk:5")
assert(player.state.walk == 6)
input, window = previousInput, previousWindow

require("tests.emote_clock")
require("tests.emote_motion")
require("tests.emote_transitions")
require("tests.dance")
require("tests.dance_pose")
