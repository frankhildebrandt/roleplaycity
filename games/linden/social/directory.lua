-- Who has which number and who is in whose contact book. Everything stays in memory for the whole server run, and
-- every change also goes to the database if the server has one.
local Lineage = require("games.linden.character.lineage")
local Directory = {limit = 512}
Directory.__index = Directory

local function phone(self, figure, number, name)
    local entry = {figure = figure, number = number, name = name, contacts = {}, count = 0}
    self.figures[figure], self.numbers[number] = entry, entry
    return entry
end

local function put(book, number, name, blocked)
    if not book.contacts[number] then book.count = book.count + 1 end
    book.contacts[number] = {number = number, name = name, blocked = blocked or nil}
end

function Directory.new(database)
    local self = setmetatable({database = database, figures = {}, numbers = {}, retired = {}}, Directory)
    if database then
        for _, row in ipairs(database:read("SELECT figure, number, name FROM phones")) do phone(self, row[1], row[2], row[3]) end
        for _, row in ipairs(database:read("SELECT owner, number, name, blocked FROM contacts")) do
            put(self.numbers[row[1]], row[2], row[3], row[4] == "t")
        end
        for _, row in ipairs(database:read("SELECT number FROM retired_numbers")) do self.retired[row[1]] = true end
    end
    return self
end

function Directory:write(sql, ...)
    if self.database then self.database:write(sql, ...) end
end

-- Whether the database is known to be away, so a restart would undo the next change.
function Directory:offline()
    return self.database ~= nil and self.database.failed == true
end

-- Six digits that say nothing about the next free number. The number of a figure that is gone stays free of a new owner,
-- since others still have it in their contacts and conversations.
local function free(self)
    local number
    repeat number = tostring(math.random(100000, 999999)) until not (self.numbers[number] or self.retired[number])
    return number
end

-- A new figure after a reset gets a new number. Its predecessor's number and contacts are deleted. The database would
-- delete all of its firearms along with the number, so those in a bag or a cupboard are released first. It also remembers
-- by itself that nobody may get the number again.
local function retire(self, figure)
    local old = self.figures[figure]
    if not old then return end
    self.figures[figure], self.numbers[old.number], self.retired[old.number] = nil, nil, true
    self:write("UPDATE firearms SET owner = NULL WHERE owner = $1 AND bag <> ''", old.number)
    self:write("DELETE FROM phones WHERE number = $1", old.number)
    return old.number
end

-- Returns the phone of a figure and, once after a reset, the number that no longer exists.
function Directory:claim(player)
    local figure, replaced = Lineage.figure(player), Lineage.replaced(player)
    local retired = replaced and retire(self, replaced)
    local entry, name = self.figures[figure], player.characterName or player.name
    if not entry then
        entry = phone(self, figure, free(self), name)
        self:write("INSERT INTO phones (number, figure, name) VALUES ($1, $2, $3) ON CONFLICT DO NOTHING", entry.number, figure, name)
    elseif entry.name ~= name then
        entry.name = name
        self:write("UPDATE phones SET name = $2 WHERE number = $1", entry.number, name)
    end
    return entry, retired
end

-- The name of a figure, also while it is away.
function Directory:called(number)
    local entry = self.numbers[number]
    return entry and entry.name or number
end

function Directory:room(book, number)
    return book.contacts[number] ~= nil or book.count < Directory.limit
end

-- Add, rename, block or unblock a number.
function Directory:keep(book, number, name, blocked)
    put(book, number, name, blocked)
    self:write([[INSERT INTO contacts (owner, number, name, blocked) VALUES ($1, $2, $3, $4)
        ON CONFLICT (owner, number) DO UPDATE SET name = excluded.name, blocked = excluded.blocked]],
        book.number, number, name, blocked and "t" or "f")
end

function Directory:forget(book, number)
    if not book.contacts[number] then return false end
    book.contacts[number], book.count = nil, book.count - 1
    self:write("DELETE FROM contacts WHERE owner = $1 AND number = $2", book.number, number)
    return true
end

return Directory
