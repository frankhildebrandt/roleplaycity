-- Conversations outlast the connection. Only the two people in them ever receive the text, and a message counts as
-- sent only after the database has taken it.
local Messages = require("games.linden.social.messages")
local Outbox = require("games.linden.social.outbox")
local Scene = require("tests.phone_scene")
local shift = require("tests.shift")
local Sync = require("games.linden.social.messages.inbox")

-- Open a conversation like the phone does.
local function read(s, player, number)
    local contact = s.inbox[player.id].contacts[number]
    Sync.sync({send = function(_, data) s:send(player, data) end}, contact)
    return contact.history
end

local function texts(history)
    local list = {}
    for _, entry in ipairs(history) do list[#list + 1] = (entry.me and "> " or "< ") .. (entry.text or entry.status or "?") end
    return table.concat(list, "|")
end

-- Messages wait for somebody who is away and arrive once, in their order and marked as new.
Scene.open()
local s = Scene.new()
local jo, one = s:join(1, "Jo")
local bo, two = s:join(2, "Bo")
local _, three = s:join(3, "Mo")
local number = bo.number
s:send(jo, "text " .. number .. " Bist du da?")
s:send(bo, "text " .. jo.number .. " Ja")
read(s, bo, jo.number)
s.sim:leave(2)
s:send(jo, "text " .. number .. " Treffen morgen um acht")
s:send(jo, "pin " .. number)
s:send(jo, "text " .. number .. " Am Kai")
assert(#one.contacts[number].history == 5 and not one.alert.failed)
bo, two = s:join(7, "Bo")
local talk = two.contacts[jo.number]
assert(bo.number == number and talk.unread == 3 and two:unread() == 3 and #talk.history == 1 and talk.partial)
assert(two.alert.detail == "3 neue Nachrichten" and talk.stranger)
assert(not talk.slot and not s:heard(7, "here " .. jo.number), "An old conversation does not tell who is here")
assert(texts(read(s, bo, jo.number)) == "< Bist du da?|> Ja|< Treffen morgen um acht|< ?|< Am Kai")
assert(talk.history[4].x and talk.unread == 0 and not talk.partial)
s.sim:leave(7)
bo, two = s:join(2, "Bo")
assert(two:unread() == 0 and not two.alert, "What has been read is not new again")
assert(#s.wire[3] > 0 and not next(three.contacts) and not s:heard(3, "Kai") and not s:heard(3, number))

-- A page that was loaded late neither repeats a message nor loses the note of a call.
s:send(jo, "call " .. number)
s:send(jo, "hang " .. one.call.key)
s:send(jo, "text " .. number .. " Ruf zurück")
talk = two.contacts[jo.number]
assert(#talk.history == 3 and talk.partial)
assert(texts(read(s, bo, jo.number)):match("< Am Kai|< Verpasster Anruf|< Ruf zurück$") and #talk.history == 7)

-- Only the latest 64 stay, whoever reads them.
for i = 1, 70 do s:send(jo, "text " .. number .. " " .. ("ß"):rep(170) .. i) end
s.sim:leave(2)
bo, two = s:join(2, "Bo")
assert(two:unread() == Messages.most)
local history = read(s, bo, jo.number)
assert(#history == Messages.most and history[1].text:match("%d+$") == "7" and history[64].text:match("%d+$") == "70")
for _, data in ipairs(s.wire[2]) do assert(#data < 14000, "The transport takes up to 16 KB") end

-- Everybody deletes only the own copy, for good.
s:send(bo, "wipe " .. jo.number)
assert(#two.contacts[jo.number].history == 0 and #one.contacts[number].history == Messages.most)
s.sim:leave(2)
bo, two = s:join(2, "Bo")
assert(not two.contacts[jo.number] and not s:heard(2, "ß"))
s.sim:leave(1)
jo, one = s:join(1, "Jo")
assert(#read(s, jo, number) == Messages.most)
s:send(jo, "text " .. number .. " Noch da?")
assert(texts(two.contacts[jo.number].history) == "< Noch da?")

-- Nothing from a blocked number arrives, neither now nor later. Its owner sees no difference to anybody else.
local function attempt(text)
    local before = #s.wire[1]
    s:send(jo, "text " .. number .. " " .. text)
    return table.concat(s.wire[1], "\n", before + 1)
end
local usual = attempt("Na?")
s:send(bo, "block " .. jo.number .. " 1")
assert(attempt("Na?") == usual and not one.alert)
s.sim:leave(2)
assert(attempt("Na?") == usual)
bo, two = s:join(2, "Bo")
assert(two:unread() == 2 and texts(read(s, bo, jo.number)) == "< Noch da?|< Na?")
s:send(bo, "text " .. jo.number .. " Nein")
assert(two.alert.detail == "Du hast die Nummer blockiert")
for _, data in ipairs({"text 999 x", "text " .. bo.number .. " x", "talk", "talk 5", "wipe", "wipe 999999", "read", "read x"}) do
    s:send(bo, data)
end

-- A new figure starts with an empty phone. The other side keeps what the old one wrote, but cannot reach it any more.
s.sim:leave(2)
bo, two = s:join(2, "Bo", true)
assert(bo.number ~= number and not next(two.contacts) and not s:heard(2, "Noch da") and not s:heard(2, jo.number))
s:send(bo, "talk " .. jo.number)
assert(not next(two.contacts))
assert(#read(s, jo, number) == Messages.most)
s:send(jo, "text " .. number .. " Hallo")
assert(one.alert.detail == "Kontakt nicht erreichbar")

-- Calls leave notes on the phone. They go as well, even without a single message.
local mo = s.sim.players[3]
s:send(jo, "call " .. mo.number)
s:send(jo, "hang " .. one.call.key)
assert(#one.contacts[mo.number].history == 1)
s:send(jo, "wipe " .. mo.number)
assert(#one.contacts[mo.number].history == 0)

-- No rank reads along. Neither the phone nor the files give the police what others wrote.
local chief = s:join(4, "Chefin")
shift(chief, 5)
s.service.records.units:update()
for _, data in ipairs({"talk " .. jo.number, "talk " .. mo.number, "read " .. jo.number, "wipe " .. jo.number,
                       "file calls " .. jo.number}) do s:send(chief, data) end
assert(s:heard(4, "file calls"), "The list of calls is all there is")
for _, text in ipairs({"Kai", "Noch da", "Na?", "Hallo"}) do assert(not s:heard(4, text), text) end
assert(#read(s, jo, number) == Messages.most)

-- A phone with a full contact book still shows somebody who is not in it.
for i = 1, 100 do s:send(jo, ("save %d Kontakt %d"):format(200000 + i, i)) end
s:send(bo, "text " .. jo.number .. " Neue Nummer")
assert(one.contacts[bo.number] and texts(one.contacts[bo.number].history) == "< Neue Nummer")
s.sim:leave(1)
jo, one = s:join(1, "Jo")
assert(one.contacts[bo.number].unread == 1 and #one.contacts[number].history == 1)

local stderr = io.stderr
io.stderr = {write = function() end}
local link, database = Scene.scripted()
s = Scene.new(database)
jo, one = s:join(1, "Jo")
bo, two = s:join(2, "Bo")
database:update()
local function write(text)
    local contact = one.contacts[bo.number]
    contact.draft, contact.pending = text, text
    s:send(jo, "text " .. bo.number .. " " .. text)
    return contact
end
require("games.linden.social.phonebook").open(one, bo.number)

-- Nothing appears before the database has answered, and then the draft is done.
link.status = "pending"
local contact = write("Hallo")
database:update()
assert(contact.pending and #contact.history == 0 and not next(two.contacts))
link.status = "done"
database:update()
assert(not contact.pending and contact.draft == "" and texts(contact.history) == "> Hallo")
assert(texts(two.contacts[jo.number].history) == "< Hallo")

-- Without any answer the draft is free again after ten seconds.
contact.draft, contact.pending, contact.sentAt = "Hallo?", "Hallo?", clock.now()
Sync.expire(one, contact)
assert(contact.pending == "Hallo?")
Scene.passed = Scene.passed + Sync.patience
Sync.expire(one, contact)
assert(not contact.pending and contact.draft == "Hallo?" and one.alert.detail == "Keine Antwort vom Server")

-- A refused message leaves the draft where it is.
link.status = "refused"
write("Abgelehnt")
database:update()
assert(not contact.pending and contact.draft == "Abgelehnt" and one.alert.failed and #contact.history == 1)
assert(one.alert.detail == "Der Server kann gerade nichts speichern" and #two.contacts[jo.number].history == 1)

-- A lost connection: the message fails after five seconds and must not appear later, not even in the database.
link.status, link.down = "offline", true
write("Verloren")
database:update()
assert(contact.pending == "Verloren", "The connection may come back at once")
s.sim.tick = s.sim.tick + Outbox.patience
s.service:update()
assert(not contact.pending and contact.draft == "Verloren" and #contact.history == 1)
local count = #link.sent
s:send(jo, "text " .. bo.number .. " Gleich noch mal")
assert(one.alert.failed and database:waiting() == 2, "Without the database nothing is accepted")

-- While the database is away, nothing is promised that a restart would undo.
for _, data in ipairs({"wipe " .. bo.number, "block " .. bo.number .. " 1", "profile Kutter"}) do
    one.alert = nil
    s:send(jo, data)
    assert(one.alert.detail == "Der Server kann gerade nichts speichern", data)
end
jo.phone.contacts[bo.number] = {number = bo.number, name = "Bo"}
s:send(jo, "forget " .. bo.number)
assert(jo.phone.contacts[bo.number] and one.profile == "Jo" and database:waiting() == 2 and #contact.history == 1)
jo.phone.contacts[bo.number] = nil
link.status, link.down, Scene.passed = "done", nil, Scene.passed + 2
database:update()
assert(link.sent[#link.sent].sql:match("^DELETE FROM messages WHERE id") and link.sent[#link.sent - 1].values[4] == "text Verloren")
assert(link.sent[#link.sent].values[1] == link.sent[#link.sent - 1].values[1] and #link.sent == count + 2)
assert(#contact.history == 1 and #two.contacts[jo.number].history == 1)
write("Verloren")
database:update()
assert(contact.draft == "" and texts(contact.history) == "> Hallo|> Verloren")

-- Whoever leaves before the answer finds the message later. Nobody else on the same slot receives it.
link.status = "pending"
write("Kurz vor Schluss")
database:update()
s.sim:leave(1)
s.sim:leave(2)
local _, guest = s:join(1, "Gast")
link.status = "done"
database:update()
assert(not next(guest.contacts))
bo, two = s:join(2, "Bo")
assert(two:unread() == 3 and texts(read(s, bo, jo.number)) == "< Hallo|< Verloren|< Kurz vor Schluss")

-- A figure that is replaced meanwhile leaves no copy behind.
link.status = "pending"
s:send(bo, "text " .. jo.number .. " Von der alten Figur")
local former = bo.number
s.sim:leave(2)
s:join(2, "Bo", true)
link.status = "done"
database:update()
assert(not s.service.messages.books[former] and #s.service.messages.books[jo.number][former] == 4)
Scene.close()
io.stderr = stderr
