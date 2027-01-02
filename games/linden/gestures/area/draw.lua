local Parts = require("games.linden.gestures.parts")
local UI = require("games.linden.ui.panel")
local Gamepad = require("games.linden.gamepad")
local rect, line, label = overlay.rect, overlay.line, UI.label
local ink, tile, paper, soft, mint = Parts.ink, Parts.tile, Parts.paper, Parts.soft, Parts.mint

local function group(self, l, r, i)
    local open, running = self.group == i, self.running == i
    local focused = open and not self.entries
    local bg = focused and mint or open and Parts.border or tile
    rect(r.x, r.y, r.w, r.h, l.radius, bg)
    local color = focused and ink or running and mint or paper
    label(self.menu.fonts.bold, self.page.groups[i].label, r.x + l.pad, r.cy, l.text, color, r.w - 2 * l.pad - 12)
    local x = r.x + r.w - l.pad
    if running then return Parts.check(x - 4, r.cy, focused and ink or mint, bg) end
    if not open then return end
    line(x - 4, r.cy - 4, x, r.cy, 1.8, color)
    line(x, r.cy, x - 4, r.cy + 4, 1.8, color)
end

local function entry(self, l, r, i)
    local refused = self:refused(i)
    local running, focused = self:runs(i), self.entries and self.item == i
    local bg = focused and (refused and not running and Parts.border or mint) or running and Parts.current or tile
    rect(r.x, r.y, r.w, r.h, l.radius, bg)
    local color = bg == mint and ink or refused and soft or running and mint or paper
    label(self.menu.fonts.bold, self.page.groups[self.group][i].label, r.x + l.pad, r.cy, l.text, color, r.w - 2 * l.pad - 12)
    if running then Parts.check(r.x + r.w - l.pad - 4, r.cy, bg == mint and ink or mint, bg) end
end

local function bar(track)
    local thumb = track.thumb
    rect(track.x, track.y, track.w, track.h, track.w / 2, tile)
    rect(thumb.x, thumb.y, thumb.w, thumb.h, thumb.w / 2, soft)
end

-- Break a description into lines at the spaces.
local function wrap(font, text, size, width)
    local lines, current = {}, ""
    for word in text:gmatch("%S+") do
        local longer = current == "" and word or current .. " " .. word
        if current ~= "" and font:width(longer, size, 0) > width then
            lines[#lines + 1], current = current, word
        else
            current = longer
        end
    end
    lines[#lines + 1] = current
    return lines
end

-- Describe the entry in focus, or say what stands in its way.
local function card(self, l, refused)
    local r, fonts, size = l.card, self.menu.fonts, l.hint
    local item = self.page.groups[self.group][self.item]
    local y, step = r.y + size, size * 1.4
    for _, text in ipairs(wrap(fonts.body, refused or item.note or self.page.note, size, r.w - l.pad)) do
        label(fonts.body, text, r.x + l.gap, y, size, refused and Parts.gold or soft, r.w - l.gap)
        y = y + step
    end
end

return function(self, l)
    local fonts, pad = self.menu.fonts, Gamepad.used()
    local refused = self:refused()
    Parts.frame(fonts, l, self.page.label, pad and "RB" or "J")
    Parts.back(l, l.back)
    for i, r in pairs(l.groups) do group(self, l, r, i) end
    for i, r in pairs(l.items) do entry(self, l, r, i) end
    for _, track in pairs(l.bars) do bar(track) end
    card(self, l, refused)
    local verb = not self.entries and "Öffnen" or self:runs(self.item) and self.page.leave or self.page.start or "Starten"
    local third, x = (l.panel.w - 2 * l.pad) / 3, l.panel.x + l.pad
    Parts.hint(fonts, l, x + third * 0.5, third, pad and "B" or "Esc", "Zurück")
    Parts.hint(fonts, l, x + third * 1.5, third, pad and "Kreuz" or "Pfeile", "Auswählen")
    Parts.hint(fonts, l, x + third * 2.5, third, pad and "A" or "Enter", verb)
end
