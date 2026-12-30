local Dressing = require("games.linden.editor.dressing")
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Slots = require("games.linden.editor.slots")
local Style = require("games.linden.editor.style")
local hitboxes = require("tests.hitboxes")

-- A deliberately patchy wardrobe leaves gaps between cuts, colours and patterns.
local look = Look.neutral()
look.outfit, look.top, look.coat, look.trousers, look.bottom = 8, 20, 54, 8, 23
look.bra, look.briefs, look.stockings, look.socks = 5, 6, 36, 4
look.shoes, look.shoeCut, look.shoePattern = 4, 257, 2
look.topColor, look.topPrint = 12, 9
local code = Look.encode(look)
local owned = Holdings.initial(code)
for i = 2, 22, 2 do
    look.top, look.topColor, look.topPrint, look.shoePattern = i, 40, 65, 4
    owned = Holdings.add(owned, look)
end
for i = 98, 111 do
    look.top = i
    owned = Holdings.add(owned, look)
end
look.top, look.dress, look.bottom = 55, 120, 176
owned = Holdings.add(owned, look)

-- Stand in the sewing room of the Zweitfaden.
local tailor = {state = {look = code}}
for _, site in ipairs(require("games.linden.island.venues")) do
    if site.workshop then
        local o, a = site.origin, math.rad(site.origin.yaw)
        tailor.x = o.x + math.cos(a) * 1.2 - math.sin(a) * 13.5
        tailor.z = o.z - math.sin(a) * 1.2 - math.cos(a) * 13.5
    end
end

local previous, size, focused = input, window.size, window.focused
local event, editor
input = {
    pressed = function(k) return event.key == k end,
    down = function(k) return event.key == k or (event.shift and k == key.shift) end,
    mouse = function(button) return button == 0 and event.drag end,
    delta = function() return event.drag, 0 end,
    repeated = function() return false end,
    clicked = function(button) return button == 0 and event.click end,
    position = function() return event.x or 0, event.y or 0 end,
    wheel = function() return event.wheel or 0 end,
}
window.focused = function() return true end

local function send(action)
    event = action
    editor:control(1 / 60)
    assert(editor.profile.code == code and not editor.request)
end

local function press(k, shift)
    send({key = type(k) == "string" and string.byte(k) or k, shift = shift})
end

local function click(area, ratio)
    send({x = area.x + area.w * (ratio or 0.5), y = area.cy, click = true})
end

local function wheel(area, by)
    send({x = area.cx, y = area.cy, wheel = by})
end

local function layout()
    return hitboxes(editor:layout(), editor.picker)
end

local function focus(field)
    local slot, zone = field:match("^(%a+)%.(%a+)%.")
    if slot then
        focus(slot)
        editor:shift(zone)
        for row, entry in ipairs(editor:rows()) do
            if entry[1] == field then return editor:choose(row) end
        end
        error(field)
    end
    for page, section in ipairs(Style) do
        for row, entry in ipairs(section) do
            if entry[1] == field then
                editor:select(5, page)
                return editor:choose(row)
            end
        end
    end
    error(field)
end

