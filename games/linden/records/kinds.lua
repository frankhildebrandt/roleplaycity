-- What the police and the clinic keep on file. Server and client share these definitions. A stored record names its kind
-- and its form, so published names never change.
local Kinds = {title = 80, field = 900, notes = 900, people = 12, links = 12, tags = 8}

Kinds.report = {name = "Berichte", one = "Bericht", icon = "note", departments = {true, true}}
Kinds.case = {name = "Fälle", one = "Fall", icon = "folder", departments = {true}, states = {"Offen", "Abgeschlossen"}}
Kinds.warrant = {name = "Fahndungen", one = "Fahndung", icon = "eye", departments = {true}, states = {"Gesucht", "Erledigt"}}
Kinds.journal = {name = "Behandlungen", one = "Behandlung", icon = "heart", departments = {false, true}, subject = true}
Kinds.notice = {name = "Aushang", one = "Aushang", icon = "pin", departments = {true, true}, plain = true}

Kinds.forms = {
    einsatz = {kind = "report", department = 1, name = "Einsatzbericht", fields = {"Was ist passiert?", "Maßnahmen", "Ergebnis"}},
    festnahme = {kind = "report", department = 1, name = "Festnahme", fields = {"Tatvorwurf", "Ablauf", "Sichergestellt"}},
    unfall = {kind = "report", department = 1, name = "Verkehrsunfall", fields = {"Hergang", "Schäden und Verletzte", "Zeugen"}},
    vernehmung = {kind = "report", department = 1, name = "Vernehmung", fields = {"Aussage", "Anmerkungen"}},
    ermittlung = {kind = "case", department = 1, name = "Ermittlung", fields = {"Worum geht es?", "Stand der Ermittlung"}},
    person = {kind = "warrant", department = 1, name = "Personenfahndung", fields = {"Grund", "Zuletzt gesehen", "Vorsicht bei der Festnahme"}},
    fahrzeug = {kind = "warrant", department = 1, name = "Fahrzeugfahndung", fields = {"Grund", "Zuletzt gesehen"}},
    rettung = {kind = "report", department = 2, name = "Rettungseinsatz", fields = {"Lage vor Ort", "Versorgung", "Übergabe"}},
    dienst = {kind = "report", department = 2, name = "Dienstbericht", fields = {"Was war los?", "Offen für die nächste Schicht"}},
    untersuchung = {kind = "journal", department = 2, name = "Untersuchung", fields = {"Beschwerden", "Befund", "Behandlung"}},
    eingriff = {kind = "journal", department = 2, name = "Eingriff", fields = {"Anlass", "Verlauf", "Nachsorge"}},
    aushang = {kind = "notice", name = "Aushang", fields = {"Was sollen alle wissen?"}},
}
Kinds.order = {"einsatz", "festnahme", "unfall", "vernehmung", "ermittlung", "person", "fahrzeug", "rettung", "dienst",
               "untersuchung", "eingriff", "aushang"}

-- Tags of a record and marks of a person, by department.
Kinds.words = {
    {"Diebstahl", "Gewalt", "Verkehr", "Waffen", "Drogen", "Betrug", "Sachschaden", "Flucht"},
    {"Unfall", "Schusswunde", "Stichwunde", "Vergiftung", "Kreislauf", "Rausch", "Knochenbruch", "Kontrolle"},
}
Kinds.marks = {
    {"Bewaffnet", "Gewaltbereit", "Fluchtgefahr", "Unter Auflagen", "Zeuge"},
    {"Allergie", "Herzleiden", "Diabetes", "Blutverdünner", "Spender"},
}

-- All forms of one kind for a department, in their fixed order.
function Kinds.choices(kind, department)
    local list = {}
    for _, id in ipairs(Kinds.order) do
        local form = Kinds.forms[id]
        if form.kind == kind and (form.department or department) == department then list[#list + 1] = id end
    end
    return list
end

return Kinds
