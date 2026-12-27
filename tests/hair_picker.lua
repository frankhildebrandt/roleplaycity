local Game = require("games.linden")
local Editor = require("games.linden.editor")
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

-- Every saved id must be reachable by its own name with either body.
local function sweep(body)
    local draft = Look.neutral()
    draft.body, draft.hat, draft.mask = body, 2, 2
    local before = Look.encode(draft)
    editor:prepare(before)
    editor:select(3)
    press("F")
    press(key.tab)
    local hair = editor:layout()
    assert(editor.preview.clear and hair.rows[1].options == Hair.labels and #hair.angles == 3)
    click(hair.rows[1])
    local picker, l = editor.picker, editor:layout()
    assert(#l.rows >= 5 and #picker.ids == #Hair.cuts and #Hair.cuts == Look.limits.hair)
    assert(l.styles[#l.styles].cy < l.previous.cy and l.previous.cy < l.rows[1].y)
    for _, row in ipairs(l.rows) do
        assert(row.h >= 25 and row.y + row.h <= l.footer and row.x + row.w <= l.w)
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
            assert(picker.draft.hair == id and picker.draft.body == body)
            local visible = Look.decode(editor.preview:selection(picker.draft, l.facial))
            assert(visible.hair == id and visible.hat == 1 and visible.mask == 1)
            assert(editor.preview.player.yaw == math.pi * 0.5)
            seen[id] = true
        end
        if picker.first + #l.rows > #Hair.cuts then break end
        local first = picker.first
        click(l.next)
        assert(picker.first > first)
    until false
    for id in ipairs(Hair.cuts) do
        press(key.down)
        assert(seen[id] and picker.draft.hair == id)
        assert(picker.first <= id and id < picker.first + picker.capacity)
    end
    assert(#picker.history.past == 40 and #editor.history.past == 0 and Look.encode(editor.draft) == before)
    click(l.cancel)
    assert(not editor.picker and editor.active and Look.encode(editor.draft) == before)
end

local function filters()
    press("F")
    local picker, l = editor.picker, editor:layout()
    for length = 0, #Hair.lengths do
        click(l.lengths[length + 1])
        for style = 0, #Hair.styles do
            click(l.styles[style + 1])
            local n = 0
            for id, cut in ipairs(Hair.cuts) do
                if (length == 0 or cut[2] == length) and (style == 0 or cut[3] == style) then
                    n = n + 1
                    assert(picker.ids[n] == id)
                end
            end
            assert(#picker.ids == n)
        end
    end
    assert(picker.draft.hair == 1 and not picker.index and #picker.history.past == 0)
    click(editor:layout().reset)
    press("Q", true)
    press("E", true)
    assert(picker.length == #Hair.lengths and picker.style == #Hair.styles)
    press(key.right)
    press(key.up)
    assert(picker.draft.hair == #Hair.cuts)
    press("3")
    assert(editor.preview.player.yaw == math.pi and editor.preview.zoom >= 0.5)
    press("1")
    assert(editor.preview.player.yaw == 0 and editor.preview.zoom == 1)
    press("2")
    step({repeatKey = key.down})
    assert(picker.draft.hair == picker.ids[1] and editor.preview.player.yaw == math.pi * 0.5)
    click(l.undo)
    assert(picker.draft.hair == #Hair.cuts)
    press("Z")
    assert(picker.draft.hair == 1 and picker.index == 1)
    press("Y")
    click(l.redo)
    assert(picker.draft.hair == 6)
    press("R")
    press(key.left)
    press(key.right)
    assert(picker.first == picker.capacity + 1)
    step({x = l.x, wheel = -0.5})
    step({x = l.x, wheel = -0.5})
    assert(picker.first == picker.capacity + 2 and editor.preview.zoom == 1)
    step({x = 40, wheel = -1})
    assert(editor.preview.zoom < 1 and picker.first == picker.capacity + 2)
    press(key.tab)
    press(key.escape)
    assert(editor.page == 4 and not editor.picker and editor.draft.hair == 1)
end

for _, bounds in ipairs({{560, 420}, {640, 480}, {1240, 780}, {1920, 1080}}) do
    width, height = unpack(bounds)
    for body = 1, Look.limits.body do sweep(body) end
    filters()
end

-- Resize both with and without the selected row on screen.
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
local function accept()
    local before = Look.encode(editor.draft)
    local count = #editor.history.past
    click(editor:layout().rows[1])
    press(key.down)
    press(key.down)
    local id = editor.picker.draft.hair
    press(key.enter)
    assert(editor.active and not editor.picker and not editor.pending and not editor.request)
    assert(#editor.history.past == count + 1 and editor.draft.hair == id)
    local after = Look.decode(before)
    after.hair = id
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

local look = Look.neutral()
look.hair = #Hair.cuts - 2
editor.profile = {code = Look.encode(look), name = "Mia Albers"}
editor:beginCreation(false)
editor.form.name, editor.form.age = "Mia Albers", "29"
editor.form:next()
editor:select(4)
local code = accept()
click(editor:layout().save)
assert(editor.pending and editor.request == "start 29 " .. code .. " Mia Albers")
editor:finish()
local player, o = Game.spawn(1, "Local"), Atlas.targets.friseur.origin
player.x = o.x - 3 * math.sin(math.rad(o.yaw))
player.z = o.z - 3 * math.cos(math.rad(o.yaw))
editor:open(player)
assert(editor.mode == "salon" and editor.page == 4)
code = accept()
press(key.enter)
assert(editor.pending and editor.request == "ch:" .. code)
editor:finish()
input, window.size, window.focused = original, size, focused
