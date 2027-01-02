local Area = require("games.linden.gestures.area")
local Layout = require("games.linden.gestures.area.layout")
local Palette = require("games.linden.gestures.layout")
local Dances = require("games.linden.gestures.dances")
local scrolling = require("tests.gestures_scroll")

-- As many groups and entries as fit without scrolling.
local function sample()
    local page = {label = "Probe", note = "Hinweis", stop = "probe:stop", leave = "Beenden", groups = {}}
    for i = 1, Layout.rows do
        page.groups[i] = {label = "Gruppe " .. i}
        for k = 1, i == 1 and Layout.entries or 3 do
            page.groups[i][k] = {label = "Eintrag " .. k, action = ("probe:%d:%d"):format(i, k)}
        end
    end
    page.current = function(me) return me.group, me.item end
    page.refuse = function(me, group) return me.refused == group and "Geht hier nicht" or nil end
    return page
end

return function(menu, step, click, resize)
    local page = sample()
    local function open(me)
        menu:open({state = {}})
        me.state = {}
        menu.me, menu.index = me, 13
        menu.area = Area.open(menu, page)
        return menu.area
    end

    -- Every cell stays inside the panel of the palette and sends its own request, in small and in large windows.
    for _, size in ipairs({{560, 420}, {640, 480}, {1240, 780}, {1920, 1080}, {560, 1000}, {1500, 420}}) do
        resize(unpack(size))
        for i, group in ipairs(page.groups) do
            for k, item in ipairs(group) do
                local area = open({})
                click(area:layout().groups[i])
                assert(menu.area == area and area.group == i and not area.entries)
                local l, r = area:layout(), area:layout().items[k]
                assert(r.h >= 28 and r.x > l.groups[i].x + l.groups[i].w and r.x + r.w <= l.panel.x + l.panel.w - l.pad)
                assert(l.card.h >= 50 and l.card.y + l.card.h <= l.footer)
                click(r, item.action)
            end
        end
        open({})
        click(menu.area:layout().back)
        assert(menu.active and not menu.area and menu.index == 13)
        open({})
        click(menu.area:layout().close)
        assert(not menu.active)
    end

    -- Keyboard and D-pad share the codes. Left and right change between the groups and their entries.
    local area = open({})
    step({key = key.down})
    step({key = key.down})
    assert(area.group == 3 and not area.entries)
    step({key = key.right})
    step({held = key.down})
    assert(area.entries and area.item == 2)
    step({key = key.up})
    step({key = key.up})
    assert(area.item == 3)
    step({key = key.left})
    step({key = key.up})
    assert(area.group == 2 and area.item == 1)
    step({key = key.enter})
    step({key = key.enter}, "probe:2:1")
    area = open({})
    step({key = key.up})
    assert(area.group == #page.groups)
    step({key = key.tab})
    assert(area.group == 1)

    -- Moving across the groups with the mouse must not open them.
    resize(1240, 780)
    area = open({})
    step({x = 1, y = 1})
    local l = area:layout()
    step({x = l.groups[4].cx, y = l.groups[4].cy})
    assert(area.group == 1)
    step({x = l.items[3].cx, y = l.items[3].cy})
    assert(area.entries and area.item == 3)
    step({x = l.items[3].cx, y = l.items[3].cy, key = key.space}, "probe:1:3")

    -- Start with the running entry in focus. It stops, its neighbour takes over directly.
    area = open({group = 2, item = 2})
    assert(area.group == 2 and area.item == 2 and area:runs(2))
    step({key = key.enter}, "probe:stop")
    open({group = 2, item = 2})
    step({key = key.down})
    step({key = key.enter}, "probe:2:3")

    -- A refusal keeps the page open and never reaches the server. Whatever runs there can still be stopped.
    area = open({refused = 1})
    step({key = key.enter})
    step({key = key.enter})
    assert(menu.area == area and area:refused() == "Geht hier nicht")
    click(area:layout().items[2])
    assert(menu.area == area)
    open({refused = 1, group = 1, item = 1})
    step({key = key.enter}, "probe:stop")
    for _, back in ipairs({{key = key.escape}, {button = 1}}) do
        open({})
        step(back)
        assert(menu.active and not menu.area)
    end
    open({})
    step({key = string.byte("J")})
    assert(not menu.active)

    scrolling(menu, step, click, resize)

    -- Every dance has its own request.
    local seen = {}
    for i, group in ipairs(Dances.groups) do
        assert(Layout.new(Palette.new(), Dances, i))
        for _, item in ipairs(group) do
            assert(not seen[item.action] and #item.label > 0 and #item.note > 0)
            seen[item.action] = true
        end
    end
end
