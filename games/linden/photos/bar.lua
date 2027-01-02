local Panel = require("games.linden.ui.panel")
local Program = require("games.linden.photos.program")
local Settings = require("games.linden.photos.settings")
local Optics = require("games.linden.photos.optics")
-- The values of the camera above the shutter, with the light meter and the sharp zone.
local Bar = {}
local paper, mint, amber = 0xfff9ee, 0x91e2c6, 0xffc971
local quiet, glass = 0xaac0c2, 0xee0d1d23
local rect, label = overlay.rect, Panel.label

-- One row of fields, or two in a small window. "l" is the layout of the finder.
function Bar.layout(l)
    local count, rows = #Settings.fields, l.w < 1000 and 2 or 1
    local width = math.min(l.w - 2 * l.pad, rows == 1 and 1120 or 720)
    local high, strip, gap = l.small and 31 or 42, l.small and 20 or 26, 3
    local bar = Panel.rect((l.w - width) / 2, 0, width, strip + rows * (high + gap) + gap)
    bar.y = l.finder.y - l.gap - bar.h
    bar.strip = Panel.rect(bar.x + 10, bar.y, width - 20, strip)
    local line = math.ceil(count / rows)
    for i = 1, count do
        local row = math.floor((i - 1) / line)
        local across = (width - gap) / (row == 0 and line or count - line)
        bar[i] = Panel.rect(bar.x + gap + (i - 1) % line * across, bar.y + strip + row * (high + gap), across - gap, high)
    end
    return bar
end

-- The field under the pointer, and whether the bar is there at all.
function Bar.at(l, x, y)
    local bar = Bar.layout(l)
    for i, field in ipairs(Settings.fields) do if Panel.hit(bar[i], x, y) then return field, true end end
    return nil, Panel.hit(bar, x, y)
end

-- What a field shows and whether the camera chose it.
function Bar.value(field, wanted, print)
    if field.key == "focal" then return field.text(print.focal), false end
    local value, chosen = wanted[field.key], print.values
    if field.key == "bias" and chosen.manual then return "M", true end
    if field.key == "focus" then
        return value and field.text(print.focus) or chosen.real and "A " .. field.text(print.focus) or "Auto", not value
    end
    if value ~= nil then return field.text(value), false end
    if not chosen.real then return "Auto", true end
    return "A " .. field.text(chosen[field.key]), true
end

-- Three doublings of light to either side. The mark stays at the end beyond them.
local function meter(font, r, over)
    local middle, step = r.x + 72, 14
    label(font, "-", r.x, r.cy, 13, quiet, 12)
    for i = -6, 6 do
        local high = i == 0 and 12 or i % 2 == 0 and 8 or 4
        rect(middle + i * step / 2 * 1.4 - 0.5, r.cy - high / 2, i == 0 and 2 or 1, high, 0, quiet)
    end
    label(font, "+", r.x + 144, r.cy, 13, quiet, 12, "right")
    local correct = math.abs(over) < 0.34
    rect(middle + math.max(-3.2, math.min(3.2, over)) * step * 1.4 - 2, r.cy - 7, 4, 14, 2, correct and mint or amber)
end

local function metres(value) return Settings.fields.focus.text(value) end

-- The sharp zone and what the exposure means for the picture.
local function summary(photo, print)
    local values = print.values
    if not values.real then return "Automatik: Schärfe, Bewegung und Korn wie im Spiel" end
    local near, far = Optics.zone(print.focal, values.stop, print.focus)
    local sharp = ("Scharf %s bis %s"):format(metres(near), far < 1000 and metres(far) or "unendlich")
    if not photo:sampled() then return sharp .. "   ·   Ohne Ultra: Schärfe wie im Sucher, Bewegung steht" end
    if values.seconds > Program.freeze + 1e-9 then return sharp .. "   ·   Bewegtes verwischt" end
    return sharp
end

local hints = {
    focal = "Mausrad im Bild zoomt stufenlos", bias = "Gilt, solange ein Wert auf Auto steht",
    focus = "Klick ins Bild stellt auf diesen Punkt scharf",
}

local function hint(field)
    if hints[field.key] then return hints[field.key] end
    return field.auto and "Mausrad ändert   ·   Klick wechselt zwischen Auto und fest" or "Mausrad ändert   ·   Klick setzt zurück"
end

function Bar.draw(photo, l, hovered)
    local fonts, print, bar = photo.fonts, photo.print, Bar.layout(l)
    rect(bar.x, bar.y, bar.w, bar.h, 10, glass)
    meter(fonts.bold, bar.strip, print.values.over)
    label(fonts.body, hovered and hint(hovered) or summary(photo, print), bar.strip.x + bar.strip.w, bar.strip.cy,
          l.small and 11 or 13, hovered and mint or quiet, bar.strip.w - 160, "right")
    for i, field in ipairs(Settings.fields) do
        local r, chosen = bar[i], i == photo.field
        local text, automatic = Bar.value(field, photo.settings, print)
        rect(r.x, r.y, r.w, r.h, 6, (hovered == field or chosen) and 0x30474d or 0x1a2c33)
        if chosen then rect(r.x + 8, r.y + r.h - 2, r.w - 16, 2, 1, amber) end
        label(fonts.body, field.name, r.cx, r.y + r.h * 0.28, l.small and 10 or 12, quiet, r.w - 8, "center")
        label(fonts.bold, text, r.cx, r.y + r.h * 0.67, l.small and 12 or 15, automatic and mint or paper, r.w - 8, "center")
    end
end

-- Lines at the thirds of the frame, and a small frame around what the camera holds sharp.
function Bar.guides(photo, l)
    local r, place = l.frame, photo.print.place
    if photo.settings.grid then
        for i = 1, 2 do
            rect(r.x + r.w * i / 3, r.y, 1, r.h, 0, 0x70ffffff)
            rect(r.x, r.y + r.h * i / 3, r.w, 1, 0, 0x70ffffff)
        end
    end
    if not place or not photo.print.values.real then return end
    for _, side in ipairs({-1, 1}) do
        rect(place.x + side * 13 - 1, place.y - 9, 2, 18, 0, amber)
        rect(place.x + side * 9 - 4, place.y - 10, 8, 2, 0, amber)
        rect(place.x + side * 9 - 4, place.y + 8, 8, 2, 0, amber)
    end
end

return Bar
