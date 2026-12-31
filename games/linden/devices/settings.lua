local Gamepad = require("games.linden.gamepad")
local Icons = require("games.linden.devices.icons")
local Settings = {}
local ink, soft, teal = 0x112f39, 0x526975, 0x116c61
local rows = {
    {"W A S D", "Gehen / Auto steuern"}, {"Strg / Shift", "Joggen / Rennen"},
    {"Strg + Shift", "Sprinten"}, {"Leertaste / X", "Springen / Fallen, aufstehen"},
    {"E", "Tür, Sitz, Bett oder Auto"}, {"F / Q", "Heben, ablegen / Drehen"},
    {"J", "Gesten und Gehstil"}, {"G / U", "Winken / Blick auf die Uhr"},
    {"C / Mausrad", "Ansicht / Zoom"}, {"Pfeile / rechte Maus", "Umsehen"},
    {"Maus rechts + links", "Waffe heben + einsetzen"}, {"L", "Maus einfangen"},
    {"Leertaste im Auto", "Handbremse"}, {"Shift im Auto", "NOS öffnen"},
    {"1 / 2 / 3 im Auto", "Blinker links / rechts / Warnblinker"},
    {"F im Stand", "Tanken, laden, Pannenhilfe"},
    {"K im Stand", "Fahrzeug umbauen"}, {"N im Cabrio", "Verdeck im Stand bewegen"},
    {"Strg / Leertaste", "Abtauchen / Auftauchen"}, {"E am Wasser", "Tauchset leihen / Luft teilen"},

    {"I / dann B", "Kleidung / Taschen und Geld"}, {"1 bis 8 / 0", "Schnelltaste / Nächste Waffe"},
    {"Rechtsklick", "Aktionen im Inventar"}, {"K", "Laden, Studio, Umkleide"},
    {"G in der Anprobe", "Rollenlooks durchstöbern"},
    {"P / F2", "Telefon öffnen"}, {"T / F4", "Tablet öffnen"},
    {"Tab", "Inselkarte und Reise"}, {"V halten", "Sprechen"},
    {"Y (US: Z) halten", "Im Dienst funken"},
    {"R", "Hörweite wechseln"}, {"B", "Mikrofon stummschalten"},
    {"M", "Wiedergabe umschalten"}, {"O / F3", "Bild, Maus, Sprache und Ton"},
    {"F6", "Fotomodus bis 8K"}, {"F12", "Bild ohne Anzeigen speichern"},
    {"H / F1", "Handbuch"}, {"Esc", "Freigeben, schließen, beenden"},
}

-- The handbook follows the device in the hands of the reader.
local buttons = {
    {"Linker Stick", "Gehen / Lenken / Zeiger im Menü"}, {"Rechter Stick", "Umsehen / Blättern"},
    {"RT / LT", "Rennen / Joggen, abtauchen"}, {"A", "Springen, auftauchen / Bestätigen"},
    {"X", "Tür, Sitz, Bett oder Auto"}, {"B", "Heben, ablegen / Zurück"},
    {"Y", "Ansicht wechseln"}, {"LB halten", "Sprechen"},
    {"RB", "Gesten und Gehstil"}, {"Rechten Stick drücken", "Fallen, aufstehen"},
    {"Kreuz rechts", "Nächste Waffe / Buslinien"}, {"LT / RT mit Waffe", "Heben / Angreifen"},

    {"RT / LT im Auto", "Gas / Bremse, rückwärts"}, {"A im Auto", "Handbremse"},
    {"RB im Auto", "NOS öffnen"}, {"B im Stand", "Tanken, laden, Pannenhilfe"},
    {"Kreuz unten im Stand", "Fahrzeug umbauen"}, {"Kreuz rechts im Cabrio", "Verdeck im Stand bewegen"},
    {"Sticks drücken im Auto", "Blinker / beide: Warnblinker"},
    {"Kreuz oben / unten", "Telefon / Tablet"}, {"Kreuz links", "Kleidung / Tablet im Auto"},
    {"Zurück-Taste", "Inselkarte und Reise"}, {"Start-Taste", "Einstellungen"},
}

function Settings.help(ui)
    local rows = Gamepad.used() and buttons or rows
    local count = math.ceil(#rows / 2)
    local height = math.min(59, (ui.h - 151) / count)
    local keyHeight = math.min(30, height - 3)
    local width = (ui.w - 76)/2
    for i, row in ipairs(rows) do
        local x = i <= count and 28 or 48+width
        local y = 110 + ((i - 1) % count + 0.5)*height
        local space = width * 0.43
        overlay.rect(x, y-keyHeight/2, space-9, keyHeight, 8, 0xddeadf)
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
    control("settings", "Einstellungen", "Bild, Maus, Sprache und Ton", 440)
    overlay.rect(x, 337, w, 98, 16, 0xdfeee8)
    ui:text(view.issue or note, ui.w/2, 360, 18, teal, w-18, "center", "bold")
    ui:text("Bei einem Anruf hört dich nur", ui.w/2, 390, 16, ink, w-18, "center")
    ui:text("dein Gesprächspartner.", ui.w/2, 410, 16, ink, w-18, "center")
end

return Settings