-- Test the same controls on the main page and inside the thumbnail picker.
local function mirror()
    local preview, trial = editor.preview, editor.picker or editor
    local before, history = Look.encode(trial.draft), #trial.history.past
    local l = layout()
    local function visible()
        return preview:selection(trial.draft, false, l.gallery, l.layers ~= nil)
    end
    assert(l.layers and l.recenter and preview.zoom == 1 and visible() ~= before)
    press("L")
    assert(preview:layerName() == "Ganzes Outfit" and visible() == before)
    press("L", true)
    assert(not preview:layerActive() and visible() ~= before)
    local buttons = l.layers
    if #buttons == 0 then click(buttons, 0.1) else click(buttons[4]) end
    local base = Look.decode(visible())
    assert(preview:layerName() == "Unterwäsche" and base.bra == 5 and base.stockings == 36)
    assert(base.coat == 1 and base.top == 1 and base.bottom == 1 and base.shoeCut == 1)
    if #buttons == 0 then click(buttons, 0.1) else click(buttons[3]) end
    local open = Look.decode(visible())
    assert(preview:layerName() == "Ohne Jacke" and open.coat == 1 and open.top == 20 and open.bottom == 23)
    press("C")
    assert(preview.zoom == 0 and preview.player.yaw == 0.16 and preview:layerActive())
    if #buttons == 0 then click(buttons, 0.9) else click(buttons[4]) end
    press("L")
    assert(not preview:layerActive() and visible() == before)
    wheel({cx = l.stage/2, cy = l.h/2}, 10)
    assert(preview.zoom == 1 and visible() ~= before)
    send({x = l.stage/2, y = l.h/2, click = true})
    send({x = l.stage/2, y = l.h/2, drag = 21})
    assert(preview.player.yaw ~= 0.16)
    click(layout().recenter)
    assert(preview.zoom == 0 and preview.player.yaw == 0.16 and visible() == before)
    assert(Look.encode(trial.draft) == before and #trial.history.past == history)
end

-- The categories of a place share the button list with the filters of the open catalogue.
local function filter(l, index)
    for _, area in ipairs(l.groups) do
        if not area.related and area.index == index then return area end
    end
end

local function catalogue()
    focus("top")
    press("F")
    local picker = editor.picker
    local function choices(arrangement)
        local l, seen = layout(), {}
        assert(#l.arrangements == 3 and picker.arrangement == arrangement)
        for _, group in ipairs(picker.groups) do
            for _, id in ipairs(group.ids) do
                assert(not seen[id])
                seen[id] = true
            end
        end
        for id = 1, Look.limits.top do
            assert(seen[id])
        end
        return l
    end
    click(choices("cuts").arrangements[2])
    click(choices("occasions").arrangements[3])
    local l = choices("brands")
    local selected, zoom = picker:chosen(), editor.preview.zoom
    local largest = 1
    for i, group in ipairs(picker.groups) do
        if #group.ids > #picker.groups[largest].ids then largest = i end
    end
    local other = largest % #picker.groups + 1
    click(filter(l, other))
    assert(picker.group == other and picker:chosen() == selected)
    click(filter(layout(), largest))
    l = layout()
    assert(#picker.ids > picker.capacity and picker.first == 1)
    wheel(l.rows[1], -1)
    l = layout()
    assert(picker.first == 1 + picker.capacity and editor.preview.zoom == zoom)
    click(l.previous)
    assert(picker.first == 1)
    click(layout().next)
    l = layout()
    local choice = picker.ids[picker.first]
    click(l.rows[1])
    assert(picker:chosen() == choice and Look.encode(editor.draft) == code)
    press("M")
    assert(picker:chosen() == choice)
    click(choices("cuts").arrangements[3])
    click(choices("brands").arrangements[1])
    choices("cuts")
    press("Z")
    assert(picker:chosen() == selected)
    press("Y")
    assert(picker:chosen() == choice)
    click(layout().cancel)
    assert(not editor.picker and Look.encode(editor.draft) == code)
end

-- Choose a visible tile through its group and page, then accept the trial without buying it.
local function take(field, id)
    focus(field)
    press("F")
    local picker, before = editor.picker, Look.encode(editor.draft)
    local l = layout()
    assert(picker.catalogue.field == field)
    for i, group in ipairs(picker.groups) do
        for index, value in ipairs(group.ids) do
            if value == id then
                if #picker.groups > 1 then click(filter(l, i)) end
                l = layout()
                for _ = picker.first, index + 1, -picker.capacity do
                    click(l.previous)
                    l = layout()
                end
                for _ = picker.first + picker.capacity, index, picker.capacity do
                    click(l.next)
                    l = layout()
                end
                click(l.rows[index - picker.first + 1])
                assert(picker:chosen() == id and Look.encode(editor.draft) == before)
                click(layout().save)
                assert(not editor.picker and Dressing.value(editor.draft, field) == id)
                return
            end
        end
    end
    error(field .. " missing " .. id)
end

local function details()
    take("top", 22)
    take("topColor", 40)
    take("top.main.print", 65)
    take("top.trim.color", 9)
    take("top.trim.cloth", 18)
    assert(editor.draft.top == 22 and editor.draft.topColor == 40 and editor.draft.topPrint == 65)
    take("top.main.cloth", #require("games.linden.character.cloths").names + 14)
    assert(editor.draft.topCloth == 15 and editor.draft.topPrint == 65)
    take("top.main.cloth", 15)
    assert(editor.draft.topCloth == 1 and editor.draft.topPrint == 65)
    take("harness", 2)
    assert(editor.draft.harnessColor == 23 and editor.draft.harnessMetal == 19)
    take("harnessFinish", 3)
    take("harnessColor", 7)
    take("harnessMetal", 25)
    focus("harness")
    press(key.right)
    assert(editor.draft.harness == 3 and editor.draft.harnessFinish == 1)
    assert(editor.draft.harnessColor == 6 and editor.draft.harnessMetal == 62)
    press(key.left)
    assert(editor.draft.harness == 2 and editor.draft.harnessColor == 23 and editor.draft.harnessMetal == 19)
    -- These details only exist on one cut. The neighbouring cut hides their row again.
    for _, pair in ipairs({{"shoePair", "shoeCut", "shoePattern"}, {"trouserCut", "bottom", "boxerPattern"}, {"dress", "dress", "dressGraphic"}}) do
        local field, slot, detail = unpack(pair)
        if field == "shoePair" then
            focus(field)
        else
            local special = Look.decode(code)
            special[slot] = look[slot]
            take(field, Dressing.value(special, field))
        end
        local function shown()
            for _, row in ipairs(layout().rows) do
                if row.id == detail then return true end
            end
            return false
        end
        assert(shown(), detail)
        press(key.left)
        assert(not shown(), detail)
        press(key.right)
        assert(shown(), detail)
    end
end

-- Walk through every place with and without clothes. No screen may overlap or run out of the window.
local function tour()
    for _, source in ipairs({code, Look.encode(Look.neutral())}) do
        editor.draft = Look.decode(source)
        for _, slot in ipairs(Slots) do
            for _, section in ipairs(slot) do
                editor:focus(section)
                local l = layout()
                assert(l.slot and l.gear[slot.index].selected and #l.sections == (#slot > 1 and #slot or 0))
                assert(#l.rows >= Slots.rows(editor.draft, section) and (editor.mode ~= "tailor" or #l.rows == #editor:rows()))
                local zones = l.zones and #l.zones > 1 and l.zones or {{zone = "main"}}
                for i = 1, #zones * #l.rows do
                    local zone = zones[math.ceil(i / #l.rows)].zone
                    if editor.zone ~= zone then
                        editor:shift(zone)
                        layout()
                    end
                    editor:browse(math.min((i - 1) % #l.rows + 1, #editor:rows()))
                    for _, kind in ipairs(editor.picker and editor.picker.arrangements or {}) do
                        editor.picker:arrange(kind.key)
                        assert(#layout().rows > 0)
                    end
                    if editor.picker then
                        layout()
                        editor:cancel()
                    end
                end
            end
        end
        assert(Look.encode(editor.draft) == source)
    end
    editor.draft = Look.decode(code)
    while #editor.history.past > 0 do editor.history:step(editor, true) end
end

-- Clearing a place removes all of its pieces and comes back with one undo.
local function strip()
    local ring = Look.decode(code)
    ring.ringL2, ring.ringR3 = 2, 2
    editor.draft = ring
    local before = Look.encode(ring)
    local place = layout().gear[10]
    assert(place.slot.name == "Ringe" and place.title == "2 angelegt")
    event = {x = place.x + place.w - 3, y = place.y + 3, click = true}
    editor:control(1 / 60)
    assert(editor.draft.ringL2 == 1 and editor.draft.ringR3 == 1 and not layout().gear[10].title)
    event = {key = string.byte("Z")}
    editor:control(1 / 60)
    assert(Look.encode(editor.draft) == before)
    editor.draft = Look.decode(code)
end

-- Browsing variants keeps a manually chosen angle. Every exit from a catalogue restores it.
local function framing()
    focus("top")
    local preview = editor.preview
    local function kept(action)
        preview.zoom, preview.player.yaw = 0.41, 1.21
        action()
        assert(not editor.picker and preview.zoom == 0.41 and preview.player.yaw == 1.21)
    end
    kept(function() press(key.right) end)
    kept(function() press(key.left) end)
    kept(function() press("F") press(key.right) press(key.enter) end)
    kept(function() press("Z") end)
    kept(function() press("F") press(key.tab) press(key.escape) end)
    kept(function() press("F") click(layout().cancel) end)
    kept(function() press("F") click(layout().save) end)
    kept(function() press("G") press(key.right) press(key.escape) end)
    assert(Look.encode(editor.draft) == code)
end

for _, dimensions in ipairs({{560, 420}, {800, 500}, {800, 600}, {960, 600}, {1280, 720}, {1640, 1050}, {1920, 1080}}) do
    window.size = function() return unpack(dimensions) end
    editor = Editor.new({name = "Mika", hidden = true})
    editor.profile, editor.closet, editor.economy = {code = code}, owned, {}
    editor:open(tailor)
    assert(editor.mode == "tailor" and not editor.rack)
    focus("shoePair")
    mirror()
    press("F")
    mirror()
    press(key.escape)
    catalogue()
    press("G")
    local gallery = layout()
    assert(gallery.gallery and not gallery.layers and not gallery.recenter)
    press("L")
    assert(not editor.preview:layerActive())
    press(key.escape)
    framing()
    strip()
    tour()
    details()
    editor = Editor.new({name = "Mika", hidden = true})
    editor:prepare(code)
    editor:select(5)
    tour()
end
input, window.size, window.focused = previous, size, focused
