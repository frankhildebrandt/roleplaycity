local Game = require("games.linden")
local Beards = require("games.linden.character.beard_catalog")
local Catalog = require("games.linden.editor.catalog")
local Dressing = require("games.linden.editor.dressing")
local Editor = require("games.linden.editor")
local Fabrics = require("games.linden.character.fabrics")
local Hair = require("games.linden.character.hair_catalog")
local Look = require("games.linden.character.look")
local Atlas = require("games.linden.island.atlas")
local original, size, focused = input, window.size, window.focused
local editor = Editor.new({name = "Local", hidden = true}, {})
local width, height, event
window.size = function() return width, height end
window.focused = function() return true end
input = {
    pressed = function(k) return event.key == k end,
    repeated = function(k) return event.repeatKey == k end,
    down = function(k) return event.key == k or event.shift and k == key.shift end,
    clicked = function(i) return i == 0 and event.click end,
    mouse = function() return event.drag end,
    position = function() return event.x or 0, event.y or 0 end,
    delta = function() return event.dx or 0, 0 end,
    wheel = function() return event.wheel or 0 end,
}

local function step(keys)
    event = keys
    editor:control(1 / 60)
end

local function press(k, shift)
    step({key = type(k) == "string" and string.byte(k) or k, shift = shift})
end

local function click(area)
    step({x = area.cx, y = area.cy, click = true})
end

-- The first row of both sections of the hair page opens a list.
local lists = {Hair, Beards}

