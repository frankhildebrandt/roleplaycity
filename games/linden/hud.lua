local nameplates = require("games.linden.nameplates")
local Hud = {}
Hud.__index = Hud

local ink, panel, white, dim = 0x182b2e, 0xe319292d, 0xfffcf4, 0xc9d5d3
local mint, gold = 0x7ce0bb, 0xffcd86
local rect, circle, line = overlay.rect, overlay.circle, overlay.line

local function centered(font, text, x, y, size, color, spacing)
    local width = font:width(text, size, spacing or 0)
    font:draw(text, math.floor(x - width / 2), math.floor(y - size / 2), size, color, spacing or 0)
end

local function keycap(font, label, x, y, width)
    rect(x, y, width, 24, 6, 0x40ffffff)
    centered(font, label, x + width / 2, y + 12, 16, white)
end

local function pin(x, y)
    overlay.arc(x, y - 3, 7.5, 2.4, 135, 405, gold)
    line(x - 5, y + 1, x, y + 8, 2.4, gold)
    line(x + 5, y + 1, x, y + 8, 2.4, gold)
    circle(x, y - 3, 2.5, gold)
end

local function microphone(x, y, color)
    rect(x - 3.5, y - 11, 7, 13, 3.5, color)
    overlay.arc(x, y - 1, 7.5, 1.8, 0, 180, color)
    line(x, y + 5, x, y + 10, 2, color)
    line(x - 4, y + 10, x + 4, y + 10, 2, color)
end

function Hud.new(fonts)
    return setmetatable({bold = fonts.bold, body = fonts.body}, Hud)
end

function Hud:header(view, width)
    local area = self.bold:width(view.location, 20, 0) + 60
    rect(20, 18, area, 42, 13, panel)
    pin(42, 40)
    self.bold:draw(view.location, 61, 29, 20, white, 0)
    local status = ("%s  ·  %d online"):format(view.name, view.count)
    local w = self.body:width(status, 17, 0) + 42
    rect(width - w - 20, 18, w, 38, 13, panel)
    circle(width - w, 37, 4, mint)
    self.body:draw(status, width - w + 12, 28, 17, white, 0)
end

function Hud:voice(voice, h)
    local label = voice.active and "Du sprichst" or voice.label
    local summary = ("%s  ·  %d m"):format(label, voice.distance)
    local width = self.bold:width(summary, 17, 0) + 100
    rect(20, h - 64, width, 44, 13, panel)
    microphone(43, h - 42, voice.active and mint or white)
    self.bold:draw(summary, 62, h - 51, 17, voice.active and mint or white, 0)
    keycap(self.bold, "V", 20 + width - 37, h - 54, 25)
    local message = voice.issue or (voice.muted and "Wiedergabe aus")
    if message then
        rect(20, h - 102, self.bold:width(message, 16, 0) + 28, 30, 9, panel)
        self.bold:draw(message, 34, h - 95, 16, gold, 0)
    end
end

function Hud:footer(view, w, h)
    if view.voice then self:voice(view.voice, h) end
    local top = w < 780 and 72 or h - 118
    rect(w - 147, top, 127, 42, 13, panel)
    keycap(self.bold, "Tab", w - 136, top + 9, 40)
    self.bold:draw("Karte", w - 83, top + 12, 17, white, 0)
    rect(w - 266, h - 64, 246, 44, 13, panel)
    keycap(self.bold, "K", w - 254, h - 54, 25)
    self.bold:draw("Charakter", w - 219, h - 51, 17, white, 0)
    line(w - 122, h - 54, w - 122, h - 30, 1, 0x55ffffff)
    keycap(self.bold, "H", w - 107, h - 54, 25)
    self.bold:draw("Hilfe", w - 72, h - 51, 17, white, 0)
    if view.interact then
        local size = self.bold:width(view.interact, 18, 0) + 65
        local x, y = (w - size) / 2, h - (w < 820 and 130 or 86)
        rect(x, y, size, 45, 13, panel)
        rect(x + 11, y + 10, 26, 25, 6, gold)
        centered(self.bold, "E", x + 24, y + 22, 16, ink)
        self.bold:draw(view.interact, x + 47, y + 13, 18, white, 0)
    end
end

local shortcuts = {
    {"W A S D", "Laufen"}, {"Shift", "Schneller laufen"}, {"Pfeile / rechte Maus", "Umsehen"},
    {"C / Mausrad", "Ansicht / Zoom"}, {"E", "Tür oder Sitzplatz"}, {"G", "Winken"},
    {"V halten", "Sprechen"}, {"R", "Hörweite wechseln"}, {"M", "Wiedergabe umschalten"},
    {"Tab", "Inselkarte und Reise"}, {"K", "Charakter bearbeiten"}, {"Esc", "Spiel verlassen"},
}

function Hud:help(w, h)
    local height = math.min(h - 30, 442)
    local x, y = math.floor(w / 2 - 206), math.floor((h - height) / 2)
    rect(0, 0, w, h, 0, 0x67081418)
    rect(x, y, 412, height, 20, 0xfa192a2e)
    self.bold:draw("Steuerung", x + 25, y + 21, 28, white, 0)
    self.body:draw("H  ·  Schließen", x + 284, y + 27, 16, dim, 0)
    for i, row in ipairs(shortcuts) do
        local top = math.floor(y + 64 + (i - 1) * (height - 78) / #shortcuts)
        self.bold:draw(row[1], x + 26, top + 5, 17, gold, 0)
        self.body:draw(row[2], x + 198, top + 5, 17, white, 0)
    end
end

function Hud:present(view)
    local w, h = window.size()
    if view.status then
        rect(0, 0, w, h, 0, ink)
        centered(self.bold, view.status, w / 2, h / 2 - 15, 25, white)
        centered(self.body, view.retry and "Enter zum erneuten Verbinden" or view.address, w / 2, h / 2 + 19, 18, dim)
        return
    end
    if view.help then return self:help(w, h) end
    for _, label in ipairs(nameplates(view.labels, self.bold, w, h)) do
        local x, y = label.x, label.y
        rect(x, y, label.width, 30, 12, panel)
        if label.speaking then microphone(x + 18, y + 15, mint) end
        self.bold:draw(label.text, x + (label.speaking and 37 or 13), y + 7, 16, white, 0)
    end
    self:header(view, w)
    self:footer(view, w, h)
    if view.notice then
        local width = self.bold:width(view.notice, 17, 0) + 32
        rect((w - width) / 2, 72, width, 35, 10, panel)
        centered(self.bold, view.notice, w / 2, 89, 17, mint)
    end
end

return Hud
