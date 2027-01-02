-- Fines, custody and call lists. Only the police has these requests.
local Offences = require("games.linden.records.offences")
local Wire = require("games.linden.records.wire")
local Tickets = require("games.linden.records.tickets")
local Desk = require("games.linden.records.desk")
local Lines = require("games.linden.jobs.lines")
local History = require("games.linden.social.history")
local Phones = require("games.linden.payphone.terms")
local Police = {}

local function online(self, number)
    for _, player in pairs(self.sim.players) do if player.number == number then return player end end
end

function Police.ticket(self, player, data)
    local number, discount, list = data:match("^(%d+) (%d+) (%S+)$")
    local counts, allowed = list and Offences.read(list), false
    for _, step in ipairs(Offences.discounts) do allowed = allowed or step == tonumber(discount) end
    if not self.directory.numbers[number] or not counts or not allowed then return "invalid" end
    if not Desk.may(player, "ticket") then return "rights" end
    if number == player.number then return "self" end
    local entry = self.tickets:issue(number, counts, tonumber(discount), Desk.called(player), player.number)
    Desk.note(self, player, "ausgestellt", "Bescheid " .. entry.id .. " · " .. self.directory:called(number))
    local person = online(self, number)
    if person then
        self:bills(person)
        self.send(person.id, "billed " .. entry.cents .. " " .. entry.minutes)
    end
    Desk.refresh(self, 1, "ticket")
    Desk.answer(self, player, "issued", number)
end

function Police.jail(self, player)
    local held = {}
    for i, entry in ipairs(self.tickets:held()) do held[i] = Desk.ticket(self, entry) end
    Desk.answer(self, player, "jail", unpack(Wire.fit(held)))
end

function Police.release(self, player, id)
    local entry = self.tickets.byID[tonumber(id)]
    if not entry or Tickets.left(entry) == 0 then return "gone" end
    if not Desk.may(player, "release") then return "rights" end
    self.tickets:release(entry)
    Desk.note(self, player, "entlassen", self.directory:called(entry.person))
    Desk.refresh(self, 1, "ticket")
end

function Police.void(self, player, id)
    local entry = self.tickets.byID[tonumber(id)]
    if not entry then return "gone" end
    if entry.paid and entry.cents > 0 then return "paid" end
    if not Desk.may(player, "void") and entry.writer ~= player.number then return "rights" end
    self.tickets:void(entry)
    Desk.note(self, player, "zurückgenommen", "Bescheid " .. id .. " · " .. self.directory:called(entry.person))
    local person = online(self, entry.person)
    if person then self:bills(person) end
    Desk.refresh(self, 1, "ticket")
end

-- A call from a booth has no place and no name here either.
local function called(self, number)
    if number == Phones.number then return Phones.name end
    local line = Lines.find(self.sim.world.jobs, tonumber(number))
    return line and line.name or self.directory:called(number)
end

-- The past calls of a person, the latest first. Everybody in command can see who looked.
function Police.calls(self, player, number)
    if not self.directory.numbers[number] then return "gone" end
    if not Desk.may(player, "calls") then return "rights" end
    local list, found = self.history.lists[number] or {}, {}
    for i = #list, 1, -1 do found[#found + 1] = History.describe(list[i]) .. " " .. called(self, list[i].number) end
    Desk.note(self, player, "Anrufliste gelesen", self.directory:called(number))
    Desk.rows(self, player, "calls", number, found)
end

return Police