-- Every saved id must be reachable by its own name with either body.
local function sweep(body, section)
    local catalogue, draft = lists[section], Look.neutral()
    draft.body, draft.hat, draft.mask = body, 2, 2
    local before = Look.encode(draft)
    editor:prepare(before)
    editor:select(3)
    press("F")
    press(key.tab)
    click(editor:layout().sections[section])
    local page = editor:layout()
    assert(editor.preview.clear and page.rows[1].options == catalogue.labels and #page.angles == 3)
    click(page.rows[1])
    local picker, l = editor.picker, editor:layout()
    assert(#l.rows >= 5 and #picker.ids == #catalogue.cuts and picker.catalogue == catalogue)
    assert(l.styles[#l.styles].cy < l.previous.cy and l.previous.cy < l.rows[1].y)
    for _, area in ipairs(l.rows) do
        assert(area.h >= 25 and area.y + area.h <= l.footer and area.x + area.w <= l.w)
    end
    click(l.angles[3])
    assert(editor.preview.clear and editor.preview.player.yaw == math.pi and editor.preview.zoom < 1)
    click(l.angles[2])
    local seen = {}
    repeat
        l = editor:layout()
        for i, area in ipairs(l.rows) do
            local id = picker.first + i - 1
            click(area)
            assert(picker:chosen() == id and picker.draft.body == body)
            local visible = Look.decode(editor.preview:selection(picker.draft, l.facial))
            assert(Dressing.value(visible, catalogue.field) == id and visible.mask == 1)
            assert(visible.hat == (catalogue == Hair and 1 or 2))
            assert(editor.preview.player.yaw == math.pi * 0.5)
            seen[id] = true
        end
        if picker.first + #l.rows > #catalogue.cuts then break end
        local first = picker.first
        click(l.next)
        assert(picker.first > first)
    until false
    for id in ipairs(catalogue.cuts) do
        press(key.down)
        assert(seen[id] and picker:chosen() == id)
        assert(picker.first <= id and id < picker.first + picker.capacity)
    end
    assert(#picker.history.past == 40 and #editor.history.past == 0 and Look.encode(editor.draft) == before)
    click(l.cancel)
    assert(not editor.picker and editor.active and Look.encode(editor.draft) == before)
end

local function filters(section)
    local catalogue, last = lists[section], #lists[section].cuts
    editor:choose(1)
    press("F")
    local picker, l = editor.picker, editor:layout()
    for length = 0, #catalogue.lengths do
        click(l.lengths[length + 1])
        for style = 0, #catalogue.styles do
            click(l.styles[style + 1])
            local n = 0
            for id, cut in ipairs(catalogue.cuts) do
                if (length == 0 or cut[2] == length) and (style == 0 or cut[3] == style) then
                    n = n + 1
                    assert(picker.ids[n] == id)
                end
            end
            assert(#picker.ids == n)
        end
    end
    assert(picker:chosen() == 1 and not picker.index and #picker.history.past == 0)
    click(editor:layout().reset)
    press("Q", true)
    press("E", true)
    assert(picker.length == #catalogue.lengths and picker.style == #catalogue.styles)
    local newest = picker.ids[#picker.ids]
    press(key.right)
    press(key.up)
    assert(picker:chosen() == newest)
    press("3")
    assert(editor.preview.player.yaw == math.pi and editor.preview.zoom >= 0.5)
    press("1")
    assert(editor.preview.player.yaw == 0 and editor.preview.zoom == 1)
    press("2")
    step({repeatKey = key.down})
    local oldest = picker.ids[1]
    assert(picker:chosen() == oldest and editor.preview.player.yaw == math.pi * 0.5)
    click(l.undo)
    assert(picker:chosen() == newest)
    press("Z")
    assert(picker:chosen() == 1 and picker.index == 1)
    press("Y")
    click(l.redo)
    assert(picker:chosen() == oldest and oldest < newest and newest <= last)
    press("R")
    repeat press(key.left) until picker.first == 1
    press(key.right)
    local first = picker.first
    assert(first == math.min(picker.capacity, last - picker.capacity) + 1)
    step({x = l.x, wheel = 0.5})
    step({x = l.x, wheel = 0.5})
    assert(picker.first == first - 1 and editor.preview.zoom == 1)
    step({x = 40, wheel = -1})
    assert(editor.preview.zoom < 1 and picker.first == first - 1)
    press(key.tab)
    press(key.escape)
    assert(editor.page == 4 and not editor.picker and Dressing.value(editor.draft, catalogue.field) == 1)
end

for _, bounds in ipairs({{560, 420}, {640, 480}, {1240, 780}, {1920, 1080}}) do
    width, height = unpack(bounds)
    for section in ipairs(lists) do
        for body = 1, Look.limits.body do sweep(body, section) end
        filters(section)
    end
end

-- The dyes and pigments open as tiles and keep the undyed choice in front.
local function tiles(page, section, row, field, first, last)
    editor:prepare(Look.encode(Look.neutral()))
    editor:select(page, section)
    local l = editor:layout()
    for i, area in ipairs(l.rows) do
        assert(area.top >= l.sections[#l.sections].y + l.sections[1].h, area.id)
        assert(area.y + area.h <= l.footer and i <= 8, area.id)
    end
    assert(l.rows[row].id == field)
    click(l.rows[row])
    local picker, seen = editor.picker, {}
    assert(picker.wardrobe and picker:chosen() == 1 and picker.empty == 1)
    for group in ipairs(picker.groups) do
        picker:filter(group)
        l = editor:layout()
        assert(not l.layers and #l.angles == 3 and (not l.groups[1] or l.rows[1].y > l.groups[#l.groups].y))
        for i, id in ipairs(picker.ids) do
            picker:choose(i)
            assert(picker.draft[field] == id and picker.catalogue.labels[id] and not seen[id])
            seen[id] = true
        end
    end
    assert(#seen == Look.limits[field] and #picker.catalogue.labels == #seen)
    picker:filter(first)
    picker:choose(last)
    local chosen = picker:chosen()
    click(editor:layout().save)
    assert(not editor.picker and editor.draft[field] == chosen and chosen > 1 and #editor.history.past == 1)
    press("Z")
    assert(editor.draft[field] == 1)
end

local makeup = Catalog.sectionCount(3) - 7  -- the last pages of the face
for _, bounds in ipairs({{560, 420}, {1240, 780}}) do
    width, height = unpack(bounds)
    tiles(4, 1, 3, "hairDye", 12, 6)
    tiles(4, 1, 4, "tipDye", 1, 9)
    tiles(4, 2, 3, "beardDye", 15, 3)
    tiles(4, 2, 4, "browDye", 4, 2)
    tiles(3, makeup + 1, 1, "eyeshadow", 2, 8)
    tiles(3, makeup + 1, 2, "eyeStyle", 3, 5)
    tiles(3, makeup + 1, 3, "eyeAccent", 4, 2)
    tiles(3, makeup + 2, 1, "eyeliner", 3, 9)
    tiles(3, makeup + 3, 1, "lashes", 2, 6)
    tiles(3, makeup + 4, 1, "lipstick", 2, 7)
    tiles(3, makeup + 6, 2, "blushStyle", 1, 6)
    tiles(3, makeup + 7, 1, "facePaint", 2, 4)
end

-- A natural shade replaces the dye, otherwise the choice would stay invisible.
editor:prepare(Look.encode(Look.neutral()))
editor:select(4)
editor:set("hairDye", 97)
editor:set("beardDye", 97)
editor:set("color", 5)
assert(editor.draft.hairDye == 1 and editor.draft.beardDye == 97)
editor:set("beardColor", 3)
assert(editor.draft.beardDye == 1)
editor:set("hairDye", 97)
editor:set("color", 5)
assert(editor.draft.color == 5 and editor.draft.hairDye == 1)
editor:finish()
editor:prepare(Look.encode(Look.neutral()))
editor:select(4)

-- The dice change the hair or the beard, but never both and never the brows.
for section, others in ipairs({{"beard", "beardCut", "beardColor", "beardDye", "browDye"},
                               {"hair", "color", "hairDye", "tipDye", "browDye"}}) do
    editor:focus(section)
    for i, field in ipairs(others) do editor.draft[field] = 1 + i % math.min(4, Look.limits[field]) end
    local before = Look.decode(Look.encode(editor.draft))
    for _ = 1, 20 do editor:randomize() end
    for _, field in ipairs(others) do assert(editor.draft[field] == before[field], field) end
end
editor:finish()
editor:prepare(Look.encode(Look.neutral()))
editor:select(4)

-- Resize both with and without the selected row on screen.
editor:focus(1)
press("F")
local picker, large = editor.picker, editor:layout()
click(large.rows[#large.rows])
local selected = picker.index
width, height = 560, 420
local compact = editor:layout()
assert(picker.first <= selected and selected < picker.first + #compact.rows)
click(compact.next)
local first = picker.first
width, height = 1240, 780
editor:layout()
assert(picker.first == first and picker.draft.hair == selected)
step({x = 30, y = 110, click = true})
step({drag = true, dx = 45})
local angle = editor.preview.player.yaw
press(key.down)
assert(picker.index == first and editor.preview.player.yaw == angle)
press(key.escape)

-- A comparison that ends on the original cut keeps the preset and its custom draft intact.
editor:set("template", 2)
local custom, row = editor.custom, editor:layout().rows[1]
step({x = row.x + row.w - 8, y = row.top + 6, click = true})
assert(editor.picker)
press(key.down)
press("Z")
click(editor:layout().save)
assert(editor.template == 2 and editor.custom == custom and #editor.history.past == 1)

-- Accepting a preview is a single editor edit. Only the outer save may submit it.
local function accept(section)
    editor:focus(section)
    local before = Look.encode(editor.draft)
    local count, field = #editor.history.past, lists[section].field
    click(editor:layout().rows[1])
    press(key.down)
    press(key.down)
    local id = editor.picker:chosen()
    press(key.enter)
    assert(editor.active and not editor.picker and not editor.pending and not editor.request)
    assert(#editor.history.past == count + 1 and Dressing.value(editor.draft, field) == id)
    local after = Look.decode(before)
    Dressing.set(after, field, id)
    assert(Look.encode(editor.draft) == Look.encode(after))
    press("Z")
    assert(Look.encode(editor.draft) == before)
    press("F")
    press(key.up)
    click(editor:layout().cancel)
    press("Y")
    assert(Look.encode(editor.draft) == Look.encode(after))
    return Look.encode(after)
end

-- The dye opens every shade by family. It leaves the natural colour of brows and beard alone.
local function dye(shade)
    local before = Look.decode(Look.encode(editor.draft))
    click(editor:layout().rows[3])
    local picker, l = editor.picker, editor:layout()
    assert(picker.palette == Fabrics.custom and #l.angles == 3 and #l.groups == #Fabrics.colorFamilies)
    local shades = 0
    for _, group in ipairs(picker.groups) do shades = shades + #group.ids end
    assert(shades == Look.limits.hairDye)
    for i, family in ipairs(Fabrics.colorFamilies) do
        for at, id in ipairs(family.ids) do
            if id + 1 == shade then
                click(l.groups[i])
                picker:choose(at)
            end
        end
    end
    assert(picker:chosen() == shade and editor.draft.hairDye == before.hairDye)
    press(key.enter)
    before.hairDye = shade
    assert(not editor.picker and Look.encode(editor.draft) == Look.encode(before))
end

local look = Look.neutral()
look.hair, look.beard = #Hair.cuts - 2, 6
editor.profile = {code = Look.encode(look), name = "Mia Albers"}
editor:beginCreation(false)
editor.form.name, editor.form.age = "Mia Albers", "29"
editor.form:next()
editor:select(4)
accept(1)
local code = accept(2)
click(editor:layout().save)
assert(editor.pending and editor.request == "start 29 " .. code .. " Mia Albers")
editor:finish()
local player, o = Game.spawn(1, "Local"), Atlas.targets.friseur.origin
player.x = o.x - 3 * math.sin(math.rad(o.yaw))
player.z = o.z - 3 * math.cos(math.rad(o.yaw))
editor:open(player)
assert(editor.mode == "salon" and editor.page == 4)
accept(1)
editor:set("hairDye", 97)
code = accept(2)
press(key.enter)
assert(editor.pending and editor.request == "ch:" .. code)
editor:finish()
input, window.size, window.focused = original, size, focused
