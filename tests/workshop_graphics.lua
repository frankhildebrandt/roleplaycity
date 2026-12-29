local Workshop = require("games.linden.workshop")
local Document = require("games.linden.workshop.document")
local Layout = require("games.linden.workshop.ui.layout")
local file = "build/workshop-test-" .. tostring(clock.now()):gsub("%.", "") .. ".lua"
assert(not io.open(file, "r"))
local function write(text)
    local stream = assert(io.open(file, "wb"))
    assert(stream:write(text))
    assert(stream:close())
end
write(Document.new({}).text)
local editor = Workshop.new(true, file)
local v = editor.view
local x, y = editor.ui:stageWidth() * 0.5, 410
local click, pressed, command, wheel, shift
window.focused = function() return true end
input.position = function() return x, y end
input.pressed = function(code) return code == pressed end
input.down = function(code) return shift and code == key.shift or false end
input.command = function() return command end
input.mouse = function() return false end
input.clicked = function(id) return click and id == 0 end
input.wheel = function() return wheel or 0 end

local function frame(name)
    editor:frame(1 / 60, name and "build/" .. name .. ".png")
    click, pressed, command, wheel = nil, nil, nil, nil
end
local function press(code, name, modifier)
    pressed, command = type(code) == "string" and string.byte(code) or code, modifier
    frame(name)
end
local function at(px, py, name)
    x, y, click = px, py, true
    frame(name)
end
local function button(id)
    local box = assert(Layout.new(v)[id])
    at(box.cx, box.cy)
end

frame()
frame("bauansicht")
assert(v.valid and v.x == 1303 and v.z == -2406, tostring(v.reason or "Cursor drift"))
-- Pick up the tabletop height, save the cup, then move it without losing its lift.
local function testTable()
    local px, py = x, y
    local distance, pitch = editor.camera.distance, editor.camera.pitch
    editor.camera.distance, editor.camera.pitch = 3, 1.48
    editor:choose("bistrotisch")
    at(x, y)
    assert(v.count == 1 and not v.error, v.message)
    editor:choose("cappuccino")
    press("T")
    local lift = v.lift
    assert(math.abs(lift - 0.779) < 0.001 and not v.error, tostring(lift))
    press("R")
    assert(math.abs(v.lift - lift - 0.1) < 0.001)
    press("F")
    shift = true
    press("F")
    assert(math.abs(v.lift - lift + 0.01) < 0.001)
    press("R")
    shift = false
    at(x, y)
    assert(v.count == 2 and math.abs(editor.project.doc.rows[2].lift - lift) < 0.001)
    press("S", nil, true)
    assert(math.abs(Document.open(nil, file).rows[2].lift - lift) < 0.001)
    press("0")
    assert(v.lift == 0)
    button("select")
    at(editor.ui:stageWidth() / 2, 410)
    assert(v.mode == "move" and editor.moving.shape.id == "cappuccino")
    press("G")
    at(x + 33, y)
    local cup = editor.project.doc.rows[2]
    assert(v.mode == "select" and math.abs(cup.lift - lift) < 0.001 and cup.x > 1303)
    press("G")
    x, y = px, py
    editor.camera.distance, editor.camera.pitch = distance, pitch
    write(Document.new({}).text)
    editor.project.doc = Document.open(nil, file)
    editor:changed()
    editor:choose("bank")
    frame()
end
testTable()

press("Q")
assert(v.yaw == 15)
at(x, y)
assert(v.dirty and v.count == 1 and editor.project.doc.rows[1].yaw == 15)
press(key.f3, "kollisionen")
assert(v.hitboxes and not v.valid)
at(x, y)
assert(v.count == 1 and v.error)
press(key.f5)
assert(not v.error and v.dirty and v.count == 1, v.message)
button("select")
at(editor.ui:stageWidth() / 2, 410)
assert(v.mode == "move")
at(x + 115, y + 40)
assert(v.mode == "select" and v.count == 1 and editor.project.doc.rows[1].x > 1304)
press(key.backspace)
assert(v.count == 0)
press("Z")
assert(v.count == 1)
press("Y")
assert(v.count == 0)
press("Z")
press("S", "bauplan", true)
assert(not v.dirty and #Document.open(nil, file).rows == 1)
press(key.tab, "baukarte")
assert(editor.map.active)
press(key.right)
press(key.down)
press(key.enter)
assert(not editor.map.active and v.location:find("Fichtenrain"))
button("place")
x, y = 325, 360
press(key.f3)
press("H", "bauhilfe")
press(key.escape)
window.resize(800, 540)
frame("bauen-klein")
press(key.f5)
assert(not v.error, v.message)
press("Z")
assert(v.dirty)
write("return {")
press(key.f5)
assert(v.error and v.dirty)
press("S", nil, true)
assert(v.error and v.dirty)
press(key.escape)
assert(not editor.done)
press(key.escape)
assert(editor.done)
editor.done, editor.packID = nil, "tiedje"
press(key.f5)
assert(not editor.packages.bridge and editor.packages.preview)
editor.camera:travel(editor.packages.preview.target.anchor)
editor.camera.distance = 6
press(key.enter, "bau-paket")
assert(editor.showMenu and editor.packages.preview.displayed)
press(key.f5)
assert(#editor.packages.active.timers == 1)
press(key.escape)
press("X")
assert(not editor.packages.preview and #editor.scene.objects.extras == 0)
press(key.f5)
assert(editor.packages.preview and #editor.packages.active.list == 1)
assert(os.remove(file))
print("PASS workshop graphics, placement, selection, F5, save, conflict and travel")
