local Filters = require("games.linden.photos.filters")
local Layout = require("games.linden.photos.layout")
local Tray = require("games.linden.photos.tray")
local Panel = require("games.linden.ui.panel")
local Darkroom = require("games.linden.photos.darkroom")
local realPictures, realWindow, realInput = pictures, window, input

-- Every look has a name, a file name of its own and a place in one of the two groups.
local names, files = {}, {}
for i, look in ipairs(Filters) do
    assert(not names[look.name] and not files[look.file] and look.file:match("^[a-z%-]+$"), look.name)
    names[look.name], files[look.file] = true, true
    local group = Filters.groups[look.group]
    assert(i > group.first and i <= group.first + group.count)
    assert((look.lamp ~= nil) == (look.from ~= nil), look.name)
end
assert(Filters.groups[1].count == 6 and Filters.groups[2].count == 8)

-- Nothing overlaps or leaves the window at any size.
local width, height = 1280, 800
window = setmetatable({size = function() return width, height end}, {__index = realWindow})
local function apart(boxes)
    for i, a in ipairs(boxes) do
        assert(a.x >= -0.01 and a.y >= 0 and a.x + a.w <= width + 0.01 and a.y + a.h <= height, width)
        for j = i + 1, #boxes do
            local b = boxes[j]
            assert(a.x + a.w <= b.x + 0.01 or b.x + b.w <= a.x + 0.01 or a.y + a.h <= b.y + 0.01 or b.y + b.h <= a.y + 0.01,
                   ("%d x %d: box %d meets %d"):format(width, height, i, j))
        end
    end
end
for _, size in ipairs({{560, 420}, {849, 570}, {850, 570}, {1024, 768}, {1280, 800}, {1920, 1080}, {3440, 1440}, {800, 1200}}) do
    width, height = size[1], size[2]
    local l = Layout.new()
    local tray = Tray.new(l)
    assert(tray.photo.w >= 260 and math.abs(tray.photo.w / tray.photo.h - 16 / 9) < 1e-6)
    for tab = 1, 3 do
        local boxes = {l.title, l.close, tray.photo, tray.text, l.redo, l.save, l.share}
        for _, r in ipairs(tray.tabs) do boxes[#boxes + 1] = r end
        for _, r in pairs(tray:tiles(tab)) do boxes[#boxes + 1] = r end
        for _, r in pairs(tray:sliders({tab = tab, filter = 7, lit = function() return true end})) do boxes[#boxes + 1] = r end
        if tab == 3 then boxes[#boxes + 1] = tray.reset end
        apart(boxes)
    end
end
width, height = 1280, 800

-- A slow darkroom shows that nothing counts as visible or saved too early.
local developing, keeping, path, jobs, kept = false, false, "", {}, {}
pictures = {
    developing = function() return developing end, samples = function(list) return #list == #Filters end,
    develop = function(recipe) jobs[#jobs + 1], developing = recipe, true return true end,
    keep = function(recipe, suffix) kept[#kept + 1], keeping = {recipe, suffix}, true return true end,
    keeping = function() return keeping, path end,
}
local held, x, y, clicked, pressed = false, 0, 0, false, nil
input = {position = function() return x, y end, clicked = function() return clicked end, mouse = function() return held end,
         pressed = function(code) return code == pressed end, repeated = function() return false end,
         down = function(code) return code == pressed end}
local l = Layout.new()
local tray = Tray.new(l)
local room = Darkroom.new()
local function press(code)
    pressed = code
    local used = room:control(l)
    pressed = nil
    return used
end
local function click(r, share)
    x, y, clicked, held = r.x + r.w * (share or 0.5), r.cy, true, true
    local used = room:control(l)
    clicked = false
    return used
end
local function release()
    held = false
    room:control(l)
end

room:update(true)
assert(room:settled() and not room:changed() and not room:savable() and #jobs == 0)
assert(click(tray:tiles(2)[7]) and room.filter == 7 and room:lit() and room.angle == -60)
release()
assert(not room:settled())
room:update(true)
assert(#jobs == 1 and jobs[1].look == Filters[7] and not room:settled())
press(key.right)
assert(room.filter == 8 and not room:lit())
room:update(true)
assert(#jobs == 1, "A second job started before the first was done")
developing = false
assert(not room:settled(), "An outdated version counts as visible")
room:update(true)
developing = false
assert(#jobs == 2 and room:settled())

-- Dragging goes on outside the slider and ends with the button.
assert(click(tray.strength, 0.5) and math.abs(room.strength - 0.5) < 1e-6)
x = 0
assert(room:control(l) and room.strength == 0 and not room:changed() and room:recipe().look == nil)
release()
x = 900
assert(not room:control(l) and room.strength == 0)
press(key.up)
assert(room:changed())

-- Holding the mouse on the photo or the space bar compares with the original.
assert(click(tray.photo) and room.compare)
release()
assert(not room.compare)
press(key.space)
assert(room.compare)
press(nil)
assert(not room.compare)

assert(click(tray.tabs[3]) and room.tab == 3)
release()
assert(click(tray.contrast, 0.99) and room.contrast == 1)
release()
press(string.byte("S"))
assert(#kept == 1 and kept[1][2] == "blaue-stunde" and kept[1][1].contrast == 1 and room.saving and not room:savable())
press(string.byte("S"))
assert(#kept == 1)
press(string.byte("R"))
assert(not room:changed())

-- The next photo takes over the message about a version that is still being written.
local after = Darkroom.new()
assert(not after:update(false))
keeping, path = false, "/fotos/Foto-blaue-stunde.png"
assert(after:update(false):find("Foto%-blaue%-stunde%.png$") and not after.saving)
assert(room:update(false) and not room:savable())
room:choose(8)
room.contrast, room.strength = 1, 0.05
assert(not room:savable(), "The same version can be saved twice")
room.contrast = 0
room:choose(nil)
room.warmth = 0.2
room:save()
assert(kept[2][2] == "bearbeitet")
keeping, path = false, ""
assert(room:update(false):find("nicht") and room:savable())
pictures, window, input = realPictures, realWindow, realInput
