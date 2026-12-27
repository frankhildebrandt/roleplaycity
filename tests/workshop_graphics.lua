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
local click, pressed, command, wheel
window.focused = function() return true end
input.position = function() return x, y end
input.pressed = function(code) return code == pressed end
input.down = function() return false end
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
assert(os.remove(file))
print("PASS workshop graphics, placement, selection, F5, save, conflict and travel")
