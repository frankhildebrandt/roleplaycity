local Bar = require("games.linden.photos.bar")
local Layout = require("games.linden.photos.layout")
local Optics = require("games.linden.photos.optics")
local Panel = require("games.linden.ui.panel")
local Settings = require("games.linden.photos.settings")
-- Changes the values of the camera with the mouse and with keys.
local Controls = {}

-- What the field shows at the moment, also while it is on automatic.
local function shown(photo, field)
    local print, value = photo.print, photo.settings[field.key]
    if field.key == "focal" or field.key == "focus" then return print[field.key] end
    if value ~= nil then return value end
    return print.values[field.key]
end

local function set(photo, field, value)
    if field.key == "focal" then photo.camera.fov = Optics.fov(value, (Optics.crop(window.size())))
    else photo.settings[field.key] = value end
end

function Controls.change(photo, field, steps)
    photo.field = field.index
    set(photo, field, Settings.step(field, shown(photo, field), steps))
end

-- Hold what the camera chose, or give the choice back to it. Fields without automatic return to their usual value.
function Controls.toggle(photo, field)
    photo.field = field.index
    if field.key == "focal" then return end
    if type(field.usual) == "boolean" then return Controls.change(photo, field, 1) end
    local value = photo.settings[field.key]
    if value ~= field.usual then set(photo, field, field.usual)
    elseif field.auto then set(photo, field, Settings.nearest(field, shown(photo, field))) end
end

function Controls.reset(photo)
    photo.settings, photo.wound = Settings.new(), 0
end

-- Trackpads turn the wheel by small parts of a step.
local function wind(photo, field)
    photo.wound = (photo.wound or 0) + input.wheel()
    local steps = photo.wound > 0 and math.floor(photo.wound) or math.ceil(photo.wound)
    if steps == 0 then return end
    photo.wound = photo.wound - steps
    Controls.change(photo, field, steps)
end

local function covered(l, x, y)
    for _, name in ipairs({"finder", "title", "factor", "reset", "lens", "last", "close"}) do
        if Panel.hit(l[name], x, y) then return true end
    end
    return not Panel.hit(l.frame, x, y)
end

-- Take a click in the finder. Returns false when it belongs to the buttons around the picture.
function Controls.click(photo, x, y)
    local l = Layout.new()
    local field, bar = Bar.at(l, x, y)
    if field then Controls.toggle(photo, field)
    elseif not bar then
        if covered(l, x, y) then return false end
        photo.aim = {x = x / l.w, y = y / l.h}
    end
    return true
end

local function tapped(letter)
    local code = string.byte(letter)
    return input.pressed(code) or input.repeated and input.repeated(code) or false
end

-- Returns true while the pointer rests on a field, whose wheel then does not zoom.
function Controls.update(photo)
    local fields = Settings.fields
    local field = Bar.at(Layout.new(), input.position())
    if field then wind(photo, field) end
    if input.pressed(string.byte("F")) then
        photo.field = (photo.field - 1 + (input.down(key.shift) and -1 or 1)) % #fields + 1
    elseif tapped("T") then Controls.change(photo, fields[photo.field], 1)
    elseif tapped("G") then Controls.change(photo, fields[photo.field], -1)
    elseif input.pressed(string.byte("V")) then Controls.toggle(photo, fields[photo.field])
    elseif input.pressed(string.byte("O")) then Controls.reset(photo) end
    return field ~= nil
end

return Controls
