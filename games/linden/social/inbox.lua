local Text = require("games.linden.social.text")
local KCPD = require("games.linden.duty.kcpd")
local Closet = require("games.linden.closet")
local Ink = require("games.linden.tattoos.service")
local economy = require("games.linden.economy.inbox")
local Marks = require("games.linden.klint.airport.marks")
local Phonebook = require("games.linden.social.phonebook")
local Notices = require("games.linden.social.notices")
local Feed = require("games.linden.social.feed")
local Cases = require("games.linden.social.cases")
local Log = require("games.linden.social.log")
local Files = require("games.linden.records.inbox")
local Garage = require("games.linden.garage.inbox")
local Jobs = require("games.linden.jobs.inbox")
local Nearby = require("games.linden.ground.inbox")
local Aid = require("games.linden.aid.inbox")
local Fate = require("games.linden.fate.inbox")
local Police = require("games.linden.police.inbox")
local Cars = require("games.linden.ownership.inbox")
local Homes = require("games.linden.tenancy.inbox")
local Stage = require("games.linden.dancing.stage")
local Announcements = require("games.linden.social.announcements")
local Direction = require("games.linden.gamemaster.inbox")
local Cast = require("games.linden.cast.inbox")
local Errands = require("games.linden.errands.inbox")
local Inbox = {}
Inbox.__index = Inbox
Inbox.flush = require("games.linden.tattoos.painting").flush

function Inbox.new()
    return setmetatable({contacts = {}, order = {}, calls = {}, missed = 0, notices = {}, fresh = 0, ledger = {},
                         boards = Feed.new(), cases = {}, files = Files.new(), garage = Garage.new(), jobs = Jobs.new(),
                         police = Police.new(), dance = Stage.new(), cars = Cars.new(), homes = Homes.new(),
                         errands = Errands.new(), bills = {}, announcements = {}, ground = {}, ink = {}, streams = {}}, Inbox)
end

-- A new connection starts without the barriers of the last one.
function Inbox:enter(world)
    self.world = world
    if world.barriers then world.barriers:clear() end
end

-- A reset figure starts with an empty phone. What the server already sent for the new figure stays.
function Inbox:inherit(previous)
    self.number, self.closet, self.calls, self.world = previous.number, previous.closet, previous.calls, previous.world
    self.contacts, self.order, self.lines = previous.contacts, previous.order, previous.lines
    self.homes, self.cast = previous.homes, previous.cast
    self.homes.rings, self.homes.reply = {}, nil
end

-- A guest role gets an empty phone of its own. The phone of the own figure waits behind it with its conversations and
-- events. Everything else comes anew from the server. Another figure of the account starts like after a login.
function Inbox:follow(status)
    if status ~= "guest" and status ~= "figure" and not (status == "returned" and self.shelf) then return self end
    local fresh, own = Inbox.new(), self.shelf
    fresh.world = self.world
    if status == "figure" then return fresh end
    if status == "guest" then
        fresh.shelf = own or self
        return fresh
    end
    for _, key in ipairs({"number", "contacts", "order", "missed", "notices", "serial", "fresh", "ledger", "banked"}) do
        fresh[key] = own[key]
    end
    Announcements.forget(fresh)
    return fresh
end

function Inbox:notify(title, detail, app, number)
    Notices.add(self, title, detail, app, number)
end

