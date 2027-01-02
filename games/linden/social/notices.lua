-- Short previews of events, and the list that keeps them for later.
local Notices = {most = 32}

Notices.reasons = {
    busy = "Anschluss besetzt", far = "Kein Sichtkontakt in der Nähe", pending = "Anfrage läuft bereits",
    offline = "Kontakt nicht erreichbar", wait = "Bitte kurz warten", invalid = "Eingabe ungültig",
    timeout = "Anfrage abgelaufen", cancelled = "Anfrage zurückgezogen", declined = "Anfrage abgelehnt",
    duty = "Dafür musst du im Dienst sein", nobody = "Gerade sitzt niemand an der Hotline",
    engaged = "Alle Leitungen sind besetzt",
    ended = "Anruf beendet", missed = "Keine Antwort", rejected = "Anruf abgelehnt",
    blocked = "Du hast die Nummer blockiert", full = "Kontaktbuch ist voll",
    storage = "Der Server kann gerade nichts speichern", silent = "Keine Antwort vom Server",
    cuffed = "Mit Handschellen geht das nicht", ads = "Du hast schon fünf Anzeigen",
}

function Notices.time(inbox)
    return inbox.stamp and os.date("!%H:%M", math.floor(inbox.stamp)) or os.date("%H:%M")
end

-- A ringing call is no event to keep. Its end is.
function Notices.add(inbox, title, detail, app, number)
    inbox.alert = {title = title, detail = detail, app = app, number = number, at = clock.now()}
    if app == "call" then return end
    inbox.serial = (inbox.serial or 0) + 1
    table.insert(inbox.notices, 1, {id = inbox.serial, title = title, detail = detail, app = app, number = number,
                                    time = Notices.time(inbox)})
    inbox.notices[Notices.most + 1] = nil
    inbox.fresh = math.min(Notices.most, inbox.fresh + 1)
end

-- Take back events that no longer apply. Without a number all events of the app go.
function Notices.drop(inbox, app, number)
    local function gone(event) return event.app == app and (not number or event.number == number) end
    if inbox.alert and gone(inbox.alert) then inbox.alert = nil end
    for i = #inbox.notices, 1, -1 do
        if gone(inbox.notices[i]) then
            table.remove(inbox.notices, i)
            if i <= inbox.fresh then inbox.fresh = inbox.fresh - 1 end
        end
    end
end

return Notices
