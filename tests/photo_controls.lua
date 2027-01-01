-- The bar of the finder: its place in every window, and its values under the mouse and the keys.
local Bar = require("games.linden.photos.bar")
local Controls = require("games.linden.photos.controls")
local Layout = require("games.linden.photos.layout")
local Optics = require("games.linden.photos.optics")
local Print = require("games.linden.photos.print")
local Settings = require("games.linden.photos.settings")
local fields = Settings.fields
local oldInput, size = input, window.size
local width, height = 1280, 800
window.size = function() return width, height end

local function apart(a, b)
    return a.x + a.w <= b.x + 0.01 or b.x + b.w <= a.x + 0.01 or a.y + a.h <= b.y + 0.01 or b.y + b.h <= a.y + 0.01
end

for _, shape in ipairs({{560, 420}, {800, 600}, {1024, 576}, {1280, 800}, {1920, 1080}, {3440, 1440}}) do
    width, height = shape[1], shape[2]
    local l = Layout.new()
    local bar = Bar.layout(l)
    assert(#bar == #fields and apart(bar, l.finder) and apart(bar, l.title) and apart(bar, l.lens))
    for i, r in ipairs(bar) do
        assert(r.x >= bar.x and r.x + r.w <= bar.x + bar.w and r.y >= bar.y and r.y + r.h <= bar.y + bar.h)
        assert(r.w > 60, "A field is too narrow for its value")
        for k = i + 1, #bar do assert(apart(r, bar[k])) end
        assert(Bar.at(l, r.cx, r.cy) == fields[i])
    end
end
width, height = 1280, 800

assert(Settings.step(fields.stop, 2.8, 1) == 3.2 and Settings.step(fields.stop, 2.8, -1) == 2.5)
assert(Settings.step(fields.stop, 2.9, 2) == 3.5 and Settings.step(fields.stop, 16, 3) == 16)
assert(Settings.step(fields.grid, false, 1) == true and Settings.nearest(fields.iso, 130) == 125)
assert(fields.seconds.text(1 / 250) == "1/250" and fields.seconds.text(2.5) == "2,5 s" and fields.stop.text(1.4) == "f/1,4")

local scene = {avatars = {}, world = {trace = function() return 1 end}, style = {}, graphics = {film = {hdr = true, grading = true}}}
local camera = {eye = {x = 0, y = 1.6, z = 0}, target = {x = 0, y = 1.6, z = -1}, fov = Optics.fov(50, 0.9), roll = 0, free = true}
local photo = {settings = Settings.new(), camera = camera, field = fields.stop.index, ultra = true}
local function refresh()
    local wanted = photo.settings
    photo.print = setmetatable({values = require("games.linden.photos.program").resolve(wanted, 12), wanted = wanted,
                                focal = Optics.focal(camera.fov, 0.9), focus = type(wanted.focus) == "number" and wanted.focus or 4}, Print)
end

local pointer, wheel, pressed, held = {0, 0}, 0, nil, nil
input = setmetatable({position = function() return pointer[1], pointer[2] end, wheel = function() return wheel end,
    pressed = function(code) return code == pressed end, repeated = function() return false end,
    down = function(code) return code == held end}, {__index = oldInput})
local function act(letter, turn, shift)
    pressed, wheel, held = letter and string.byte(letter), turn or 0, shift and key.shift or nil
    refresh()
    local busy = Controls.update(photo)
    refresh()
    return busy
end
local function rest(field)
    local r = Bar.layout(Layout.new())[fields[field].index]
    pointer = {r.cx, r.cy}
end

-- The keys start from what the camera shows on automatic.
act("T")
assert(photo.settings.stop == 3.2)
act("G")
act("G")
assert(photo.settings.stop == 2.5)
act("V")
assert(photo.settings.stop == nil)
act("V")
assert(photo.settings.stop == 2.8, "Holding keeps the value of the camera")
act("F")
assert(photo.field == fields.seconds.index)
act("F", 0, true)
act("F", 0, true)
assert(photo.field == fields.focal.index)
act("T")
assert(math.abs(Optics.focal(camera.fov, 0.9) - 70) < 1e-6)

-- The wheel belongs to the field below the pointer, even in parts of a step, and to the zoom everywhere else.
assert(not act(nil, 1))
rest("iso")
assert(act(nil, 0.5) and photo.settings.iso == nil)
assert(act(nil, 0.5) and photo.settings.iso ~= nil)
rest("grid")
act(nil, 1)
assert(photo.settings.grid == true)

-- A click holds a value, gives it back or sets the focus. The old buttons keep theirs.
assert(Controls.click(photo, pointer[1], pointer[2]) and photo.settings.grid == false)
rest("seconds")
assert(Controls.click(photo, pointer[1], pointer[2]) and photo.settings.seconds)
refresh()
assert(Controls.click(photo, pointer[1], pointer[2]) and not photo.settings.seconds and not photo.aim)
assert(Controls.click(photo, 640, 300) and photo.aim.x == 0.5 and photo.aim.y == 0.375)
photo.aim = nil
local l = Layout.new()
for _, name in ipairs({"shutter", "ultra", "hide", "close", "factor", "reset", 1, 2, 3}) do
    assert(not Controls.click(photo, l[name].cx, l[name].cy) and not photo.aim, name)
end
assert(Controls.click(photo, 640, l.frame.y - 5) == false)
act("O")
for key, value in pairs(Settings.new()) do assert(photo.settings[key] == value, key) end
assert(photo.settings.stop == nil and photo.settings.iso == nil)

-- Nothing chosen means nothing to develop, and the image stays as it always was.
local calls, renderer = {}, {develop = function(_, order) calls[#calls + 1] = order end}
local print_ = Print.new(Settings.new(), scene, camera, 1)
assert(not print_.developed and not print_.gain)
print_:frame(renderer, camera, true)
assert(#calls == 0 and not camera.optics and not camera.gain)

input, window.size = oldInput, size
