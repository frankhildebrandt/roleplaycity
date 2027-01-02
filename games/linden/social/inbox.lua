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
local Messages = require("games.linden.social.messages.inbox")
local Mail = require("games.linden.social.mail.inbox")
local Files = require("games.linden.records.inbox")
local Garage = require("games.linden.garage.inbox")
local Jobs = require("games.linden.jobs.inbox")
local Nearby = require("games.linden.ground.inbox")
local Aid = require("games.linden.aid.inbox")
local Fate = require("games.linden.fate.inbox")
local Police = require("games.linden.police.inbox")
local Cars = require("games.linden.ownership.inbox")
local Business = require("games.linden.business.inbox")
local Homes = require("games.linden.tenancy.inbox")
local Stage = require("games.linden.dancing.stage")
local Announcements = require("games.linden.social.announcements")
local Direction = require("games.linden.gamemaster.inbox")
local Cast = require("games.linden.cast.inbox")
local Errands = require("games.linden.errands.inbox")
local Economy = require("games.linden.treasury.inbox")
local Creations = require("games.linden.creations.inbox")
local Created = require("games.linden.creations.fields")
local Inbox = {}
Inbox.__index = Inbox
Inbox.flush = require("games.linden.tattoos.painting").flush

function Inbox.new()
    return setmetatable({contacts = {}, order = {}, calls = {}, missed = 0, notices = {}, fresh = 0, ledger = {},
                         boards = Feed.new(), cases = {}, files = Files.new(), garage = Garage.new(), jobs = Jobs.new(), mail = Mail.new(),
                         police = Police.new(), dance = Stage.new(), cars = Cars.new(), homes = Homes.new(),
                         errands = Errands.new(), money = Economy.new(), bills = {}, invoices = {}, tills = {}, announcements = {},
                         ground = {}, ink = {}, streams = {}}, Inbox)
end

-- The picture of the world takes the doors of the garages from this inbox. Without a world there is no picture.
local function attach(inbox, world)
    inbox.world = world
    if world then world.homes = inbox.homes end
end

-- A new connection starts without the barriers and the created articles of the last one.
function Inbox:enter(world)
    attach(self, world)
    Created.forget()
    if world.barriers then world.barriers:clear() end
end

-- A reset figure starts with an empty phone. What the server already sent for the new figure stays.
function Inbox:inherit(previous)
    self.number, self.closet, self.calls, self.world = previous.number, previous.closet, previous.calls, previous.world
    self.profile, self.mail = previous.profile, previous.mail
    self.contacts, self.order, self.lines = previous.contacts, previous.order, previous.lines
    self.mail.pending = nil
    self.homes, self.cast, self.created = previous.homes, previous.cast, self.created or previous.created
    self.homes.rings, self.homes.reply = {}, nil
end

-- A guest role gets an empty phone of its own. The phone of the own figure waits behind it with its conversations and
-- events. Everything else comes anew from the server. Another figure of the account starts like after a login.
function Inbox:follow(status)
    if status ~= "guest" and status ~= "figure" and not (status == "returned" and self.shelf) then return self end
    local fresh, own = Inbox.new(), self.shelf
    attach(fresh, self.world)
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
    entry.at = entry.at or clock.now()
    local history = contact.history
    if #history == Messages.most then table.remove(history, 1) end
    history[#history + 1] = entry
    Phonebook.touch(self, contact)
    if entry.me then return end
    contact.unread = math.min(Messages.most, contact.unread + 1)
    if entry.status then return end
    local hint = entry.x and "Standort geteilt" or entry.card and "Kontakt geteilt" or "Neue Nachricht"
    self:notify(contact.name, hint, "thread", contact.number)
end

function Inbox:unread()
    local n = 0
    for _, contact in ipairs(self.order) do n = n + contact.unread end
    return n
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

-- The name from the own phone profile. It is empty if only the number is handed over.
function actions.profile(self, name)
    if name == "" or #name <= 64 and Text.valid(name) then self.profile = name end
end

-- The name that is on its way. A change of the profile comes too late for it.
function actions.offered(self, name) self.offered = name end

function actions.invite(self, detail)
    local number, name = detail:match("^(%d+) (.+)$")
    if not number or #name > 64 or not Text.valid(name) then return end
    self.invite = {number = number, name = name}
    self:notify(name, "AirShare · Möchte Nummern tauschen", "airshare")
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
    self:notify("Telefon", Notices.reasons[detail] or "Nicht verfügbar", "airshare")
end

-- A refused post or emergency call keeps its text for another attempt.
function actions.error(self, detail)
    for _, board in pairs(self.boards) do board.pending = nil end
    if self.alarm then self.alarm.pending = nil end
    self:notify("Telefon", Notices.reasons[detail] or "Nicht verfügbar", "home")
end

actions.board = Feed.receive
actions.case = Cases.receive
for _, part in ipairs({Phonebook, Log, Messages, Mail, Files, Garage, Jobs, Nearby, Police, Cars, Homes, Business, Stage,
                        Errands, Economy, Creations, Announcements, Direction, Cast}) do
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
