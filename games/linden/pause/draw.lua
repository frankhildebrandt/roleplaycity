local Gamepad = require("games.linden.gamepad")
local Pages = require("games.linden.pause.pages")
local Panel = require("games.linden.ui.panel")
local Status = require("games.linden.pause.status")
local label, button = Panel.label, Panel.button
local paper, soft, mint = 0xfff9ee, 0xaac0c2, 0x91e2c6
local notes = {opened = "Im Browser geöffnet", copied = "Link kopiert", held = "Links öffnen nur im Spiel", failed = "Der Link lässt sich hier nicht öffnen"}
local Draw = {}

-- How many lines stand above the buttons.
local function lines(page, client)
    return page == "menu" and #Status.rows(client) + 1 or 1
end

function Draw.layout(page, client)
    return Pages.layout(page, lines(page, client))
end

local function status(l, fonts, client)
    local size = l.small and 14 or 17
    label(fonts.bold, Status.name(client), l.x, l.top, l.small and 17 or 23, paper, l.size)
    for i, row in ipairs(Status.rows(client)) do
        local y = l.top + i * l.line
        label(fonts.body, row[1], l.x, y, size, soft, l.size * 0.36)
        label(fonts.bold, row[2], l.x + l.size, y, size, mint, l.size * 0.62, "right")
    end
end

local function hint(l, fonts, page)
    local pad = Gamepad.used()
    local text = (pad and "Kreuz   Auswahl      A   Bestätigen      B   " or "Pfeile   Auswahl      Enter   Bestätigen      Esc   ")
        .. (page == "menu" and "Weiter" or "Zurück")
    label(fonts.body, text, l.x, l.hint, l.small and 12 or 14, soft, l.size)
end

-- The panel comes in from the right edge, "share" tells how far it has got. The question before the end may cover another
-- panel, so nothing shines through it.
function Draw.panel(pause, client, share)
    local fonts, page = pause.fonts, pause.shown
    local entries, l = Pages[page], Draw.layout(page, client)
    overlay.push((1 - share) * (l.side + 2), 0, 1)
    overlay.rect(l.stage, 0, l.side, l.h, 0, page == "quit" and 0x10222a or 0xe810222a)
    overlay.rect(l.stage, 0, 1, l.h, 0, 0x52667a79)
    label(fonts.serif, entries.title, l.x, l.titleY, l.small and 23 or 32, paper, l.size * 0.74)
    if page == "menu" then
        label(fonts.bold, Status.clock(client), l.x + l.size, l.titleY, l.small and 17 or 22, mint, l.size * 0.25, "right")
        status(l, fonts, client)
    else
        label(fonts.body, "Deine Figur verlässt das Spiel.", l.x, l.top, l.small and 14 or 17, soft, l.size)
    end
    for i, entry in ipairs(entries) do
        local area = l.areas[i]
        button(fonts.bold, area, entry[2], i == pause.row, l.small or entry.link)
    end
    if pause.note then label(fonts.body, notes[pause.note], l.x, l.note, l.small and 13 or 15, mint, l.size) end
    hint(l, fonts, page)
    overlay.pop()
end

return Draw
