-- Fines and custody. The clock on the wall counts the minutes, also while the figure is away. Keeping somebody in a cell
-- and letting them go stays with the players.
local Offences = require("games.linden.records.offences")
local Tickets = {}
Tickets.__index = Tickets

local function add(self, ticket)
    self.byID[ticket.id] = ticket
    self.list[#self.list + 1] = ticket
    self.serial = math.max(self.serial, ticket.id)
end

function Tickets.new(database)
    local self = setmetatable({database = database, byID = {}, list = {}, serial = 0}, Tickets)
    for _, row in ipairs(database and database:read([[SELECT id, person, offences, cents, minutes, officer, writer,
        extract(epoch FROM issued_at), paid, released FROM tickets ORDER BY id]]) or {}) do
        add(self, {id = tonumber(row[1]), person = row[2], offences = row[3], cents = tonumber(row[4]),
                   minutes = tonumber(row[5]), officer = row[6], writer = row[7], at = tonumber(row[8]),
                   paid = row[9] == "t", released = row[10] == "t"})
    end
    return self
end

function Tickets:write(sql, ...)
    if self.database then self.database:write(sql, ...) end
end

-- A payment has to wait while the database cannot remember it.
function Tickets:offline()
    return self.database ~= nil and self.database.failed == true
end

function Tickets:issue(person, counts, discount, officer, writer)
    local cents, minutes = Offences.total(counts, discount)
    local ticket = {id = self.serial + 1, person = person, offences = Offences.write(counts), cents = cents, minutes = minutes,
                    officer = officer, writer = writer, at = clock.unix(), paid = cents == 0, released = minutes == 0}
    add(self, ticket)
    self:write([[INSERT INTO tickets (id, person, offences, cents, minutes, officer, writer, issued_at, paid, released)
        VALUES ($1, $2, $3, $4, $5, $6, $7, to_timestamp($8), $9, $10) ON CONFLICT DO NOTHING]],
        ticket.id, person, ticket.offences, cents, minutes, officer, writer, ("%.0f"):format(ticket.at),
        ticket.paid and "t" or "f", ticket.released and "t" or "f")
    return ticket
end

-- Seconds in custody that are still ahead.
function Tickets.left(ticket)
    if ticket.released then return 0 end
    return math.max(0, math.ceil(ticket.at + ticket.minutes * 60 - clock.unix()))
end

-- Everything about one person, the latest first.
function Tickets:of(person)
    local list = {}
    for i = #self.list, 1, -1 do
        if self.list[i].person == person then list[#list + 1] = self.list[i] end
    end
    return list
end

function Tickets:held()
    local list = {}
    for _, ticket in ipairs(self.list) do
        if Tickets.left(ticket) > 0 then list[#list + 1] = ticket end
    end
    return list
end

-- The open bill of exactly this person.
function Tickets:bill(person, id)
    local ticket = self.byID[id]
    return ticket and ticket.person == person and not ticket.paid and ticket or nil
end

function Tickets:pay(ticket)
    ticket.paid = true
    self:write("UPDATE tickets SET paid = true WHERE id = $1", ticket.id)
end

function Tickets:release(ticket)
    ticket.released = true
    self:write("UPDATE tickets SET released = true WHERE id = $1", ticket.id)
end

function Tickets:void(ticket)
    self.byID[ticket.id] = nil
    for i, other in ipairs(self.list) do if other == ticket then table.remove(self.list, i) break end end
    self:write("DELETE FROM tickets WHERE id = $1", ticket.id)
end

-- Forget what is still open against somebody, a bill or time in custody. Returns whether there was anything.
function Tickets:drop(person)
    local dropped = false
    for _, ticket in ipairs(self:of(person)) do
        if not ticket.paid or Tickets.left(ticket) > 0 then
            self:void(ticket)
            dropped = true
        end
    end
    return dropped
end

-- The database already removed the tickets together with the number.
function Tickets:purge(person)
    for _, ticket in ipairs(self:of(person)) do self:void(ticket) end
end

return Tickets
