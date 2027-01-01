local Filters = require("games.linden.photos.filters")
local Panel = require("games.linden.ui.panel")
local rect, max, min, floor = Panel.rect, math.max, math.min, math.floor
local Tray = {}
Tray.__index = Tray
local columns, inset = 9, 9
local ranges = {angle = {-180, 180, 5}, strength = {0, 1, 0.05}}
local even = {-1, 1, 0.05}

-- Tabs and looks between the photo and the buttons of the review. Every size comes from the window.
function Tray.new(l)
    local small, gap = l.small, l.small and 4 or 8
    local width = min(l.w - 2 * l.pad, 1180)
    local x = (l.w - width) / 2
    local tileW = (width - (columns - 1) * gap) / columns
    local tileH = floor(min(tileW * 9 / 16, l.h * 0.11))
    tileW = tileH * 16 / 9
    local tray = setmetatable({small = small, gap = gap, x = x, width = width, tileW = tileW, tileH = tileH,
                               label = small and 0 or 19, tabs = {}}, Tray)
    tray.text = rect(x, l.redo.y - (small and 22 or 32), width, small and 20 or 26)
    tray.line = tray.text.y - tray.label - tileH - (small and 2 or 5)
    local row = small and 32 or 38
    local y = tray.line - gap - row
    local left = x
    for i, size in ipairs(small and {52, 102, 52} or {90, 150, 90}) do
        tray.tabs[i] = rect(left, y, size, row)
        left = left + size + gap
    end
    local half = min(220, (x + width - left - 2 * gap) / 2)
    tray.angle = rect(x + width - half, y, half, row)
    tray.strength = rect(tray.angle.x - gap - half, y, half, row)
    local room = y - gap - l.title.y - l.title.h - gap
    local wide = min(l.w - 2 * l.pad, room * 16 / 9)
    tray.photo = rect((l.w - wide) / 2, l.title.y + l.title.h + gap + (room - wide * 9 / 16) / 2, wide, wide * 9 / 16)
    local cell = (width - 4 * gap) / (small and 4.6 or 5)
    for i, name in ipairs({"brightness", "contrast", "warmth", "saturation"}) do
        tray[name] = rect(x + (i - 1) * (cell + gap), tray.line, cell, small and tileH or 46)
    end
    tray.reset = rect(x + 4 * (cell + gap), tray.line, width - 4 * (cell + gap), small and tileH or 46)
    return tray
end

-- The sliders that work right now, by the name of their value.
function Tray:sliders(darkroom)
    return {strength = darkroom.filter and self.strength, angle = darkroom:lit() and self.angle or nil,
            brightness = darkroom.tab == 3 and self.brightness or nil,
            contrast = darkroom.tab == 3 and self.contrast or nil,
            warmth = darkroom.tab == 3 and self.warmth or nil,
            saturation = darkroom.tab == 3 and self.saturation or nil}
end

-- Zero stands for the untouched photo, which begins every group.
function Tray:tiles(tab)
    local group, tiles = Filters.groups[tab], {}
    if not group then return tiles end
    local step = self.tileW + self.gap
    local left = self.x + (self.width - step * (group.count + 1) + self.gap) / 2
    for i = 0, group.count do
        tiles[i > 0 and group.first + i or 0] = rect(left + i * step, self.line, self.tileW, self.tileH)
    end
    return tiles
end

-- Where the knob runs inside the area that reacts to the mouse.
function Tray.track(r)
    return r.x + inset, r.w - 2 * inset, r.y + r.h - inset
end

function Tray.share(name, value)
    local range = ranges[name] or even
    return (value - range[1]) / (range[2] - range[1])
end

function Tray.value(name, r, x)
    local range = ranges[name] or even
    local left, width = Tray.track(r)
    local value = range[1] + max(0, min(1, (x - left) / width)) * (range[2] - range[1])
    return floor(value / range[3] + 0.5) * range[3]
end

return Tray
