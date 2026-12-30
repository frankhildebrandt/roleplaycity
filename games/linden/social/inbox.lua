local Text = require("games.linden.social.text")
local Closet = require("games.linden.closet")
local Ink = require("games.linden.tattoos.service")
local economy = require("games.linden.economy.inbox")
local Marks = require("games.linden.klint.airport.marks")
local Inbox = {}
Inbox.__index = Inbox
Inbox.flush = require("games.linden.tattoos.painting").flush

local notices = {
    busy = "Anschluss besetzt", far = "Kein Sichtkontakt in der Nähe", pending = "Anfrage läuft bereits",
    offline = "Kontakt nicht erreichbar", wait = "Bitte kurz warten", invalid = "Nachricht ungültig",
    timeout = "Anfrage abgelaufen", cancelled = "Anfrage zurückgezogen", declined = "Anfrage abgelehnt",
    ended = "Anruf beendet", missed = "Keine Antwort", rejected = "Anruf abgelehnt",
}

function Inbox.new()
    return setmetatable({contacts = {}, order = {}, ink = {}, streams = {}}, Inbox)
end

function Inbox:notify(title, detail, app, number)
    self.alert = {title = title, detail = detail, app = app, number = number, at = clock.now()}
end

-- Keep recent offline threads without letting repeated reconnects grow the inbox forever.
local function recent(self, contact)
    local list = self.order
    for i, item in ipairs(list) do
        if item == contact then table.remove(list, i) break end
    end
    table.insert(list, 1, contact)
    if #list > 32 then
        for i = #list, 1, -1 do
            if not list[i].slot then
                self.contacts[table.remove(list, i).number] = nil
                break
            end
        end
    end
end

function Inbox:post(contact, entry)
    entry.time = self.stamp and os.date("!%H:%M", math.floor(self.stamp)) or os.date("%H:%M")
    local history = contact.history
    if #history == 64 then table.remove(history, 1) end
    history[#history + 1] = entry
    recent(self, contact)
    if not entry.me then
        contact.unread = math.min(64, contact.unread + 1)
        local hint = entry.x and "Standort geteilt" or entry.status or "Neue Nachricht"
        self:notify(contact.name, hint, "thread", contact.number)
    end
end

function Inbox:unread()
    local n = 0
    for _, contact in ipairs(self.order) do n = n + contact.unread end
    return n
end

local function message(self, data)
    local number, author, kind, value = data:match("^(%d+) (%a+) (%a+) (.+)$")
    local contact = self.contacts[number]
    if not contact or (author ~= "me" and author ~= "them") then return end
    if kind == "text" and Text.valid(value) then
        if author == "me" and contact.pending == value then
            contact.pending, contact.draft = nil, ""
        end
        self:post(contact, {me = author == "me", text = value})
    elseif kind == "pin" then
        local x, z = value:match("^(%-?%d+) (%-?%d+)$")
        x, z = tonumber(x), tonumber(z)
        if not x or math.abs(x) > 25000 or math.abs(z) > 25000 then return end
        self:post(contact, {me = author == "me", x = x, z = z})
    end
end

local function call(self, data)
    local key, number, state = data:match("^(%d+) (%d+) (%a+)$")
    local contact = self.contacts[number]
    if not contact then return end
    if state == "incoming" or state == "outgoing" then
        self.call = {key = key, contact = contact, state = state, at = clock.now()}
        if state == "incoming" then self:notify(contact.name, "Ruft an", "call", number) end
    elseif state == "live" and self.call and self.call.key == key then
        self.line, self.call.state, self.call.at = key, state, clock.now()
        self.speaker = contact.slot
        self.alert = nil
    elseif (state == "speaker" or state == "ear") and self.line == key then
        self.call.speaker = state == "speaker"
    end
end

local function ended(self, data)
    local key, why = data:match("^(%d+) (%a+)$")
    local active = self.call
    if not active or active.key ~= key then return end
    self.line, self.call, self.speaker = nil, nil, nil
    local missed = active.state == "incoming" and why ~= "rejected"
    local status = missed and "Verpasster Anruf" or notices[why] or notices.ended
    self:post(active.contact, {me = not missed, status = status})
    self:notify(active.contact.name, status, "thread", active.contact.number)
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
    if data:sub(1, 5) == "econ " then return economy(self, data:sub(6)) end
    if data:sub(1, 7) == "closet " then return Closet.receive(self, data:sub(8)) end
    if Ink.receive(self, data) then return end
    self.stamp = environment and environment:at(clock.now()).stamp
    local action, detail = data:match("^(%a+) ?(.*)$")
    if action == "kcpd" then
        local KCPD = require("games.linden.duty.kcpd")
        local rank, vest = detail:match("^([1-5]) ([0-3])$")
        if rank then
            local item = KCPD.vests[tonumber(vest)] or "Dienstuniform"
            self:notify("KCPD · " .. KCPD.ranks[tonumber(rank)], item .. " · Umschalt+K für Westen")
        end
    elseif action == "duty" then
        local rank = require("games.linden.duty.ranks")[tonumber(detail)]
        if rank then self:notify("Dienst angetreten", rank .. " · Y halten zum Funken")
        elseif detail == "0" then self:notify("Dienst beendet", "Zivilkleidung angezogen")
        else self:notify("Umkleide", "Kein Wechsel möglich. Prüfe Fraktion und Standort.") end
    elseif action == "number" then
        self.number = detail:match("^%d+$")
    elseif action == "offered" then
        self.offered = true
    elseif action == "invite" then
        local number, name = detail:match("^(%d+) (.+)$")
        if not number or #name > 64 or not Text.valid(name) then return end
        self.invite = {number = number, name = name}
        self:notify(name, "Möchte Nummern tauschen", "contacts")
    elseif action == "contact" then
        local number, id, name = detail:match("^(%d+) (%d+) (.+)$")
        if not name or #name > 64 or not Text.valid(name) or self.contacts[number] then return end
        self.invite, self.offered = nil, nil
        local contact = {number = number, name = name, slot = tonumber(id), history = {}, unread = 0}
        self.contacts[number] = contact
        recent(self, contact)
        self:notify(name, "Kontakt gespeichert", "thread", number)
    elseif action == "failed" then
        local number, reason = detail:match("^(%d+) (%a+)$")
        local contact = self.contacts[number]
        if contact then contact.pending = nil end
        self:notify("Nicht gesendet", notices[reason] or "Nicht verfügbar", "thread", number)
        self.alert.failed = true
    elseif action == "withdraw" or action == "error" then
        if action == "withdraw" then self.invite, self.offered = nil, nil end
        self:notify("Telefon", notices[detail] or "Nicht verfügbar", "contacts")
    elseif action == "gone" then
        local contact = self.contacts[detail]
        if contact then contact.slot = nil end
    elseif action == "post" then
        message(self, detail)
    elseif action == "call" then
        call(self, detail)
    elseif action == "ended" then
        ended(self, detail)
    end
end

return Inbox
