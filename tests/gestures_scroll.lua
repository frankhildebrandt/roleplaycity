local Area = require("games.linden.gestures.area")
local Dances = require("games.linden.gestures.dances")
local Layout = require("games.linden.gestures.area.layout")
local Poles = require("games.linden.poles")

-- Lists longer than the page. Every dance has to be within reach of the mouse, the keys and the pad in any window.
return function(menu, step, click, resize)
    local function open(state)
        menu:open({state = {}})
        menu.me = {x = Poles[1].x + 0.5, z = Poles[1].z, state = state or {}}
        menu.area = Area.open(menu, Dances)
        return menu.area
    end

    local function within(l, name)
        local column, shown = l.columns[name], 0
        for _, r in pairs(l[name]) do
            shown = shown + 1
            assert(r.h >= 28 and r.x >= column.x and r.y >= column.y - 0.01 and r.y + r.h <= column.y + column.h + 0.01)
            assert(not l.bars[name] or r.x + r.w < l.bars[name].x)
        end
        return shown
    end

    -- Turn the wheel over a column until the entry shows up.
    local function find(area, name, index)
        for _ = 1, 40 do
            local l = area:layout()
            if l[name][index] then return l[name][index] end
            local first = next(l[name])
            step({x = l.columns[name].cx, y = l.columns[name].cy, wheel = first < index and -1 or 1})
        end
        error("Out of reach: " .. name .. " " .. index)
    end

    local longest = 0
    for _, size in ipairs({{560, 420}, {1280, 720}, {1920, 1080}}) do
        resize(unpack(size))
        for i, group in ipairs(Dances.groups) do
            longest = math.max(longest, #group)
            for k, item in ipairs(group) do
                local area = open()
                click(find(area, "groups", i))
                assert(area.group == i)
                click(find(area, "items", k), item.action)
            end
            local area = open()
            area.group = i
            local l = area:layout()
            assert(within(l, "groups") == Layout.rows and within(l, "items") == math.min(#group, Layout.entries))
            assert(l.card.h >= 50 and l.card.y + l.card.h <= l.footer and l.card.y >= l.columns.items.y + l.columns.items.h)
        end
    end
    assert(#Dances.groups > Layout.rows and longest > Layout.entries, "Nothing scrolls")

    -- Keys and the directional pad keep the focus in view, around both ends of both lists.
    for i, group in ipairs(Dances.groups) do
        local area = open()
        for _ = 2, i do step({key = key.down}) end
        assert(area.group == i and area:layout().groups[i])
        step({key = key.right})
        for k = 2, #group do
            step({key = key.down})
            assert(area.item == k and area:layout().items[k])
        end
        step({key = key.enter}, group[#group].action)
    end
    local area = open()
    step({key = key.up})
    assert(area.group == #Dances.groups and area:layout().groups[area.group])
    step({key = key.down})
    assert(area.group == 1 and area:layout().groups[1])

    -- Whoever dances finds the running entry at once.
    local group = Dances.groups[#Dances.groups]
    area = open({emote = group[#group].id, wave = 1})
    assert(area:layout().groups[#Dances.groups] and area:layout().items[#group])
    step({key = key.enter}, "dance:stop")

    -- A pad turns the wheel in small parts, anywhere on the screen. It moves the list in focus, and Enter starts what shows.
    for i, page in ipairs(Dances.groups) do
        if #page == longest then
            area = open()
            area.group, area.entries = i, true
            for _ = 1, 4 do step({x = 1, y = 1, wheel = -0.25}) end
            assert(area.scroll.items == 1 and area.scroll.groups == 0 and area.item == 2)
            step({x = 1, y = 1, key = key.enter}, page[2].action)
            break
        end
    end

    -- A click on the bar jumps to that part and nothing starts.
    area = open()
    local track = area:layout().bars.groups
    step({x = track.cx, y = track.y + track.h - 1, button = 0})
    assert(menu.area == area and area:layout().groups[#Dances.groups] and area.group == 1)
    step({x = track.cx, y = track.y + 1, button = 0})
    assert(area:layout().groups[1])
end
