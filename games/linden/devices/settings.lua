local Gamepad = require("games.linden.gamepad")
local Icons = require("games.linden.devices.icons")
local Settings = {}
local rows = {
    {"W A S D", "Gehen / Auto steuern"}, {"Strg / Shift", "Joggen / Rennen"},
    {"Strg + Shift", "Sprinten"}, {"Leertaste / X", "Springen, klettern / Abbrechen, aufstehen"},
    {"E", "Tür, Sitz, Bett, Laden, Schalter"}, {"F / Q", "Einsteigen, heben, helfen / Drehen"},
    {"J", "Gesten, Tanzen, Haltung, Gehstil"}, {"G / U", "Winken / Blick auf die Uhr"},
    {"C / Mausrad", "Ansicht / Zoom"}, {"Pfeile / rechte Maus", "Umsehen"},
    {"Maus rechts + links", "Waffe heben + einsetzen"}, {"F7", "Maus einfangen"},
    {"Leertaste im Sitzen", "Haltung wechseln, auch im Liegen"},
    {"Leertaste im Auto", "Handbremse"}, {"Shift im Auto", "NOS öffnen"},
    {"1 / 2 / 3 im Auto", "Blinker links / rechts / Warnblinker"},
    {"E im Stand", "Tanken, laden, Pannenhilfe"},
    {"Z / L", "Zündung / Auto auf- und zuschließen"},
    {"K im Stand", "Umbau (nur Werkstatt)"}, {"N im Cabrio", "Verdeck im Stand bewegen"},
    {"N im Rettungswagen", "Blaulicht und Martinshorn"},
    {"Strg / Leertaste", "Abtauchen / Auftauchen"}, {"E am Wasser", "Tauchset leihen / Luft teilen"},

    {"Tab / P", "Taschen und Geld / Kleidung"}, {"1 bis 8 / 0", "Schnelltaste / Nächste Waffe"},
    {"Rechtsklick", "Aktionen im Inventar"}, {"Shift + X", "Fallen lassen"},
    {"G in der Anprobe", "Rollenlooks durchstöbern"},
    {"I / F2", "Telefon öffnen"}, {"T / F4", "Tablet öffnen"},
    {"M / N am Bushalt", "Inselkarte, Reise / Busplan"}, {"V halten", "Sprechen"},
    {"Y (US: Z) halten", "Im Dienst funken"}, {"Z zu Fuß", "Polizeiarbeit, Erste Hilfe im Dienst"},
    {"R", "Hörweite wechseln"}, {"B", "Mikrofon stummschalten"},
    {"F8", "Wiedergabe umschalten"}, {"O / F3", "Bild, Maus, Sprache und Ton"},
    {"F6", "Fotomodus bis 8K"}, {"F12", "Bild ohne Anzeigen speichern"},
    {"F9", "Support-Ticket ans Team"}, {"H / F1", "Handbuch"}, {"Esc", "Schließen, sonst Pausenmenü"},
}

-- The handbook follows the device in the hands of the reader.
local buttons = {
    {"Linker Stick", "Gehen / Lenken / Zeiger im Menü"}, {"Rechter Stick", "Umsehen / Blättern"},
    {"RT / LT", "Rennen / Joggen, abtauchen"}, {"A", "Springen, klettern, auftauchen / Bestätigen"},
    {"X", "Tür, Sitz, Bett, Laden, Schalter"}, {"B", "Einsteigen, heben, helfen / Zurück"},
    {"Y", "Ansicht wechseln"}, {"LB halten", "Sprechen"},
    {"RB", "Gesten, Tanzen, Haltung, Gehstil"}, {"Rechten Stick drücken", "Abbrechen, aufstehen"},
    {"A im Sitzen", "Haltung wechseln, auch im Liegen"},
    {"Kreuz rechts", "Nächste Waffe / Buslinien"}, {"LT / RT mit Waffe", "Heben / Angreifen"},

    {"RT / LT im Auto", "Gas / Bremse, rückwärts"}, {"A im Auto", "Handbremse"},
    {"RB im Auto", "NOS öffnen"}, {"X im Stand", "Tanken, laden, Pannenhilfe"},
    {"Kreuz unten im Stand", "Fahrzeug umbauen"}, {"Kreuz rechts im Cabrio", "Verdeck im Stand bewegen"},
    {"Kreuz rechts im Rettungswagen", "Blaulicht und Martinshorn"},
    {"Sticks drücken im Auto", "Blinker / beide: Warnblinker"},
    {"Kreuz oben / unten", "Telefon / Tablet (im Auto links)"}, {"Kreuz links", "Taschen und Geld"},
    {"Zurück-Taste", "Inselkarte und Reise"}, {"Start-Taste", "Pausenmenü"},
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
        overlay.rect(x, y-keyHeight/2, space-9, keyHeight, 8, ui.theme.panel)
        ui:text(row[1], x+(space-9)/2, y, 17, ui.theme.accent, space-19, "center", "bold")
        ui:text(row[2], x+space+6, y, 17, ui.theme.ink, width-space-6)
    end
end

function Settings.audio(ui, view, hud)
    local w = math.min(ui.w-36, 506)
    local x, mode = (ui.w-w)/2, view.mode
    local function control(id, name, text, y)
        if ui:area(id, x, y, w, 67) then overlay.rect(x, y, w, 67, 10, ui.theme.hover) end
        ui:text(name, x+8, y+20, 18, ui.theme.ink, w-49, nil, "bold")
        ui:text(text, x+8, y+44, 16, ui.theme.soft, w-49)
        Icons.draw("audio", x+w-20, y+33, 25, ui.theme.accent)
        overlay.rect(x+8, y+66, w-16, 1, 0, ui.theme.stroke)
    end
    control("voice", "Hörweite im Raum", mode.name .. "   ·   " .. mode.range .. " m", 104)
    control("mute", "Sprachwiedergabe", view.muted and "Stumm" or "Ein", 174)
    control("notifications", "Telefon einblenden", hud.notifications and "Bei Ereignissen" or "Aus", 244)
    local note = view.silenced and "Mikrofon stumm" or view.inbox.line and "Anruf aktiv"
        or view.automatic and "Sprachaktivierung" or "Zum Sprechen V halten"
    control("settings", "Einstellungen", "Bild, Maus, Sprache und Ton", 440)
    overlay.rect(x, 337, w, 98, 16, ui.theme.panel)
    ui:text(view.issue or note, ui.w/2, 360, 18, ui.theme.accent, w-18, "center", "bold")
    ui:text("Bei einem Anruf hört dich nur dein Gegenüber.", ui.w/2, 390, 16, ui.theme.ink, w-18, "center")
    ui:text("Über den Lautsprecher hört der Raum mit.", ui.w/2, 410, 16, ui.theme.ink, w-18, "center")
end

return Settings
