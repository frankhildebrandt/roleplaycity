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
local spawn, lindenholm, klint = Atlas.stops[1], Atlas.islands[1], Atlas.islands[2]
local player = {x = spawn.x, z = spawn.z, yaw = 0, state = {sitting = false}}
local function step(keys, visitor)
    event = keys
    map:control(1 / 60, visitor or player, function(action) sent[#sent + 1] = action end)
end
local function click(area, visitor) step({button = 0, x = area.cx, y = area.cy}, visitor) end

local function checkBridge(bridge, x, z)
    map:open(Atlas.targets.klint)
    map.cx, map.cz, map.zoom = x, z, 4
    captions = {}
    map:render(player, 0)
    assert(captions[bridge.name], "Missing bridge label " .. bridge.name)
end

-- Visit every category of one island by mouse, keyboard and wheel.
local function browse(island, visitor)
    map:open(visitor)
    assert(map.active and map.island == island)
    click(Layout.new(map, visitor).tabs[1], visitor)
    for group, category in ipairs(island.groups) do
        local items = category.targets
        local layout = Layout.new(map, visitor)
        local rows = layout.rows
        assert(#layout.tabs == #island.groups and layout.targets == items)
        assert(rows[1].index == 1 and rows[1].h >= 24 and rows[#rows].y + rows[#rows].h <= layout.footer)
        assert((layout.scroll ~= nil) == (#rows < #items))
        local count = 0
        for _, pin in ipairs(layout.pins) do
            if pin.group == group then
                step({button = 0, x = pin.x, y = pin.y}, visitor)
                assert(map.active and map.group == group and map.index == pin.index)
                local visible = Layout.new(map, visitor).rows
                assert(visible[1].index <= pin.index and pin.index <= visible[#visible].index)
                map:render(visitor, 0)
                count = count + 1
            end
        end
        assert(count == #items, category.name .. " " .. count)
        click(layout.tabs[group], visitor)
        click(rows[1], visitor)
        step({key = key.up}, visitor)
        assert(map.index == #items)
        local last = Layout.new(map, visitor).rows
        assert(last[#last].index == #items)
        click(last[1], visitor)
        assert(map.index == last[1].index)
        click(last[#last], visitor)
        assert(map.index == #items)
        step({wheel = -1, x = rows[1].cx, y = rows[1].cy}, visitor)
        assert(map.index == #items)
        step({key = key.down}, visitor)
        assert(map.index == 1)
        if #rows < #items then
            step({wheel = -1, x = rows[1].cx, y = rows[1].cy}, visitor)
            assert(Layout.new(map, visitor).rows[1].index == 2 and map.index == 2 and map.zoom == 1)
            step({wheel = 1, x = rows[1].cx, y = rows[1].cy}, visitor)
            assert(Layout.new(map, visitor).rows[1].index == 1 and map.index == 1)
        end
        step({key = key.right}, visitor)
    end
    assert(map.group == 1)
    for _, category in ipairs(island.groups) do
        for _, target in ipairs(category.targets) do
            map:open(target)
            local layout = Layout.new(map, target)
            assert(map.island == island and map:target() == target and layout.bounds == island.bounds)
            assert(math.abs(layout.px - layout.stage / 2) < layout.stage / 2)
            assert(layout.py > 0 and layout.py < layout.bottom)
        end
    end
    map:cancel()
end

-- The other island stays visible, but its destinations wait behind the ferry.
local function separate(home, away, shortcut)
    local visitor = {x = home.port.x, z = home.port.z, yaw = 0, state = {}}
    local before = #sent
    local function blocked()
        captions = {}
        map:render(visitor, 0)
        assert(map.island == away and captions["Erst zur Fähre · " .. home.port.name])
        click(Layout.new(map, visitor).go, visitor)
        step({key = key.enter}, visitor)
        assert(map.active and #sent == before)
    end
    map:open(visitor)
    step({key = string.byte(shortcut)}, visitor)
    blocked()
    map:open(visitor)
    for i, area in ipairs(Layout.new(map, visitor).islands) do
        if Atlas.islands[i] == away then click(area, visitor) end
    end
    blocked()
    map:locate(away.port, visitor)
    assert(map.pin)
    blocked()
    map:cancel()
end

for _, size in ipairs({{560, 420}, {640, 480}, {1280, 800}, {1920, 1080}}) do
    width, height = unpack(size)
    for _, island in ipairs(Atlas.islands) do
        browse(island, {x = island.port.x, z = island.port.z, yaw = 0, state = {}})
    end
    separate(lindenholm, klint, "E")
    separate(klint, lindenholm, "Q")
    map:open(player)
    assert(map.active and map.group == 1 and map.index == 1)
    local layout = Layout.new(map, player)
    step({wheel = 2, x = layout.stage / 2, y = layout.cy})
    assert(map.zoom > 1)
    step({button = 0, x = 1, y = 1})
    step({drag = true, dx = 40, dy = 20})
    assert(map.cx < 0)
    step({button = 1})
    assert(map.zoom == 1 and map.cx == 0)
    click(layout.tabs[3])
    assert(map.group == 3)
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
    for _, code in ipairs({string.byte("M"), key.escape}) do
        map:open(player)
        step({key = code})
        assert(not map.active and #sent == 2)
    end
    map:open(player)
    step({key = key.left})
    assert(lindenholm.groups[map.group].name == "Unterhaltung" and map.zoom == 1)
    click(Layout.new(map, player).go)
    assert(not map.active and #sent == 3 and sent[3] == "travel:" .. lindenholm.groups[5].targets[1].id)
    for _, bridge in ipairs(Atlas.klint.bridges) do checkBridge(bridge, bridge.x, bridge.z) end
    for _, link in ipairs(Atlas.klint.links) do
        checkBridge(link, (link.a.x+link.b.x)/2, (link.a.z+link.b.z)/2)
    end
    map:locate(Atlas.targets.klint, player)
    assert(map.pin and map.zoom == 3 and map.island == klint)
    map:render(player, 0)
    step({key = string.byte("Q")})
    assert(not map.pin and map.island == lindenholm and map.group == 1 and map.zoom == 1 and map.cx == 0)
    step({key = key.enter})
    assert(not map.active and sent[4] == "travel:kai")
    player.roaming = true
    map:open(player)
    step({key = string.byte("E")})
    step({key = key.enter})
    assert(not map.active and sent[5] == "travel:klint")
    player.roaming = nil
    sent = {}
end
input, overlay, window.size, window.focused = oldInput, oldOverlay, oldSize, oldFocused