function Inbox:post(contact, entry)
    entry.time = Notices.time(self)
    local history = contact.history
    if #history == 64 then table.remove(history, 1) end
    history[#history + 1] = entry
    Phonebook.touch(self, contact)
    if entry.me then return end
    contact.unread = math.min(64, contact.unread + 1)
    if entry.status then return end
    local hint = entry.x and "Standort geteilt" or entry.card and "Kontakt geteilt" or "Neue Nachricht"
    self:notify(contact.name, hint, "thread", contact.number)
end

function Inbox:unread()
    local n = 0
    for _, contact in ipairs(self.order) do n = n + contact.unread end
    return n
end

local kinds = {}

function kinds.text(value)
    return Text.valid(value) and {text = value}
end

function kinds.pin(value)
    local x, z = value:match("^(%-?%d+) (%-?%d+)$")
    x, z = tonumber(x), tonumber(z)
    return x and math.abs(x) <= 25000 and math.abs(z) <= 25000 and {x = x, z = z}
end

function kinds.card(value)
    local number, name = value:match("^(%d%d%d%d%d%d) (.+)$")
    return number and #name <= 64 and Text.valid(name) and {card = number, name = name}
end

local function message(self, data)
    local number, author, kind, value = data:match("^(%d+) (%a+) (%a+) (.+)$")
    local contact = self.contacts[number]
    if not contact or (author ~= "me" and author ~= "them") then return end
    local entry = kinds[kind] and kinds[kind](value)
    if not entry then return end
    entry.me = author == "me"
    if entry.me and entry.text and contact.pending == value then contact.pending, contact.draft = nil, "" end
    self:post(contact, entry)
end

local actions = {}

local function title(self)
    return self.job and self.job.name .. " · " .. self.job.title or "Dienst"
end

function actions.kcpd(self, detail)
    local vest = detail:match("^[1-5] ([0-3])$")
    if not vest then return end
    self:notify(title(self), (KCPD.vests[tonumber(vest)] or "Dienstuniform") .. " · Umschalt+K für Westen", "jobs")
end

function actions.duty(self, detail)
    if detail == "0" then self:notify("Dienst beendet", "Du bist wieder privat unterwegs", "jobs")
    elseif tonumber(detail) then self:notify(title(self), "Dienst angetreten · Y halten zum Funken", "jobs")
    else self:notify("Umkleide", "Kein Wechsel möglich. Prüfe Job und Standort.", "jobs") end
end

-- Another number belongs to another figure, so its contacts replace those of the previous one.
function actions.number(self, detail)
    local number = detail:match("^%d+$")
    if number and number ~= self.number then self.contacts, self.order = {}, {} end
    self.number = number or self.number
end

function actions.offered(self) self.offered = true end

function actions.invite(self, detail)
    local number, name = detail:match("^(%d+) (.+)$")
    if not number or #name > 64 or not Text.valid(name) then return end
    self.invite = {number = number, name = name}
    self:notify(name, "Möchte Nummern tauschen", "contacts")
end

function actions.agreed(self, number)
    self.invite, self.offered = nil, nil
    local contact = self.contacts[number]
    if contact and not contact.stranger then self:notify(contact.name, "Kontakt gespeichert", "thread", number) end
end

function actions.failed(self, detail)
    local number, reason = detail:match("^(%d+) (%a+)$")
    local contact = self.contacts[number]
    if contact then contact.pending = nil end
    self:notify("Nicht gesendet", Notices.reasons[reason] or "Nicht verfügbar", "thread", number)
    self.alert.failed = true
end

function actions.withdraw(self, detail)
    self.invite, self.offered = nil, nil
    self:notify("Telefon", Notices.reasons[detail] or "Nicht verfügbar", "contacts")
end

-- A refused post or emergency call keeps its text for another attempt.
function actions.error(self, detail)
    for _, board in pairs(self.boards) do board.pending = nil end
    if self.alarm then self.alarm.pending = nil end
    self:notify("Telefon", Notices.reasons[detail] or "Nicht verfügbar", "home")
end

actions.post = message
actions.board = Feed.receive
actions.case = Cases.receive
for _, part in ipairs({Phonebook, Log, Files, Garage, Jobs, Nearby, Police, Cars, Homes, Stage, Errands, Announcements, Direction, Cast}) do
    for name, action in pairs(part.actions) do actions[name] = action end
end

function Inbox:receive(data, environment)
    if data:sub(1,7) == "conway " then
        local id,stamp = data:match("^conway (%d+) (%d+)$")
        if id then
            self.rental = id~="0" and tonumber(id) or nil
            self.rentalTime = tonumber(stamp)
        end
        return
    end
    if data:sub(1, 8) == "arrival " then
        self.arrival = {text=data:sub(9), untilTime=clock.now()+6}
        return
    end
    if data:sub(1, 6) == "marks " then return Marks.receive(self, data:sub(7)) end
    if data:sub(1, 6) == "admin " then return require("games.linden.admin.inbox")(self, data:sub(7)) end
    if data:sub(1, 4) == "aid " then return Aid.receive(self, data:sub(5)) end
    if data:sub(1, 5) == "fate " then return Fate.receive(self, data:sub(6)) end
    if data:sub(1, 5) == "econ " then return economy(self, data:sub(6)) end
    if data:sub(1, 7) == "closet " then return Closet.receive(self, data:sub(8)) end
    if Ink.receive(self, data) then return end
    self.stamp = environment and environment:at(clock.now()).stamp
    local action, detail = data:match("^(%a+) ?(.*)$")
    if actions[action] then actions[action](self, detail) end
end

return Inbox
