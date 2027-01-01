local Game = require("games.linden")
local Client = require("engine.client")
local Look = require("games.linden.character.look")
local Clothing = require("games.linden.character.clothing")
local Cosmetics = require("games.linden.character.cosmetics")
local Face = require("games.linden.character.face")
local Catalog = require("games.linden.editor.catalog")
local Dressing = require("games.linden.editor.dressing")
local Editor = require("games.linden.editor")
local Layout = require("games.linden.editor.layout")
local Slots = require("games.linden.editor.slots")
local Materials = require("games.linden.character.materials")
local Voice = require("engine.voice")
require("tests.editor_preview")
require("tests.garment_groups")
require("tests.wardrobe_controls")
require("tests.rack_controls")
require("tests.zone_controls")

local me = Game.spawn(1, "Frank")
local original = me.state.look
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
    down = function(k) return event.key == k or (event.shift and k == key.shift) or k == 86 or k == 87 end,
    pressed = function(key) return event.key == key end,
    repeated = function() return false end,
    mouse = function() return event.drag end,
    clicked = function(button) return button == 0 and event.click or button == 1 and event.right end,
    delta = function() return event.dx or 0, 0 end,
    wheel = function() return event.wheel or 0 end,
    position = function() return event.x or 0, event.y or 0 end,
}
local session = {id = 1, players = {me}, host = {flush = function() end}}
function session:action(action) sent[#sent + 1] = action end
function session:move(x, z, run) assert(x == 0 and z == 0 and not run) end
local config = {name = me.name}
local oldKey = "linden-v1-4672616e6b"
local secondKey, thirdKey = "linden-v2-4672616e6b", "linden-v3-4672616e6b"
stored[oldKey] = "1113121165566222"
stored[secondKey], stored[thirdKey] = "damaged", "damaged"
local previous = Editor.new(config, {})
assert(previous.desired == Look.upgrade(stored[oldKey]) and previous.key == thirdKey)
previous:open(me)
assert(previous.draft.body == 1 and previous.draft.hair == 1 and previous.draft.height == 5)
assert(previous.draft.eyeSize == 3 and previous.draft.brows == 1 and previous.draft.pants == 1)
previous:set("jaw", 7)
previous:save()
stored[secondKey] = "76DJm65qVVXVjOOceHF2"
assert(Editor.new(config, {}).desired == previous.desired and stored[oldKey] == "1113121165566222")
stored[thirdKey] = "damaged"
previous = Editor.new(config, {})
assert(previous.desired == Look.upgrade(stored[secondKey]))
previous:open(me)
assert(previous.draft.trousers == previous.draft.outfit and previous.draft.ringR5 == 1)
previous:set("ringR5", 4)
previous:save()
assert(stored[thirdKey] == previous.desired and Look.decode(stored[thirdKey]).ringR5 == 4)
assert(stored[secondKey] == "76DJm65qVVXVjOOceHF2" and stored[oldKey] == "1113121165566222")
stored[secondKey] = nil
stored[oldKey], stored[previous.key] = "1113121165566229", nil
assert(not Editor.new(config, {}).desired)
stored[oldKey] = nil
local editor = Editor.new(config, {})
local devices = require("tests.devices").new(7)
local client = setmetatable({
    style = require("games.linden.client"), game = Game, editor = editor, session = session,
    voice = Voice.new(devices),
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

-- Use the actual shop strip and shortcut. The salon and item grid keep their own controls.
do
    local actual = Look.encode(Look.neutral())
    editor:prepare(actual)
    editor.mode = "tailor"
    editor:select(5)
    local bar = assert(editor:layout().roles)
    click(bar, 0.96)
    assert(editor.role == 1 and editor.draft.headwear == 26 and editor.preview.zoom == 0)
    press(string.byte("T"))
    assert(editor.role == 2 and editor.draft.armwear == 18)
    step({key = string.byte("T"), shift = true})
    assert(editor.role == 1)
    click(bar, 0.03)
    assert(not editor.role and Look.encode(editor.draft) == actual)
    click(bar)
    local l = editor:layout()
    assert(l.gallery and editor.picker:chosen() == 0)
    click(l.groups[2])
    click(editor:layout().rows[1])
    assert(editor.picker:chosen() == 11 and not editor.role)
    press(key.escape)
    assert(not editor.picker and Look.encode(editor.draft) == actual)
    press(string.byte("G"))
    press(string.byte("E"))
    press(key.right)
    assert(editor.picker:chosen() == 11)
    press(key.enter)
    assert(editor.role == 11 and not editor.picker)
    press(string.byte("G"))
    assert(editor.picker.group == 2 and editor.picker.index == 1)
    press(string.byte("R"))
    click(editor:layout().save)
    assert(not editor.role and Look.encode(editor.draft) == actual)
    editor:browse(1)
    assert(not editor:layout().roles)
    press(string.byte("T"))
    assert(not editor.role and editor.picker)
    editor:cancel()
    editor:cancel()
    assert(not editor.active)
end

local function swatch(row, index)
    step({x = row.x + row.radius + 3 + row.gap * (index - 1), y = row.cy, click = true})
end

local function checkRows(layout)
    local last = layout.sections[#layout.sections]
    local bottom = last and last.y + last.h or layout.slot.y + layout.slot.h
    for _, row in ipairs(layout.rows) do
        assert(row.top >= bottom and row.y + row.h <= (layout.note or layout.footer), row.id)
        local label = row.beside
        assert(label and label.x + label.w < row.x or row.y - row.top > layout.fontSize, row.id)
        assert(row.h > layout.fontSize, row.id)
        bottom = row.y + row.h
    end
end

-- Follow the two rows of buttons to a page of the face and return its layout.
local function facePage(area, title)
    for _, label in ipairs({area, title}) do
        for _, button in ipairs(editor:layout().sections) do
            if button.label == label then click(button) break end
        end
    end
    local entry = Catalog.rows(3, editor.section)
    assert(entry.area == area and entry.title == title)
    return editor:layout()
end

-- Every page stays readable and reaches both ends of its sliders.
local function facePages()
    local before, count = Look.encode(editor.draft), 0
    for section = 1, Catalog.sectionCount(3) do
        local entry = Catalog.rows(3, section)
        local layout = facePage(entry.area, entry.title)
        assert(editor.section == section and math.abs(editor.preview.player.yaw - (entry.turn or 0)) < 1e-6)
        checkRows(layout)
        for _, row in ipairs(layout.rows) do
            if row.kind == "slider" then
                count = count + 1
                click(row, 0.99)
                assert(editor.draft[row.id] == Look.limits[row.id], row.id)
                click(row, 0.01)
                assert(editor.draft[row.id] == 1, row.id)
                press(key.right)
                assert(editor.draft[row.id] == 1 + 1/16, row.id)
                press(string.byte("R"))
                assert(editor.draft[row.id] == (Face.neutral[row.id] or (Look.limits[row.id] + 1) / 2), row.id)
            end
        end
    end
    assert(count == #Face.fields + #Face.refined)
    editor:replace(Look.decode(before))
end

local function makeup()
    local first = Catalog.sectionCount(3) - 6
    assert(Catalog.rows(3, first).title == "Schatten" and Catalog.rows(3, first + 6).title == "Motive")
    local painted = {}
    for section = first, first + 6 do
        local layout = facePage("Make-up", Catalog.rows(3, section).title)
        assert(editor.section == section and editor.preview.player.yaw == 0)
        for _, row in ipairs(layout.rows) do
            if row.id ~= "freckles" then
                assert(not painted[row.id] and row.label and (row.names or row.options) == Cosmetics.labels[row.id])
                painted[row.id] = true
                editor:set(row.id, 1)
                click(row, 0.03)
                assert(editor.draft[row.id] == Look.limits[row.id], row.id)
            end
        end
    end
    for field in pairs(Cosmetics.labels) do assert(painted[field], field) end
    local before = Look.encode(editor.draft)
    press(string.byte("F"))
    local visible = Look.decode(editor.preview:selection(editor.draft, true))
    for field in pairs(Cosmetics.labels) do assert(visible[field] == Look.limits[field], field) end
    assert(editor.preview.clear and Look.encode(editor.draft) == before)
    press(string.byte("F"))
    -- Shadow, liner and lashes come off one by one.
    for title, field in pairs({Schatten = "eyeshadow", Liner = "eyeliner", Wimpern = "lashes"}) do
        local row = facePage("Make-up", title).rows[1]
        step({x = row.cx, y = row.cy, right = true})
        assert(editor.draft[field] == 1)
        for other in pairs(Cosmetics.labels) do assert(other == field or editor.draft[other] == visible[other], other) end
        editor:set(field, Look.limits[field])
    end
    facePage("Make-up", "Motive")
    press(string.byte("R"))
    press(string.byte("E"))
    assert(editor.draft.facePaint == 1 and editor.section == 1)
    -- A style brings the pigment it needs, but never replaces a chosen one.
    for style, base in pairs(Cosmetics.needs) do
        local field, pigment = unpack(base)
        for before = 1, 2 do
            local look = Look.neutral()
            look[field] = before
            Dressing.set(look, style, 2)
            assert(look[style] == 2 and look[field] == (before == 1 and pigment or 2), style)
        end
    end
    -- The dice change one section alone.
    editor:focus(first + 3)
    local kept = Look.decode(Look.encode(editor.draft))
    for _ = 1, 10 do editor:randomize() end
    for _, field in ipairs(Look.fields) do
        assert(field == "lipstick" or field == "lipStyle" or editor.draft[field] == kept[field], field)
    end
    editor:focus(1)
end

-- Exercise both ends of every picker and verify that no other slot changed.
local function chooseType(section)
    local place = editor:layout().gear[Slots.of(section).index]
    if not place.selected then
        click(place)
        if editor.picker then press(key.escape) end
    end
    for _, area in ipairs(editor:layout().sections) do
        if area.target == section then click(area) end
    end
    assert(editor.section == section and not editor.picker)
end

local function wardrobe()
    local style, seen = Layout.new(5), {}
    local originalDraft = Look.encode(editor.draft)
    local order = {}
    for _, slot in ipairs(Slots) do
        for _, section in ipairs(slot) do order[#order + 1] = section end
    end
    assert(#order == Catalog.sectionCount(5) and #style.angles == 0)
    for _, section in ipairs(order) do
        chooseType(section)
        local layout = Layout.new(5, section)
        -- Exercise the last visible choice, even when storage reserves an extra value.
        local random = math.random
        math.random = function(low, high) return high or low end
        editor:randomize()
        math.random = random
        assert(Look.valid(Look.encode(editor.draft)), section)
        editor.draft = Look.decode(originalDraft)
        assert(layout.fontSize >= 12, "unreadable wardrobe labels")
        assert(editor.section == section and editor.row == 1)
        for i, entry in ipairs(layout.rows) do
            local prerequisite = {shoePattern = {"shoeCut", 257}, boxerPattern = {"bottom", 176}, dressGraphic = {"dress", 120}}
            local lining = Materials.lined[entry.id]
            if lining then
                assert(Materials.foundation[lining.slot], entry.id)
                editor.draft.body = 2
            end
            local cut = prerequisite[entry.id] or lining and {lining.slot .. "Cloth", 14}
            local first = layout.rows[1].id
            if i > 1 and not Catalog.rows(5, section).pieces and Slots.empty(editor.draft, first) then
                local shown = editor:layout()
                assert(#shown.rows == 1 and shown.empty, entry.id)
                Dressing.set(editor.draft, first, first == "mascotHead" and 4 or 2)
            end
            if cut then
                for _, shown in ipairs(editor:layout().rows) do assert(shown.id ~= entry.id, entry.id) end
                editor.draft[cut[1]] = cut[2]
                if entry.id == "braHipCover" then
                    for _, shown in ipairs(editor:layout().rows) do assert(shown.id ~= entry.id, entry.id) end
                    editor.draft.bra = 288
                end
            end
            local before = Look.encode(editor.draft)
            local shown = editor:layout()
            assert(shown.fontSize >= 12, "unreadable choices")
            checkRows(shown)
            local position
            for index, row in ipairs(shown.rows) do
                if row.id == entry.id then position = index break end
            end
            local row = shown.rows[assert(position, entry.id)]
            local choices = Clothing.labels[row.id] or row.id:match("Cloth$") and Materials.names
                or lining and Materials.covers[lining.half] or Materials.stages
            if row.id == "shoePair" then
                seen.shoeCut, seen.shoes, choices = true, true, Dressing.pairs
            elseif row.id == "stockingLength" then
                seen.stockings, choices = true, Dressing.lengths
            elseif row.id == "shirt" then
                seen.outfit, choices = true, Dressing.shirts
            elseif row.id == "suit" then
                seen.swim, choices = true, Dressing.suits
            elseif row.id == "foundation" then
                seen.bra, choices = true, Dressing.bras
            elseif row.id == "trouserCut" then
                seen.bottom, choices = true, Dressing.bottoms
            end
            assert(not seen[row.id] and row.count == (row.steps and #choices or Look.limits[row.id] or #choices))
            seen[row.id] = true
            local value = Dressing.value(editor.draft, row.id)
            if row.kind == "swatches" then
                assert(row.id == "dye" or row.id == "pants" or row.id == "shoeAccent" or row.id:match("Color$"))
                swatch(row, row.count)
                assert(editor.draft[row.id] == row.count)
                swatch(row, 1)
                assert(editor.draft[row.id] == 1)
                swatch(row, value)
            elseif row.kind == "slider" then
                assert(row.options == Materials.stages)
                click(row, 0.99)
                assert(Dressing.value(editor.draft, row.id) == row.count)
                -- Thin underwear adds its lining below, so the slider can move.
                click(editor:layout().rows[position], 0)
                assert(Dressing.value(editor.draft, row.id) == 1)
            else
                assert(row.kind == "stepper" and row.options == choices, row.id)
                for n = 1, row.count do
                    if n == 1 then click(row, 0.96) else press(key.right) end
                    assert(editor.row == position and Dressing.value(editor.draft, row.id) == (value + n - 1) % row.count + 1)
                end
            end
            if row.id == "coat" then
                editor.draft = Look.neutral()
                editor:set("coat", 54)
                local l = editor:layout()
                local button, zoom = l.closure, l.zoom
                assert(button and button.label == "Jacke schließen" and button.x > 0)
                assert(button.x + button.w < zoom.x or button.y + button.h < zoom.y)
                click(button)
                assert(editor:layout().closure.label == "Jacke öffnen" and editor.draft.coatClosure == 2)
                press(string.byte("V"))
                assert(editor.draft.coatClosure == 1)
                press(string.byte("Z"))
                assert(editor.draft.coatClosure == 2)
                editor:set("coat", 60)
                assert(not editor:layout().closure and editor.draft.coatClosure == 1)
                seen.coatClosure = true
            end
            if cut then editor.draft[cut[1]] = Look.decode(originalDraft)[cut[1]] end
            if section >= 3 and section <= 7 and not cut then assert(Look.encode(editor.draft) == before, row.id) end
            editor.draft = Look.decode(originalDraft)
        end
    end
    for field in pairs(Clothing.labels) do assert(seen[field], field) end
    assert(seen.dye and seen.pants)
    assert(#editor.history.past == 40)
    -- Q and E walk around the figure and wrap from the shoes to the head.
    chooseType(4)
    press(string.byte("E"))
    assert(Slots.of(editor.section).name == "Kopf")
    press(string.byte("Q"))
    assert(editor.section == 4)
    press(string.byte("Q"))
    assert(editor.section == 29)
    chooseType(7)
    assert(editor.section == 7 and editor.preview.zoom == 1)
    press(key.up)
    assert(editor.row == 5)
    step({key = string.byte("A"), wheel = -1})
    local yaw, zoom = editor.preview.player.yaw, editor.preview.zoom
    press(key.right)
    local right = Look.encode(editor.draft)
    assert(editor.draft.ringR5 == Look.decode(originalDraft).ringR5 % Look.limits.ringR5 + 1)
    press(string.byte("1"))
    assert(editor.section == 6 and math.sin(editor.preview.player.yaw) < 0)
    press(key.right)
    local both = Look.encode(editor.draft)
    assert(editor.draft.ringL1 == Look.decode(originalDraft).ringL1 % Look.limits.ringL1 + 1)
    click(style.tabs[3])
    assert(Catalog.rows(3, editor.section).area == "Nase" and not editor.preview.view)
    click(style.tabs[5])
    assert(editor.section == 6)
    click(style.undo)
    assert(Look.encode(editor.draft) == right)
    press(string.byte("Z"))
    assert(editor.section == 7 and editor.row == 5 and math.sin(editor.preview.player.yaw) > 0)
    assert(editor.preview.player.yaw == yaw and editor.preview.zoom == zoom)
    assert(Look.encode(editor.draft) == originalDraft)
    press(string.byte("Y"))
    click(style.redo)
    assert(Look.encode(editor.draft) == both and editor.section == 6 and editor.row == 1)
    press(string.byte("F"))
    assert(not editor.preview.clear and editor.picker and editor.picker.wardrobe)
    press(key.escape)
    assert(not editor.picker and Look.encode(editor.draft) == both)
    local saved = Look.decode(both)
    click(style.random)
    assert(editor.preview.zoom == 0 and editor.section == 6)
    for field, value in pairs(saved) do
        if not seen[field] then assert(editor.draft[field] == value, field) end
    end
    local rolled = Look.encode(editor.draft)
    assert(rolled ~= both)
    local thumb = Layout.new(5, 6).rows[1]
    step({x = thumb.cx, y = thumb.top + 2, click = true})
    assert(editor.preview.zoom == 1 and Look.encode(editor.draft) == rolled)
    click(style.undo)
    assert(Look.encode(editor.draft) == both)
end

-- Labels focus the camera without editing. Hidden layers must return in the full-length view.
local function closeups()
    press(string.byte("K"))
    step({key = key.tab, shift = true})
    assert(editor.page == 5)
    editor.draft = Look.neutral()
    editor.draft.jacket, editor.draft.gloves = 3, 2
    local before = Look.encode(editor.draft)
    local function inspect(section, i)
        chooseType(section)
        local row = editor:layout().rows[i]
        step({x = row.cx, y = row.top + 2, click = true})
        local preview = editor.preview
        assert(preview.zoom == 1 and editor.row == i and #editor.history.past == 0)
        local near = Look.decode(preview:selection(editor.draft, false))
        assert((section == 1 or preview.notice) and Look.encode(editor.draft) == before)
        press(key.space)
        assert(preview:selection(editor.draft, false) == before and not preview.notice)
        return near
    end
    assert(inspect(1, 1).jacket == 3)
    assert(inspect(28, 1).trousers == Look.limits.trousers)
    assert(inspect(33, 1).hair == 9)
    local feet = inspect(29, 1)
    assert(feet.shoes == Look.limits.shoes and feet.trousers == Look.limits.trousers)
    assert(inspect(6, 2).gloves == 1 and inspect(7, 4).gloves == 1)
    editor.draft.jacket, editor.draft.coat, editor.draft.stockings = 1, 4, 23
    before = Look.encode(editor.draft)
    assert(inspect(1, 1).coat == 1 and inspect(8, 1).coat == 1)
    assert(inspect(14, 2).stockings == 9 and editor.draft.stockings == 23)
    editor.draft.outfit, editor.draft.top, editor.draft.briefs = 4, 53, 14
    before = Look.encode(editor.draft)
    local briefs = inspect(13, 1)
    assert(briefs.briefs == 14 and briefs.stockings == 1 and briefs.trousers == 8)
    assert(briefs.outfit == 8 and briefs.top == 1 and briefs.coat == 1 and briefs.bra == 3)
    editor.draft.bra = 6
    before = Look.encode(editor.draft)
    assert(inspect(13, 2).bra == 6 and inspect(18, 1).top == 53)
    click(Layout.new(5).cancel)
    assert(not editor.active and not next(stored) and #sent == 0 and me.state.look == original)
end

-- Every place reaches its own catalogue and all its categories without changing the draft.
local function equipment()
    editor:select(5)
    local slots = editor:layout().gear
    assert(#slots == 20 and #Slots == 20 and slots[11].y == slots[1].y and slots[11].x > slots[1].x)
    assert(slots[10].x == slots[1].x and slots[20].x == slots[11].x and slots[20].y == slots[10].y)
    local code = Look.encode(editor.draft)
    for i, slot in ipairs(slots) do
        local place = editor:layout().gear[i]
        if place.title and not place.selected then
            click(slot)
            assert(not editor.picker and Slots.of(editor.section) == slot.slot, slot.slot.name)
        end
        assert(not place.field or editor:layout().gear[i].selected)
        click(slot)
        assert(Slots.of(editor.section) == slot.slot)
        local picker = assert(editor.picker, slot.slot.name)
        assert(not slot.field or picker.catalogue.field == slot.field, slot.slot.name)
        for _ = 2, picker.related and #picker.related or 1 do
            local previous = editor.section
            press(key.tab)
            assert(editor.section ~= previous and Slots.of(editor.section) == slot.slot)
            assert(editor.picker.catalogue.field == Catalog.rows(5, editor.section)[1][1])
        end
        press(key.escape)
        assert(Look.encode(editor.draft) == code and not editor.picker)
    end
end

-- Old outfits may contain a hat under the animal head. Replacing it leaves the suit intact.
local function sharedHead()
    local Costumes = require("games.linden.character.costumes")
    for _, field in ipairs({"hat", "headwear"}) do
        for suit = 17, 19 do
            local old = Look.neutral()
            old.costume, old[field] = suit, 2
            local code = Look.encode(old)
            local look = Look.decode(code)
            assert(Costumes.head(look) == suit and Dressing.value(look, field) == 1)
            assert(Look.encode(look) == code)
            Dressing.set(look, field, 2)
            assert(not Costumes.head(look) and look[field] == 2 and look.costume == suit)
            Dressing.set(look, "mascotHead", 1)
            assert(Costumes.head(look) == suit and look[field] == 1)
            Dressing.set(look, "mascotHead", 4)
            Dressing.set(look, "costume", 1)
            assert(Costumes.head(look) == 18 and look[field] == 1)
            Dressing.set(look, field, 2)
            assert(not Costumes.head(look) and look[field] == 2)
        end
    end
end
sharedHead()

-- Drive the closet through input events, including the full outfit under the preview.
local function fitting()
    local Closet = require("games.linden.closet")
    local look = Look.neutral()
    look.costume, look.socks, look.shoeCut, look.shoes = 17, 2, 17, 4
    local saved = Look.encode(look)
    editor.profile, editor.closet = {code = saved}, Closet.from(saved)
    press(string.byte("P"))
    local rack, preview = editor.rack, editor.preview
    assert(rack and preview.zoom == 0)
    local gear = editor:layout().gear
    assert(gear[1].title == Clothing.labels.costume[17])
    for i, view in pairs({[19] = "socks", [20] = "feet"}) do
        click(gear[i])
        local l = editor:layout()
        assert(rack.slot == Slots[i] and #l.cards == 1 and rack:wears(rack.items[1]))
        click(l.cards[1])
        assert(not rack:wears(rack.items[1]) and not editor:layout().gear[i].title)
        click(l.cards[1])
        assert(Look.encode(editor.draft) == saved and preview.view == view and preview.zoom == 1)
    end
    click(gear[19])
    preview:frame("socks", editor.draft)
    local close = Look.decode(preview:selection(editor.draft, false))
    assert(close.socks == 2 and close.costume == 1 and close.shoeCut == 1)
    local layout = editor:layout()
    assert(layout.zoom.x > 0 and layout.zoom.x + layout.zoom.w < layout.stage)
    click(layout.zoom, 0.75)
    assert(preview.zoom == 0 and preview:selection(editor.draft, false) == saved)
    click(layout.zoom, 0.25)
    assert(preview.zoom == 1 and Look.encode(editor.draft) == saved)
    press(string.byte("P"))
    assert(not editor.active and #sent == 0 and me.state.look == original)
    local jacket = Look.neutral()
    jacket.coat, jacket.top, jacket.outfit = 79, 23, 8
    editor.profile.code = Look.encode(jacket)
    editor.closet = Closet.from(editor.profile.code)
    press(string.byte("P"))
    assert(editor.rack and editor:layout().closure.label == "Jacke schließen")
    press(string.byte("V"))
    assert(editor.draft.coatClosure == 2 and editor.draft.top == 23)
    click(editor:layout().closure)
    assert(Look.encode(editor.draft) == editor.profile.code)
    press(string.byte("P"))
    me.state.duty = 1
    press(string.byte("P"))
    assert(editor.sheet and not editor.rack and not editor:layout().gear and not editor:layout().closure)
    press(string.byte("F"))
    assert(not editor.picker)
    press(string.byte("P"))
    me.state.duty = nil
    editor.profile = nil
end

-- Exercise real hit boxes, trial history and the independent selection behind an open jacket.
local function gallery()
    local function family(name)
        for _, button in ipairs(editor:layout().groups) do
            if not button.related and button.name == name then return click(button) end
        end
        error("Missing garment category " .. name)
    end
    press(string.byte("K"))
    editor.draft = Look.neutral()
    editor.draft.jacket, editor.draft.swimTop = 3, 5
    equipment()
    editor:select(5, 8)
    local original = Look.encode(editor.draft)
    press(string.byte("F"))
    local page = editor:layout()
    assert(editor.picker and page.rows[1].image.h > 55)
    local top = editor.picker.ids[2]
    click(page.rows[2])
    assert(editor.picker.draft.top == top and editor.picker.draft.jacket == 3)
    press(string.byte("R"))
    assert(editor.picker.draft.top == 1)
    press(string.byte("Z"))
    assert(editor.picker.draft.top == top and Look.encode(editor.draft) == original)
    press(key.escape)
    assert(not editor.picker and Look.encode(editor.draft) == original)
    click(editor:layout().rows[1])
    press(key.right)
    click(editor:layout().save)
    assert(editor.draft.top == top and editor.draft.swimTop == 5)
    local gear = editor:layout().gear
    assert(#gear == 20 and gear[4].field == "jacket" and gear[7].field == "swimTop")
    local first = gear[4]
    click(first)
    assert(editor.section == 19 and not editor.picker and editor.preview.view == "jacket")
    editor.preview.zoom, editor.preview.player.yaw = 0.23, 1.04
    local view = editor.preview.view
    click(first)
    assert(editor.picker.current == 2)
    click(editor:layout().groups[1])
    assert(editor.section == 9 and editor.picker.catalogue.field == "coat")
    press(key.escape)
    assert(editor.preview.view == view and editor.preview.zoom == 0.23 and editor.preview.player.yaw == 1.04)
    step({x = first.x+first.w-8, y = first.y+7, click = true})
    assert(editor.draft.jacket == 1 and editor.draft.top == top and editor.draft.swimTop == 5)
    press(string.byte("Z"))
    assert(editor.draft.jacket == 3)
    click(gear[5])
    click(gear[5])
    assert(editor.picker.current == 1)
    for _, name in ipairs({"Dienst", "Hemden", "Blusen", "Pullis", "Crops"}) do
        family(name)
        click(editor:layout().rows[1])
        assert(editor.picker.draft.top == editor.picker.ids[1] and editor.picker.draft.swimTop == 5)
    end
    assert(editor.picker.draft.top == 5 and editor.picker.draft.swimTop == 5)
    press(key.escape)
    click(gear[6])
    press(key.right)
    press(key.right)
    press(key.enter)
    assert(editor.draft.vest == 3)
    step({x = gear[6].x + 5, y = gear[6].cy, right = true})
    assert(editor.draft.vest == 1 and editor.draft.top == top)
    click(gear[18])
    family("Strumpfhosen")
    click(editor:layout().rows[2])
    press(key.enter)
    assert(editor.draft.stockings == 23 and editor.draft.socks == 1)
    editor:select(5, 8)
    click(editor:layout().rows[3])
    local families = editor:layout()
    assert(#families.groups > 5 and families.groups[#families.groups].y < families.rows[1].y)
    click(families.groups[3])
    assert(editor.picker.group == 3 and #editor.picker.ids == 8)
    press(string.byte("E"))
    assert(editor.picker.group == 4)
    press(string.byte("Q"))
    press(key.right)
    assert(editor.picker:chosen() == editor.picker.ids[1])
    press(key.enter)
    assert(editor.draft.topPrint > 1)
    press(key.escape)
    assert(not editor.active and #sent == 0)
end

closeups()
for _, bounds in ipairs({{560, 420}, {640, 480}, {1280, 800}, {1920, 1080}}) do
    width, height = unpack(bounds)
    gallery()
    fitting()
    press(string.byte("K"))
    assert(editor.active and not client.quit)
    local layout = Layout.new(1)
    click(layout.rows[1], 0.75)
    assert(editor.template == 2 and me.state.look == original)
    press(string.byte("Z"))
    assert(editor.template == 1 and Look.encode(editor.draft) == original)
    press(string.byte("Y"))
    assert(editor.template == 2)
    click(layout.rows[1], 0.10)
    assert(Look.encode(editor.draft) == original)
    click(layout.rows[2], 0.75)
    click(layout.rows[3], 0.85)
    assert(editor.draft.body == 2 and editor.draft.profile == 3 and me.state.look == original)
    swatch(layout.rows[5], 6)
    assert(editor.draft.skin == 6)
    click(layout.tabs[2])
    click(Layout.new(2).rows[1], 0.99)
    assert(editor.draft.height == 9 and editor.preview.zoom == 0)
    local bust = Layout.new(2).rows[5]
    click(bust, 0.99)
    assert(editor.draft.bust == 9)
    press(key.left)
    assert(editor.draft.bust == 8 + 15/16)
    press(string.byte("Z"))
    assert(editor.draft.bust == 9)
    step({x = bust.cx, y = bust.cy, right = true})
    assert(editor.draft.bust == 4)
    local details = Layout.new(2, 2)
    click(details.sections[2])
    assert(editor.preview.view == "proportions" and editor.preview.zoom == 1)
    click(details.rows[1], 0.99)
    click(details.rows[4], 0.01)
    assert(editor.draft.bustL == 5 and editor.draft.bustR == 3)
    assert(editor.draft.liftL == 3 and editor.draft.liftR == 1)
    click(details.undo)
    assert(editor.draft.bustL == 5 and editor.draft.liftR == 3)
    step({x = details.rows[1].cx, y = details.rows[1].cy, right = true})
    assert(editor.draft.bustL == 3 and editor.draft.height == 9)
    local shape = Layout.new(2, 3)
    click(shape.sections[3])
    assert(editor.section == 3 and editor.preview.zoom == 0)
    for i, key in ipairs({"fullness", "belly", "hipWidth", "glutes", "thighSize", "thighGap", "calfSize", "armSize"}) do
        click(shape.rows[i], 0.99)
        assert(editor.draft[key] == 9 and editor.draft.height == 9)
        press(string.byte("R"))
        assert(editor.draft[key] == 5)
    end
    click(shape.sections[1])
    click(layout.tabs[3])
    local face = Layout.new(3)
    assert(editor.page == 3 and face.rows[5].y + face.rows[5].h <= face.footer)
    facePages()
    makeup()
    local prior = Look.encode(editor.draft)
    click(face.rows[1], 0.01)
    assert(editor.draft.shape == 1)
    step({x = width + 15, drag = true})
    assert(editor.draft.shape == 9)
    click(face.undo)
    assert(Look.encode(editor.draft) == prior)
    click(face.redo)
    assert(editor.draft.shape == 9)
    step({x = face.rows[1].cx, y = face.rows[1].cy, right = true})
    assert(editor.draft.shape == 5)
    local nose = facePage("Nase", "Rücken")
    local section = editor.section
    click(nose.rows[1], 0.99)
    assert(editor.draft.bridge == 7)
    press(string.byte("R"))
    assert(editor.draft.bridge == 4)
    press(string.byte("Q"))
    assert(editor.section == section - 1)
    click(face.angles[2])
    assert(editor.preview.player.yaw == math.pi * 0.5)
    editor:set("hat", 2)
    editor:set("mask", 3)
    editor:set("earL", 4)
    local before = Look.encode(editor.draft)
    click(face.angles[3])
    local visible = Look.decode(editor.preview:selection(editor.draft, true))
    assert(visible.glasses == 1 and visible.hair == 9 and visible.beard == 1 and visible.beardCut == 1)
    assert(visible.hat == 1 and visible.mask == 1 and visible.earL == 1)
    assert(editor.preview:selection(editor.draft, false) == before and Look.encode(editor.draft) == before)
    press(string.byte("F"))
    assert(not editor.preview.clear)
    local saved = Look.decode(before)
    click(face.random)
    local rolled = Look.encode(editor.draft)
    assert(rolled ~= before)
    click(face.undo)
    assert(Look.encode(editor.draft) == before)
    click(face.redo)
    assert(Look.encode(editor.draft) == rolled)
    for _, field in ipairs({"profile", "skin", "age", "body", "height", "build", "fitness", "hair",
                           "beard", "beardCut", "beardColor", "color"}) do
        assert(editor.draft[field] == saved[field], field)
    end
    Catalog.each(5, function(field) assert(editor.draft[field] == saved[field], field) end)
    step({x = 30, y = 100, click = true})
    local yaw = editor.preview.player.yaw
    step({dx = 90, drag = true, wheel = -4})
    assert(editor.preview.player.yaw ~= yaw and editor.preview.zoom < 1)
    press(key.tab)
    assert(editor.page == 4 and editor.preview.zoom == 1)
    press(string.byte("Z"))
    assert(editor.page == 3 and editor.section == section - 1 and Look.encode(editor.draft) == before)
    press(string.byte("Y"))
    assert(editor.page == 4 and Look.encode(editor.draft) == rolled)
    local style = Layout.new(4)
    editor:set("hair", 1)
    editor:set("beard", 2)
    click(style.rows[1], 0.01)
    assert(editor.draft.hair == Look.limits.hair)
    assert(#editor.history.future == 0)
    click(style.zoom, 0.25)
    assert(editor.preview.zoom == 1)
    click(style.sections[2])
    style = editor:layout()
    click(style.rows[1], 0.99)
    assert(editor.draft.beard == 3)
    click(style.tabs[5])
    assert(editor.page == 5 and editor.preview.zoom == 0)
    wardrobe()
    editor:set("glasses", 2)
    editor:set("outfit", 1)
    chooseType(31)
    click(editor:layout().rows[1], 0.97)
    assert(editor.draft.glasses == 3 and editor.preview.zoom == 1)
    chooseType(1)
    click(editor:layout().rows[1], 0.97)
    assert(editor.draft.outfit == 4 and editor.preview.zoom == 0)
    press(key.space)
    assert(editor.preview.zoom == 1)
    focus = false
    press(key.enter)
    assert(editor.active)
    focus = true
    click(style.random)
    assert(Look.valid(Look.encode(editor.draft)))
    click(layout.tabs[1])
    local previousDraft = Look.encode(editor.draft)
    click(layout.random)
    click(layout.undo)
    assert(Look.encode(editor.draft) == previousDraft)
    click(layout.rows[1], 0.75)
    click(layout.redo)
    assert(editor.template == 2 and #editor.history.future == 0)
    press(key.escape)
    assert(not editor.active and not client.quit and not next(stored) and #sent == 0)
end

press(string.byte("K"))
assert(#editor.history.past == 0)
press(key.tab)
press(key.tab)
editor:set("headOval", 5)
press(key.down)
press(key.left)
assert(editor.draft.headOval == 5 - 1/16)
press(string.byte("R"))
assert(editor.draft.headOval == 1)
press(string.byte("Q"))
press(key.right)
assert(editor.draft.facePaint == Look.decode(original).facePaint % Look.limits.facePaint + 1)
press(key.left)
press(key.tab)
press(key.tab)
assert(Slots.of(editor.section).name == "Oberteil")
chooseType(7)
press(key.up)
press(key.right)
assert(editor.draft.ringR5 == Look.decode(original).ringR5 % Look.limits.ringR5 + 1)
local changed = Look.encode(editor.draft)
press(key.enter)
assert(stored[editor.key] == changed and sent[1] == "ch:" .. changed and #sent[1] <= 33 and not editor.active)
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
assert(not editor.active and editor.failure)
press(string.byte("K"))
editor:sync({closed = true})
assert(not editor.active)
press(key.escape)
assert(client.quit)
input, storage, window.size, window.focused = previousInput, previousStorage, size, focused
