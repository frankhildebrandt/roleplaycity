local Places = require("games.linden.places")
local Map = require("games.linden.map")
local Layout = require("games.linden.map.layout")
local Atlas = require("games.linden.island.atlas")
local oldInput, oldOverlay, oldSize, oldFocused = input, overlay, window.size, window.focused
local event, sent, focused, width, height = {}, {}, true
window.size = function() return width, height end
window.focused = function() return focused end
input = {
    pressed = function(code) return event.key == code end,
    clicked = function(button) return event.button == button end,
    mouse = function() return event.drag end,
    position = function() return event.x or 0, event.y or 0 end,
    delta = function() return event.dx or 0, event.dy or 0 end,
    wheel = function() return event.wheel or 0 end,
}

local function noop() end
overlay = {rect = noop, triangle = noop, line = noop, circle = noop, clip = noop, unclip = noop}
local font, captions = {}, {}
function font:width(text, size) return #text:gsub("[\128-\191]", "") * size * 0.52 end
function font:draw(text, x, y, size)
    captions[text] = true
    assert(x >= -1 and x + self:width(text, size) <= width + 1 and y >= -1 and y + size <= height + 1, text)
end
local map = Map.new({body = font, bold = font, serif = font})
local spawn = Atlas.stops[1]
local player = {x = spawn.x, z = spawn.z, yaw = 0, state = {sitting = false}}
local function step(keys)
    event = keys
    map:control(1 / 60, player, function(action) sent[#sent + 1] = action end)
end
local function click(area) step({button = 0, x = area.cx, y = area.cy}) end

local function checkBridge(bridge, x, z)
    map:open(Atlas.targets.klint)
    map.cx, map.cz, map.zoom = x, z, 4
    captions = {}
    map:render(player, 0)
    assert(captions[bridge.name], "Missing bridge label " .. bridge.name)
end

for _, size in ipairs({{560, 420}, {640, 480}, {1280, 800}, {1920, 1080}}) do
    width, height = unpack(size)
    map:open(player)
    assert(map.active and map.group == 1 and map.index == 1)
    for group, items in ipairs(Layout.groups) do
        local layout = Layout.new(map, player)
        local rows = layout.rows
        assert(rows[1].index == 1 and rows[1].h >= 24 and rows[#rows].y + rows[#rows].h <= layout.footer)
        assert((layout.scroll ~= nil) == (not layout.page and #rows < #items))
        local count = 0
        for _, pin in ipairs(layout.pins) do
            if pin.group == group then
                step({button = 0, x = pin.x, y = pin.y})
                assert(map.active and map.group == group and map.index == pin.index)
                local visible = Layout.new(map, player).rows
                assert(visible[1].index <= pin.index and pin.index <= visible[#visible].index)
                map:render(player, 0)
                count = count + 1
            end
        end
        assert(count == (layout.page and Places.size or #items))
        click(layout.tabs[group])
        click(rows[1])
        step({key = key.up})
        assert(map.index == #items)
        local last = Layout.new(map, player).rows
        assert(last[#last].index == #items)
        click(last[1])
        assert(map.index == last[1].index)
        click(last[#last])
        assert(map.index == #items)
        step({wheel = -1, x = rows[1].cx, y = rows[1].cy})
        assert(map.index == #items)
        step({key = key.down})
        assert(map.index == 1)
        if layout.page then
            step({wheel = -1, x = rows[1].cx, y = rows[1].cy})
            assert(Layout.new(map, player).rows[1].index == 1 and map.index == 2)
            step({wheel = 1, x = rows[1].cx, y = rows[1].cy})
        elseif #rows < #items then
            step({wheel = -1, x = rows[1].cx, y = rows[1].cy})
            assert(Layout.new(map, player).rows[1].index == 2 and map.index == 2 and map.zoom == 1)
            step({wheel = 1, x = rows[1].cx, y = rows[1].cy})
            assert(Layout.new(map, player).rows[1].index == 1 and map.index == 1)
        end
        step({key = key.right})
    end
    local layout = Layout.new(map, player)
    step({wheel = 2, x = layout.stage / 2, y = layout.cy})
    assert(map.zoom > 1)
    step({button = 0, x = 1, y = 1})
    step({drag = true, dx = 40, dy = 20})
    assert(map.cx < 0)
    step({button = 1})
    assert(map.zoom == 1 and map.cx == 0)
    click(layout.tabs[2])
    assert(map.group == 2)
    player.state.sitting = true
    step({key = key.enter})
    click(layout.go)
    map:render(player, 0)
    assert(map.active and #sent == 0)
    player.state.sitting, focused = false, false
    step({key = key.enter})
    assert(map.active and #sent == 0)
    focused = true
    click(layout.go)
    step({key = key.enter})
    assert(not map.active and #sent == 1 and sent[1] == "travel:" .. Atlas.plots[1].id)
    map:open(player)
    step({key = key.down})
    step({key = key.enter})
    assert(not map.active and #sent == 2 and sent[2] == "travel:" .. Atlas.stops[2].id)
    for _, code in ipairs({key.tab, key.escape}) do
        map:open(player)
        step({key = code})
        assert(not map.active and #sent == 2)
    end
    map:open(player)
    step({key = key.left})
    assert(Layout.groups[map.group] == Atlas.klint.stops and map.zoom == 1)
    step({key = key.left})
    assert(Layout.groups[map.group] == Atlas.venues)
    step({key = key.up})
    local buildings = Layout.new(map, player)
    click(buildings.rows[#buildings.rows])
    click(buildings.go)
    assert(not map.active and #sent == 3 and sent[3] == "travel:" .. Atlas.venues[#Atlas.venues].id)
    map:open(player)
    click(layout.tabs[3])
    local roleplay = Layout.new(map, player)
    assert(roleplay.targets == Atlas.places)
    for _, pin in ipairs(roleplay.pins) do assert(pin.group == map.group) end
    for page = 1, #Places.sections do
        local group = Layout.new(map, player)
        assert(group.page and #group.rows == Places.size and #group.pins == Places.size)
        local first = Places.first(page)
        assert(map.index == first and group.rows[1].index == first)
        assert(group.rows[Places.size].index == first + Places.size - 1)
        for _, pin in ipairs(group.pins) do
            step({button = 0, x = pin.x, y = pin.y})
            assert(map.index == pin.index and Places.page(map.index) == page)
            map:render(player, 0)
        end
        click(group.next)
    end
    assert(map.index == 1)
    click(roleplay.prev)
    assert(map.index == Places.first(#Places.sections))
    step({key = string.byte("E")})
    assert(map.index == 1)
    step({key = string.byte("Q")})
    assert(map.index == Places.first(#Places.sections))
    step({key = key.up})
    assert(map.index == Places.first(#Places.sections) - 1)
    step({key = key.down})
    click(roleplay.next)
    assert(map.index == 1)
    click(roleplay.rows[1])
    click(roleplay.go)
    assert(not map.active and #sent == 4 and sent[4] == "travel:" .. Atlas.places[1].id)
    for index, target in ipairs(Atlas.places) do
        map:open(target)
        assert(Layout.groups[map.group] == Atlas.places and map.index == index)
        map:cancel()
    end
    for index, target in ipairs(Atlas.klint.stops) do
        map:open(target)
        local city = Layout.new(map, target)
        assert(city.klint and map.index == index and city.bounds == Atlas.klint.bounds)
        assert(#city.pins == #Atlas.klint.stops)
        for _, pin in ipairs(city.pins) do assert(pin.group == map.group) end
        assert(math.abs(city.px - city.stage / 2) < city.stage / 2 and city.py > 0 and city.py < city.bottom)
        map:cancel()
    end
    for _, bridge in ipairs(Atlas.klint.bridges) do checkBridge(bridge, bridge.x, bridge.z) end
    for _, link in ipairs(Atlas.klint.links) do
        checkBridge(link, (link.a.x+link.b.x)/2, (link.a.z+link.b.z)/2)
    end
    map:locate(Atlas.targets.klint, player)
    assert(map.pin and map.zoom == 3)
    map:render(player, 0)
    step({key = key.right})
    assert(not map.pin and map.group == 1 and map.zoom == 1 and map.cx == 0)
    step({key = key.left})
    step({key = key.enter})
    assert(not map.active and sent[5] == "travel:klint")
    sent = {}
end
input, overlay, window.size, window.focused = oldInput, oldOverlay, oldSize, oldFocused
