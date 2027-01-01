-- Everything a rank may do, in the order of the app. `bases` lists the stations a right makes sense in: 1 police,
-- 2 clinic, 3 workshop. Without it every job can have the right.
local Rights = {
    {key = "duty", title = "Dienst beginnen"},
    {key = "doors", title = "Türen auf- und abschließen"},
    {key = "cars", title = "Fuhrpark nutzen"},
    {key = "hotline", title = "An der Hotline anmelden"},
    {key = "apps", title = "Dienst-Apps und Dienstcomputer", bases = {true, true, true}},
    {key = "ticket", title = "Bußgeld und Haft verhängen, abschleppen", bases = {true}},
    {key = "release", title = "Aus der Haft entlassen, Autos freigeben", bases = {true}},
    {key = "void", title = "Bescheide zurücknehmen", bases = {true}},
    {key = "calls", title = "Anruflisten einsehen", bases = {true}},
    {key = "notice", title = "Aushänge schreiben", bases = {true, true}},
    {key = "edit", title = "Fremde Einträge ändern", bases = {true, true}},
    {key = "delete", title = "Fremde Einträge löschen", bases = {true, true}},
    {key = "private", title = "Vertrauliche Einträge lesen", bases = {true, true}},
    {key = "log", title = "Protokoll lesen", bases = {true, true, true}},
    {key = "lead", title = "Leute einstellen und befördern"},
}
local known = {}
for _, right in ipairs(Rights) do known[right.key] = right end

function Rights.fits(key, base)
    local right = known[key]
    return right ~= nil and (not right.bases or right.bases[base] == true)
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

function Rights.write(set)
    local list = {}
    for _, right in ipairs(Rights) do if set[right.key] then list[#list + 1] = right.key end end
    return table.concat(list, ",")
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
