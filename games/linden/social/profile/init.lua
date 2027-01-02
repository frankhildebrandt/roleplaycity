-- The phone profile: the name that AirShare hands over together with the number. The real name stays on the server.
local Text = require("games.linden.social.text")
local Profile = {limit = 32}
Profile.__index = Profile

function Profile.new(send, database)
    local self = setmetatable({send = send, database = database, names = {}}, Profile)
    for _, row in ipairs(database and database:read("SELECT number, name FROM phone_profiles") or {}) do
        self.names[row[1]] = row[2]
    end
    return self
end

-- What others see: the chosen name, the role name as long as nothing was entered, or nothing at all.
function Profile:name(player)
    local name = self.names[player.number] or player.characterName or player.name
    return name ~= "" and name or nil
end

function Profile:tell(player)
    self.send(player.id, "profile " .. (self:name(player) or ""))
end

-- Returns the reason if the name cannot be used. It counts from the next exchange on.
function Profile:keep(player, name)
    if name:find("[^ ]") and not Text.valid(name, Profile.limit) then return "invalid" end
    name = Text.trim(name) or ""
    self.names[player.number] = name
    if self.database then
        self.database:write([[INSERT INTO phone_profiles (number, name) VALUES ($1, $2)
            ON CONFLICT (number) DO UPDATE SET name = excluded.name]], player.number, name)
    end
    self:tell(player)
end

-- The database already removed the name together with the number.
function Profile:purge(number)
    self.names[number] = nil
end

-- The name for a contact book. Whoever already named this number keeps the own entry.
function Profile.entry(book, number, name)
    local known = book.contacts[number]
    return known and known.name ~= number and known.name or name or number
end

return Profile
