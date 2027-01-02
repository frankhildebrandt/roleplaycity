-- The files of the police and the clinic. Every request comes from somebody on duty and only touches the own department.
local Tickets = require("games.linden.records.tickets")
local Store = require("games.linden.records.store")
local Journal = require("games.linden.records.journal")
local Units = require("games.linden.records.units")
local Wire = require("games.linden.records.wire")
local Desk = require("games.linden.records.desk")
local Lookup = require("games.linden.records.lookup")
local Writing = require("games.linden.records.writing")
local Police = require("games.linden.records.police")
local Archive = require("games.linden.police.archive")
local Towing = require("games.linden.records.towing")
local Text = require("games.linden.social.text")
local Records = {limit = 8192, chat = 64}
Records.__index = Records

function Records.new(sim, send, directory, history, database)
    return setmetatable({
        sim = sim, send = send, directory = directory, history = history, store = Store.new(directory, database),
        tickets = Tickets.new(database), journal = Journal.new(database), units = Units.new(sim, send), talk = {{}, {}},
    }, Records)
end

-- Everything this figure still has to pay.
function Records:bills(player)
    local open = {}
    for _, entry in ipairs(self.tickets:of(player.number)) do
        if not entry.paid then open[#open + 1] = Wire.row(entry.id, Desk.age(entry.at), entry.cents, entry.offences, entry.officer) end
    end
    self.send(player.id, "bills" .. (#open > 0 and "\n" .. table.concat(Wire.fit(open), "\n") or ""))
end

local own = {}

-- The latest line of the chat comes first.
function own.open(self, player)
    local talk, latest = self.talk[player.unit.department], {}
    for i = #talk, 1, -1 do latest[#latest + 1] = Wire.row(Desk.age(talk[i].at), talk[i].name, talk[i].text) end
    Desk.answer(self, player, "chat", unpack(Wire.fit(latest)))
end

function own.status(self, player, state)
    if state:match("^[1-4]$") then self.units:set(player, tonumber(state)) end
end

function own.chat(self, player, text)
    if not Text.valid(text) then return "invalid" end
    local talk = self.talk[player.unit.department]
    local line = {at = clock.unix(), name = Desk.called(player), text = Text.trim(text)}
    talk[#talk + 1] = line
    if #talk > Records.chat then table.remove(talk, 1) end
    self.units:tell(player.unit.department, "say\n" .. Wire.row(0, line.name, line.text))
end

function own.log(self, player)
    if not Desk.may(player, "log") then return "rights" end
    local list, page = self.journal.lists[player.unit.department], {}
    for i = #list, math.max(1, #list - Journal.page + 1), -1 do
        page[#page + 1] = Wire.row(Desk.age(list[i].at), list[i].name, list[i].action, list[i].subject)
    end
    Desk.answer(self, player, "log", unpack(Wire.fit(page)))
end

function Records:join(player)
    if player.number then self:bills(player) end
end

function Records:receive(player, data)
    if not player.unit then return end
    local verb, detail = data:match("^(%l+) ?(.*)$")
    local action = own[verb] or Lookup[verb] or Writing[verb]
        or player.unit.department == 1 and (Police[verb] or Archive[verb] or Towing.verbs[verb])
    local reason = action and action(self, player, detail)
    if reason then Desk.answer(self, player, "refused", reason) end
end

-- Money left the account of this person, so the bill is settled.
function Records:settle(player, entry)
    self.tickets:pay(entry)
    self.journal:add(1, Desk.called(player), "bezahlt", "Bescheid " .. entry.id)
    self:bills(player)
    Desk.refresh(self, 1, "ticket")
end

-- Nobody has to answer for this figure any more. Reports, warrants and marks stay.
function Records:acquit(player)
    if not self.tickets:drop(player.number) then return end
    self:bills(player)
    Desk.refresh(self, 1, "ticket")
end

function Records:purge(number)
    self.store:purge(number)
    self.tickets:purge(number)
end

return Records
