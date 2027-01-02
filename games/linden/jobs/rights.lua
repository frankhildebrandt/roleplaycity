-- Everything a rank may do, in the order of the app. `bases` lists the stations a right makes sense in: 1 police,
-- 2 clinic, 3 workshop. Without it every job can have the right. `business` marks those that only mean something in a job
-- that runs as a business. An `extra` right came later. Like those of a business it has its own column, since an older
-- server would drop all rights of a rank over one that it does not know.
local Rights = {
    {key = "duty", title = "Dienst beginnen"},
    {key = "doors", title = "Türen auf- und abschließen"},
    {key = "cars", title = "Fuhrpark nutzen"},
    {key = "hotline", title = "An der Hotline anmelden"},
    {key = "apps", title = "Dienst-Apps und Dienstcomputer", bases = {true, true, true}},
    {key = "arrest", title = "Fesseln und durchsuchen", bases = {true}, extra = true},
    {key = "tow", title = "Abschleppen und absperren", bases = {true}, extra = true},
    {key = "licence", title = "Erlaubnisse erteilen und entziehen", bases = {true}, extra = true},
    {key = "ticket", title = "Bußgeld und Haft verhängen", bases = {true}},
    {key = "release", title = "Aus der Haft entlassen", bases = {true}},
    {key = "void", title = "Bescheide zurücknehmen", bases = {true}},
    {key = "calls", title = "Anruflisten einsehen", bases = {true}},
    {key = "notice", title = "Aushänge schreiben", bases = {true, true}},
    {key = "edit", title = "Fremde Einträge ändern", bases = {true, true}},
    {key = "delete", title = "Fremde Einträge löschen", bases = {true, true}},
    {key = "private", title = "Vertrauliche Einträge lesen", bases = {true, true}},
    {key = "log", title = "Protokoll lesen", bases = {true, true, true}},
    {key = "lead", title = "Leute einstellen und befördern"},
    {key = "ledger", title = "Firmenkonto und Kassenbuch einsehen", business = true},
    {key = "deposit", title = "Auf das Firmenkonto einzahlen", business = true},
    {key = "withdraw", title = "Vom Firmenkonto auszahlen", business = true},
    {key = "transfer", title = "Überweisen und Aufträge bezahlen", business = true},
    {key = "stock", title = "Lager führen", business = true},
    {key = "bill", title = "Rechnungen stellen", business = true},
}
local known = {}
for _, right in ipairs(Rights) do known[right.key] = right end

function Rights.fits(key, base)
    local right = known[key]
    return right ~= nil and (not right.bases or right.bases[base] == true)
end

-- Whether the app shows a right for a job.
function Rights.shown(right, job)
    return Rights.fits(right.key, job.base) and (not right.business or job.business == true)
end

-- Read a comma separated list. An unknown right makes it invalid, one from another station is left out.
function Rights.read(text, base)
    local set = {}
    for key in text:gmatch("[^,]+") do
        if not known[key] then return end
        set[key] = Rights.fits(key, base) or nil
    end
    return set
end

local function write(set, wanted)
    local list = {}
    for _, right in ipairs(Rights) do
        if set[right.key] and wanted(right) then list[#list + 1] = right.key end
    end
    return table.concat(list, ",")
end

function Rights.write(set)
    return write(set, function() return true end)
end

-- The three columns of a rank in the database.
function Rights.columns(set)
    return write(set, function(right) return not right.extra and not right.business end),
        write(set, function(right) return right.extra end), write(set, function(right) return right.business end)
end

-- The titles that one set has and another one lacks.
function Rights.beyond(set, other)
    local list = {}
    for _, right in ipairs(Rights) do
        if set[right.key] and not other[right.key] then list[#list + 1] = right.title end
    end
    return table.concat(list, ", ")
end

return Rights
