-- The window of a ticket: the picture, a few words, and what the team will see.
local Field = require("games.linden.devices.field")
local Panel = require("games.linden.ui.panel")
local Draw = {}
local paper, soft, mint, amber = 0xfff9ee, 0xaac0c2, 0x91e2c6, 0xffc971
local theme = {field = 0x1b323a, soft = soft, ink = paper, accent = mint}
local notice = {
    "Ans Team gehen: dieses Bild, dein Text, deine Figur, dein Discord-Konto, Ort, Zeit und wer bis 25 m entfernt war.",
    "Das lesen nur die Leitung und einzelne Teammitglieder. Nach 90 Tagen wird es gelöscht.",
}

function Draw.layout()
    local w, h = window.size()
    local small = w < 760 or h < 600
    local pad = small and 14 or 26
    local width = math.min(w - 20, 680)
    local image = math.min(width - 2 * pad, (h - (small and 262 or 330)) * 16 / 9, 440)
    local height = image * 9 / 16 + (small and 252 or 310)
    local box = Panel.rect((w - width) / 2, (h - height) / 2, width, height)
    local button = small and 32 or 42
    local x, bottom = box.x + pad, box.y + height - pad - button
    local half = (width - 2 * pad - 10) / 2
    return {
        w = w, h = h, small = small, box = box, x = x, size = width - 2 * pad, title = box.y + (small and 20 or 30),
        image = Panel.rect(w / 2 - image / 2, box.y + (small and 38 or 58), image, image * 9 / 16),
        back = Panel.rect(x, bottom, half, button), send = Panel.rect(x + half + 10, bottom, half, button),
    }
end

local function label(l, font, text, x, y, size, color, width, align)
    Panel.label(font, text, x, y, l.small and size - 2 or size, color, width, align)
end

function Draw.window(fonts, ticket, message, ready)
    local l = Draw.layout()
    local b, i = l.box, l.image
    overlay.rect(0, 0, l.w, l.h, 0, 0x8a081216)
    overlay.rect(b.x, b.y, b.w, b.h, 14, 0xfa10222a)
    label(l, fonts.bold, "Support-Ticket", l.x, l.title, 22, paper, l.size * 0.6)
    label(l, fonts.body, "F9 · Esc schließt", l.x + l.size, l.title, 14, soft, l.size * 0.35, "right")
    overlay.rect(i.x, i.y, i.w, i.h, 4, 0x1b323a)
    if not pictures.drawSnapshot(i.x, i.y, i.w, i.h) then
        label(l, fonts.body, ticket.failed and "Kein Bild" or "Bild wird vorbereitet ...", i.cx, i.cy, 15, soft, i.w - 20, "center")
    end
    local ui = {theme = theme, fonts = fonts}
    function ui:text(text, x, y, size, color, width, align) Panel.label(fonts.body, text, x, y, size, color, width, align) end
    local y = Field.draw(ui, ticket.field, l.x, i.y + i.h + 10, l.size, 2, "Was ist passiert? (freiwillig)", clock.now())
    local step = l.small and 15 or 20
    for n, line in ipairs(notice) do label(l, fonts.body, line, l.x, y + step * (n - 0.2), 14, soft, l.size) end
    if message then label(l, fonts.bold, message, l.w / 2, y + step * 3, 15, amber, l.size, "center") end
    Panel.button(fonts.bold, l.back, "Abbrechen", false, l.small)
    Panel.button(fonts.bold, l.send, "Enter   ·   Ans Team senden", ready, l.small)
end

function Draw.toast(fonts, text)
    local w = window.size()
    local width = math.min(w - 32, fonts.bold:width(text, 15, 0) + 36)
    overlay.rect((w - width) / 2, 18, width, 36, 9, 0xf010222a)
    Panel.label(fonts.bold, text, w / 2, 36, 15, paper, width - 20, "center")
end

return Draw
