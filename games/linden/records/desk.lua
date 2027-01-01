-- What every request to the files needs: answers, rights, single rows of a list and the log.
local Shift = require("games.linden.jobs.shift")
local Wire = require("games.linden.records.wire")
local Tickets = require("games.linden.records.tickets")
local Text = require("games.linden.social.text")
local Desk = {}

function Desk.answer(self, player, verb, ...)
    self.send(player.id, "file " .. verb .. (select("#", ...) > 0 and "\n" .. table.concat({...}, "\n") or ""))
end

-- Answer with a head line and as many rows as one message can hold.
function Desk.rows(self, player, verb, head, list)
    Desk.answer(self, player, verb, head, unpack(Wire.fit(list)))
end

function Desk.called(player)
    return player.characterName or player.name
end

function Desk.may(player, action)
    return Shift.may(player, action)
end

function Desk.age(at)
    return math.max(0, math.floor(clock.unix() - at))
end

function Desk.readable(player, record)
    return record ~= nil and record.department == player.unit.department
        and (not record.private or record.writer == player.number or Desk.may(player, "private"))
end

-- Open warrants by person, so that lists can warn without searching every time.
function Desk.wanted(self, player)
    local people = {}
    for _, record in ipairs(self.store.list) do
        if record.kind == "warrant" and record.state == 1 and record.subject and Desk.readable(player, record) then
            people[record.subject] = true
        end
    end
    return people
end

-- A record that the player may read.
function Desk.find(self, player, id)
    local record = self.store.records[tonumber(id)]
    return Desk.readable(player, record) and record or nil
end

function Desk.note(self, player, action, subject)
    self.journal:add(player.unit.department, Desk.called(player), action, subject)
end

function Desk.refresh(self, department, topic)
    self.units:tell(department, "changed\n" .. topic)
end

-- One row of a list. A notice is read right there, everything else only shows its beginning.
function Desk.summary(self, record)
    local subject = record.subject and self.directory:called(record.subject) or record.plate
    return Wire.row(record.id, record.kind, record.form, record.state, record.private and 1 or 0, Desk.age(record.changed),
        record.author, subject, record.title, record.kind == "notice" and record.values[1] or Text.short(record.values[1], 90))
end

function Desk.ticket(self, entry)
    return Wire.row(entry.id, entry.person, Desk.age(entry.at), entry.cents, entry.minutes, entry.paid and 1 or 0,
        Tickets.left(entry), entry.offences, entry.officer, self.directory:called(entry.person))
end

return Desk
