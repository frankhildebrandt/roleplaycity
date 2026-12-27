local Icons = require("games.linden.devices.icons")
local Settings = {}
local ink, soft, teal = 0x112f39, 0x526975, 0x116c61
local rows = {
    {"W A S D", "Laufen"}, {"Shift", "Schnell laufen"}, {"Pfeile / rechte Maus", "Umsehen"},
    {"C / Mausrad", "Ansicht / Zoom"}, {"E", "Tür oder Sitzplatz"}, {"G", "Winken"},
    {"V halten", "Sprechen"}, {"R", "Hörweite wechseln"}, {"M", "Wiedergabe umschalten"},
    {"P / F2", "Telefon öffnen"}, {"T / F4", "Tablet öffnen"}, {"Tab", "Inselkarte und Reise"},
    {"I / K", "Garderobe / Editor"}, {"H / F1", "Handbuch"}, {"Esc", "Freigeben / Schließen / Beenden"},
    {"O / F3", "Einstellungen"}, {"L", "Maus einfangen"}, {"B", "Mikrofon stummschalten"},
}

function Settings.help(ui)
    local height = math.min(59, (ui.h-151)/9)
    local width = (ui.w - 76)/2
    for i, row in ipairs(rows) do
        local x = i <= 9 and 28 or 48+width
        local y = 110 + ((i-1)%9 + 0.5)*height
        local space = width * 0.43
        overlay.rect(x, y-15, space-9, 30, 8, 0xddeadf)
        ui:text(row[1], x+(space-9)/2, y, 17, teal, space-19, "center", "bold")
        ui:text(row[2], x+space+6, y, 17, ink, width-space-6)
    end
end

function Settings.audio(ui, view, hud)
    local w = math.min(ui.w-36, 506)
    local x, mode = (ui.w-w)/2, view.mode
    local function control(id, name, text, y)
        if ui:area(id, x, y, w, 67) then overlay.rect(x, y, w, 67, 10, 0xe7eeeb) end
        ui:text(name, x+8, y+20, 18, ink, w-49, nil, "bold")
        ui:text(text, x+8, y+44, 16, soft, w-49)
        Icons.draw("audio", x+w-20, y+33, 25, teal)
        overlay.rect(x+8, y+66, w-16, 1, 0, 0xd4e1dd)
    end
    control("voice", "Hörweite im Raum", mode.name .. "   ·   " .. mode.range .. " m", 104)
    control("mute", "Sprachwiedergabe", view.muted and "Stumm" or "Ein", 174)
    control("notifications", "Telefon einblenden", hud.notifications and "Bei Ereignissen" or "Aus", 244)
    local note = view.silenced and "Mikrofon stumm" or view.inbox.line and "Anruf aktiv"
        or view.automatic and "Sprachaktivierung" or "Zum Sprechen V halten"
    control("settings", "Einstellungen", "Grafik, Maus und Sprache", 440)
    overlay.rect(x, 337, w, 98, 16, 0xdfeee8)
    ui:text(view.issue or note, ui.w/2, 360, 18, teal, w-18, "center", "bold")
    ui:text("Bei einem Anruf hört dich nur", ui.w/2, 390, 16, ink, w-18, "center")
    ui:text("dein Gesprächspartner.", ui.w/2, 410, 16, ink, w-18, "center")
end

return Settings
