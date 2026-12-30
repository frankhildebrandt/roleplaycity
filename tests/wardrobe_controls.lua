local Dressing = require("games.linden.editor.dressing")
local Editor = require("games.linden.editor")
local Look = require("games.linden.character.look")
local Ownership = require("games.linden.character.ownership")
local Slots = require("games.linden.editor.slots")
local Style = require("games.linden.editor.style")

-- A deliberately patchy wardrobe leaves gaps between cuts, colours and patterns.
local look = Look.neutral()
look.outfit, look.top, look.coat, look.trousers, look.bottom = 8, 20, 54, 8, 23
look.bra, look.briefs, look.stockings, look.socks = 5, 6, 36, 4
look.shoes, look.shoeCut, look.shoePattern = 4, 257, 2
look.topColor, look.topPrint = 12, 9
local code = Look.encode(look)
local owned = Ownership.initial(code)
for i = 2, 22, 2 do
    look.top, look.topColor, look.topPrint, look.shoePattern = i, 40, 65, 4
    owned = Ownership.add(owned, look)
end
for i = 98, 111 do
    look.top = i
    owned = Ownership.add(owned, look)
end
look.top, look.dress, look.bottom = 55, 120, 176
owned = Ownership.add(owned, look)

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
    assert(editor.profile.code == code and editor.profile.owned == owned and not editor.request)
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

-- Check sibling hit boxes, excluding intentionally nested buttons and hidden zoom switches.
local function layout()
    local l = editor:layout()
    local boxes = {}
    local function add(r, name)
        if not r or name == "zoom" and r.w == 0 then return end
        local top = r.top or r.y
        assert(r.w > 0 and r.h > 0 and r.x >= 0 and top >= 0 and r.x+r.w <= l.w+0.001 and r.y+r.h <= l.h+0.001, name)
        for id, other in pairs(boxes) do
            assert(r.x+r.w <= other.x+0.001 or r.y+r.h <= (other.top or other.y)+0.001 or
                other.x+other.w <= r.x+0.001 or other.y+other.h <= top+0.001, name .. " overlaps " .. id)
        end
        boxes[name] = r
    end
    for _, name in ipairs({"layers", "recenter", "pockets", "variants", "undo", "redo", "roles", "slot",
            "empty", "reset", "cancel", "save", "closure", "zoom", "previous", "next"}) do
        add(l[name], name)
    end
    if not editor.picker then add(l.random, "random") end
    for _, name in ipairs({"gear", "sections", "tabs", "arrangements", "groups", "rows"}) do
        for i, area in ipairs(l[name] or {}) do
            add(area, name .. i)
            if area.image then assert(area.image.h >= 24 and area.image.w >= 24) end
        end
    end
    return l
end

local function focus(field)
    if editor.sheet then return editor.sheet:locate(field) end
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
                local have = Ownership.has(owned, "top", id)
                assert(not seen[id] and (have or not editor.sheet))
                assert(picker:status(id) == (have and "Im Schrank" or "Neu"))
                seen[id] = true
            end
        end
        for id = 1, Look.limits.top do
            assert((seen[id] or false) == (not editor.sheet or Ownership.has(owned, "top", id)))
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

local function variants()
    local sheet = editor.sheet
    for _, pair in ipairs({{"top", 22}, {"topColor", 40}, {"topPrint", 65}, {"shoePattern", 4}}) do
        local field, nextId = unpack(pair)
        focus(field)
        local value = editor.draft[field]
        local r = assert(layout().variants)
        click(r.right)
        assert(editor.draft[field] == nextId)
        click(layout().variants.left)
        assert(editor.draft[field] == value)
        wheel(r, -1)
        assert(editor.draft[field] == nextId)
        press(key.left)
        assert(editor.draft[field] == value)
        if #r > 0 then
            for _, tile in ipairs(r) do assert(Ownership.has(owned, field, tile.id)) end
            local tile = r[1].id == value and r[2] or r[1]
            click(tile)
            assert(editor.draft[field] == tile.id)
            sheet:wear(value)
        else
            click(r)
            assert(editor.picker.catalogue.field == field)
            click(layout().cancel)
        end
        assert(Look.encode(editor.draft) == code)
    end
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
    take("topPrint", 65)
    assert(editor.draft.top == 22 and editor.draft.topColor == 40 and editor.draft.topPrint == 65)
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
                assert(#l.rows == #Slots.rows(editor.draft, section))
                for row = 1, #l.rows do
                    editor:browse(row)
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
    if editor.sheet then editor.profile.owned = Ownership.add(owned, ring) end
    local before = Look.encode(ring)
    local place = layout().gear[10]
    assert(place.slot.name == "Ringe" and place.title == "2 angelegt")
    event = {x = place.x + place.w - 3, y = place.y + 3, click = true}
    editor:control(1 / 60)
    assert(editor.draft.ringL2 == 1 and editor.draft.ringR3 == 1 and not layout().gear[10].title)
    event = {key = string.byte("Z")}
    editor:control(1 / 60)
    assert(Look.encode(editor.draft) == before)
    editor.profile.owned, editor.draft = owned, Look.decode(code)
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
    if editor.sheet then
        kept(function() click(layout().variants.right) end)
        kept(function() click(layout().variants.left) end)
    else
        kept(function() press("G") press(key.right) press(key.escape) end)
    end
    assert(Look.encode(editor.draft) == code)
end

for _, dimensions in ipairs({{560, 420}, {800, 500}, {800, 600}, {960, 600}, {1280, 720}, {1640, 1050}, {1920, 1080}}) do
    window.size = function() return unpack(dimensions) end
    for _, inventory in ipairs({false, true}) do
        editor = Editor.new({name = "Mika", hidden = true})
        editor.profile, editor.remember, editor.economy = {code = code, owned = owned}, {}, {}
        editor:open({x = 330, z = 3454, state = {look = code}}, inventory)
        assert(editor.mode == (inventory and "sheet" or "shop"))
        focus("shoePair")
        mirror()
        press("F")
        mirror()
        press(key.escape)
        catalogue()
        if inventory then
            variants()
        else
            press("G")
            local gallery = layout()
            assert(gallery.gallery and not gallery.layers and not gallery.recenter)
            press("L")
            assert(not editor.preview:layerActive())
            press(key.escape)
        end
        framing()
        strip()
        tour()
        details()
    end
    editor = Editor.new({name = "Mika", hidden = true})
    editor:prepare(code)
    editor:select(5)
    tour()
end
input, window.size, window.focused = previous, size, focused
