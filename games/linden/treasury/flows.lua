-- Every way in which money comes into being or disappears, by name. Money that only changes hands, also with an account of
-- an organisation, needs none. What moves without a name here turns up as "unknown" in the books and raises an alarm.
local Flows = {}

for i, entry in ipairs({
    {"opening", "Übernommener Bestand"}, {"welcome", "Startgeld"}, {"basic", "Grundgehalt"},
    {"minimum", "Mindestlohn ohne Stadtkasse"}, {"parcels", "Auslieferungen"}, {"pawn", "Pfandleiher"},
    {"admin", "Adminmenü"}, {"grant", "Zuschuss an die Stadt"}, {"shops", "Einkäufe"}, {"clothes", "Kleidung"},
    {"dealer", "Autohändler"}, {"service", "Tanken und Werkstatt"}, {"rental", "Mietwagen"}, {"wholesale", "Großhandel der Betriebe"},
    {"evidence", "Asservatenkammer"}, {"locksmith", "Schlosser"}, {"estate", "Nachlass"}, {"phones", "Telefonzellen"}, {"unknown", "Ohne Quelle"},
}) do
    local source = {id = entry[1], title = entry[2]}
    Flows[i], Flows[source.id] = source, source
end

-- Create money on a draft or, with a negative sum, let it disappear from there. The draft remembers why until it is booked.
function Flows.change(draft, field, cents, source)
    assert(Flows[source], "Money needs a source")
    if cents == 0 then return end
    draft[field] = draft[field] + cents
    draft.flows = draft.flows or {}
    draft.flows[source] = (draft.flows[source] or 0) + cents
end

-- Name the sources of whatever `write` saves, see Ledger.
function Flows.during(notes, write)
    Flows.current = notes
    local ok, result = pcall(write)
    Flows.current = nil
    if not ok then error(result, 0) end
    return result
end

return Flows
