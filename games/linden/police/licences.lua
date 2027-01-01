-- What somebody is allowed to do. Everybody has a driving licence until the police takes it away, a firearms licence has
-- to be issued first. Both are papers for the players: no car and no weapon asks for them.
local Licences = {
    {key = "drive", name = "Führerschein", valid = true},
    {key = "arms", name = "Waffenschein", valid = false},
}
Licences.__index = Licences
for _, kind in ipairs(Licences) do Licences[kind.key] = kind end

function Licences.new(database)
    local self = setmetatable({database = database, people = {}}, Licences)
    for _, row in ipairs(database and database:read("SELECT person, kind, valid, officer, extract(epoch FROM at) FROM licences") or {}) do
        self.people[row[1]] = self.people[row[1]] or {}
        self.people[row[1]][row[2]] = {valid = row[3] == "t", officer = row[4], at = tonumber(row[5])}
    end
    return self
end

function Licences:valid(number, key)
    local entry = self.people[number] and self.people[number][key]
    if entry then return entry.valid, entry end
    return Licences[key].valid
end

function Licences:set(number, key, valid, officer)
    self.people[number] = self.people[number] or {}
    local entry = {valid = valid, officer = officer, at = clock.unix()}
    self.people[number][key] = entry
    if not self.database then return end
    self.database:write([[INSERT INTO licences (person, kind, valid, officer, at) VALUES ($1, $2, $3, $4, to_timestamp($5))
        ON CONFLICT (person, kind) DO UPDATE SET valid = excluded.valid, officer = excluded.officer, at = excluded.at]],
        number, key, valid and "t" or "f", officer, ("%.0f"):format(entry.at))
end

function Licences:purge(number)
    self.people[number] = nil
end

return Licences
