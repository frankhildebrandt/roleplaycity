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
    if i <= 12 then return "emote:" .. i end
    return i <= 18 and "walk:" .. (i - 12) or "seat:" .. (i - 18)
end

assert(#Catalog.emote == 12 and #Catalog.walk == 6)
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
    assert(#l.items == 21)
    for i, area in ipairs(l.items) do
        assert(area.w >= 120 and area.h >= 32)
        assert(Layout.itemAt(l, area.x, area.y) == i)
        assert(Layout.itemAt(l, area.x + area.w - 0.5, area.y + area.h - 0.5) == i)
        assert(not Layout.itemAt(l, area.x + area.w, area.cy))
        menu:open(player)
        assert(menu.active and menu.walk == 1 and menu.index == 1)
        click(area, command(i))
        assert(player.state.walk == nil)
    end
    menu:open(player)
    click(l.close)
    assert(not menu.active)
end

for i = 1, 21 do
    menu:open(player)
    for row = 1, math.floor((i - 1) / 3) do step({key = key.down}) end
    for column = 1, (i - 1) % 3 do step({key = key.right}) end
    step({key = key.enter}, command(i))
    menu:render()
end

-- Tab jumps to the server's saved style. Selection never writes to the player snapshot.
for id in ipairs(Catalog.walk) do
    player.state.walk = id
    menu:open(player)
    step({key = key.tab})
    assert(menu.index == 12 + id)
    step({key = key.enter}, "walk:" .. id)
    assert(player.state.walk == id)
end
-- The next press reaches the way of sitting, a third one returns to the gestures.
for id in ipairs(Catalog.seat) do
    player.state.legPose = id
    menu:open(player)
    step({key = key.tab})
    step({key = key.tab})
    assert(menu.index == 18 + id)
end
step({key = key.tab})
assert(menu.index == 1)
step({key = key.up})
assert(menu.index == 19)
step({key = key.down})
step({key = key.left})
assert(menu.index == 21)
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
click(Layout.new().items[17], "walk:5")
assert(player.state.walk == 6)
input, window = previousInput, previousWindow

require("tests.emote_clock")
require("tests.emote_motion")
require("tests.emote_transitions")
