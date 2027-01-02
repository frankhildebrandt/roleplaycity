-- Mail of Packet Row: only an address is known of anybody, mails wait for people who are away and are kept until deleted.
local Letter = require("games.linden.social.mail.letter")
local Mail = require("games.linden.social.mail")
local Outbox = require("games.linden.social.outbox")
local Scene = require("tests.phone_scene")
local Sync = require("games.linden.social.mail.inbox")
Scene.open()

local function list(s, player, folder)
    s:send(player, "mail list " .. folder)
    return s.inbox[player.id].mail.answers["list " .. folder]
end

local function open(s, player, id)
    s:send(player, "mail open " .. id)
    return s.inbox[player.id].mail.answers["open " .. id]
end

local function subjects(mails)
    local names = {}
    for i, mail in ipairs(mails) do names[i] = mail.subject end
    return table.concat(names, "|")
end

-- The pause between two mails has passed.
local function write(s, player, to, subject, body)
    s.sim.tick = s.sim.tick + Mail.pause
    s:send(player, ("mail send %s\t%s\n%s"):format(to, subject, body))
end

local s = Scene.new()
local jo, one = s:join(1, "Jo")
local bo, two = s:join(2, "Bo")
local mo, three = s:join(3, "Mo")
assert(one.mail.address == false and one.mail.unread == 0)

-- An address is chosen once, is unique and has a fixed form.
write(s, jo, "kutter", "Hallo", "Ohne Adresse")
assert(one.alert.detail == "Eingabe ungültig")
for _, bad in ipairs({"", "ab", ("x"):rep(21), "Kutter", "-ab", "ab.", "a b", "käpten", "a@b", "a\tb"}) do
    s:send(jo, "mail claim " .. bad)
    assert(one.mail.address == false and one.alert.detail == "Eingabe ungültig", bad)
end
s:send(jo, "mail claim kutter.7")
assert(one.mail.address == "kutter.7")
s:send(bo, "mail claim kutter.7")
assert(two.mail.address == false and two.alert.detail == "Diese Adresse ist schon vergeben")
s:send(bo, "mail claim gewitter")
s:send(mo, "mail claim moewe")
s:send(jo, "mail claim anders")
assert(one.mail.address == "kutter.7" and one.alert.detail == "Eingabe ungültig")

-- A mail needs a reader, a subject and a text. It may be long and have several paragraphs.
for _, bad in ipairs({{"niemand", "a", "b"}, {"gewitter", " ", "b"}, {"gewitter", "a", " \n "}, {"gewitter", ("x"):rep(61), "b"},
                      {"gewitter", "a", ("x"):rep(2001)}, {"gewitter", "a", "b\tc"}, {"kutter.7", "a", "b"}}) do
    write(s, jo, unpack(bad))
    assert(one.alert.failed and #list(s, jo, "out") == 0 and #list(s, bo, "in") == 0)
end
local text = "Hallo Bo,\n\nder Kutter läuft um acht aus.\n" .. ("ß"):rep(Letter.body - 47) .. "\nJo"
write(s, jo, " Gewitter@PacketRow.Klint ", "Ausfahrt am Montag", "\n" .. text .. "\n ")
assert(one.alert.detail == "Mail gesendet" and two.mail.unread == 1)
assert(two.alert.title == "kutter.7@packetrow.klint" and two.alert.detail == "Ausfahrt am Montag" and two.alert.app == "mail")
local inbox = list(s, bo, "in")
assert(#inbox == 1 and inbox[1].unread and inbox[1].address == "kutter.7" and not s:heard(2, "läuft um acht"))
local mail = open(s, bo, inbox[1].id)
assert(mail.body == text and mail.subject == "Ausfahrt am Montag" and not mail.out and two.mail.unread == 0)
assert(not list(s, bo, "in")[1].unread)
mail = open(s, jo, list(s, jo, "out")[1].id)
assert(mail.out and mail.address == "gewitter" and mail.body == text and #list(s, jo, "in") == 0)

-- Nothing connects an address with a number or a figure, and nobody else hears of a mail.
for _, secret in ipairs({jo.number, "Jo "}) do assert(not s:heard(2, secret), secret) end
assert(not s:heard(1, bo.number) and not s:heard(3, "Ausfahrt") and not s:heard(3, "kutter.7"))
assert(open(s, mo, inbox[1].id).gone)
s:send(mo, "mail delete " .. inbox[1].id)
assert(three.alert.detail == "Die Mail gibt es nicht mehr" and #list(s, bo, "in") == 1)

-- Twenty seconds lie between two mails.
write(s, bo, "kutter.7", "Re: Ausfahrt", "Bin dabei")
s:send(bo, "mail send kutter.7\tNoch was\nZu schnell")
assert(two.alert.detail == "Zwischen zwei Mails liegen 20 Sekunden" and #list(s, jo, "in") == 1)

-- Mails wait for somebody who is away. What has been read does not count again.
s.sim:leave(2)
write(s, jo, "gewitter", "Neue Zeit", "Erst um neun")
write(s, mo, "gewitter", "Fundsache", "Dein Schlüssel liegt im Café")
bo, two = s:join(2, "Bo")
assert(two.mail.address == "gewitter" and two.mail.unread == 2 and subjects(list(s, bo, "in")) == "Fundsache|Neue Zeit|Ausfahrt am Montag")

-- Deleting only affects the own copy.
s:send(bo, "mail delete " .. list(s, bo, "in")[2].id)
assert(two.mail.unread == 1 and subjects(list(s, bo, "in")) == "Fundsache|Ausfahrt am Montag")
assert(subjects(list(s, jo, "out")) == "Neue Zeit|Ausfahrt am Montag")

-- Whoever is blocked, by address or by number, does not notice. Nothing arrives, neither now nor later.
local function ignored(player)
    local arrived = s.service.mail.boxes[bo.number]["in"]
    local count = #arrived
    write(s, player, "gewitter", "Hallo", "Hallo")
    assert(s.inbox[player.id].alert.detail == "Mail gesendet" and list(s, player, "out")[1].subject == "Hallo")
    assert(#arrived == count)
end
s:send(bo, "mail block 1 moewe")
s:send(bo, "mail blocks")
assert(two.mail.answers.blocks[1] == "moewe")
ignored(mo)
s.sim:leave(2)
ignored(mo)
bo, two = s:join(2, "Bo")
write(s, bo, "moewe", "Nein", "Nein")
assert(two.alert.detail == "Du hast diese Adresse blockiert")
s:send(bo, "mail block 1 gibtesnicht")
assert(two.alert.detail == "Eingabe ungültig")
s:send(bo, "mail block 0 moewe")
s:send(bo, "mail blocks")
assert(#two.mail.answers.blocks == 0)
write(s, mo, "gewitter", "Wieder da", "Danke")
assert(subjects(list(s, bo, "in")):match("^Wieder da"))
s:send(bo, "block " .. jo.number .. " 1")
ignored(jo)
write(s, bo, "kutter.7", "Von mir", "Das verrät die Nummer nicht")
assert(two.alert.detail == "Mail gesendet")
s:send(bo, "block " .. jo.number .. " 0")

-- A page that came too early asks again by itself. A deletion without effect must not go unnoticed.
one.alert = nil
for _ = 1, 9 do s.service:receive(jo, "mail list in") end
assert(s:heard(1, "mail refused list wait") and not one.alert)
one.mail.pending = {at = clock.now()}
s.service:receive(jo, "mail delete 1")
assert(one.alert.detail == "Bitte kurz warten" and one.mail.pending, "Only the mail itself unlocks its draft")
one.mail.pending = nil

-- Long rows of blanks must not keep the server busy.
local blanks, started = (" "):rep(8000), os.clock()
for _, bad in ipairs({"a" .. blanks .. "b\tx\ny", "gewitter\ta" .. blanks .. "b\ny", "gewitter\tx\na" .. blanks .. "b"}) do
    s:send(mo, "mail send " .. bad)
    assert(three.alert.failed)
end
assert(os.clock() - started < 0.05)

-- Each folder keeps the latest fifty.
for i = 1, 55 do write(s, mo, "gewitter", "Nr. " .. i, "x") end
inbox = list(s, bo, "in")
assert(#inbox == Mail.most and inbox[1].subject == "Nr. 55" and inbox[50].subject == "Nr. 6" and #list(s, mo, "out") == Mail.most)
for _, data in ipairs(s.wire[2]) do assert(#data < 14000, "The transport takes up to 16 KB") end

-- Nonsense changes nothing.
for _, data in ipairs({"", "send", "send gewitter", "send gewitter\tx", "list", "list all", "open", "open x", "delete", "delete x",
                       "block", "block 2 moewe", "block 1", "claim", "purge 1", "blocked", "\n", "list in\nx"}) do
    s:send(mo, "mail " .. data)
end
assert(#list(s, bo, "in") == Mail.most)

-- A new figure begins without a mailbox. Its old address is gone for good, and what it wrote stays with the others.
local former, post = bo.number, s.service.mail
s:send(bo, "mail block 1 moewe")
s.sim:leave(2)
bo, two = s:join(2, "Bo", true)
assert(post.addresses[former] == nil and not post.boxes[former] and not post.blocks[former])
assert(two.mail.address == false and two.mail.unread == 0 and #list(s, bo, "in") == 0)
s:send(bo, "mail claim gewitter")
assert(two.alert.detail == "Diese Adresse ist schon vergeben")
write(s, jo, "gewitter", "Hallo", "Hallo")
assert(one.alert.detail == "Diese Adresse nimmt keine Post an" and subjects(list(s, jo, "in")) == "Von mir|Re: Ausfahrt")

-- Without an answer the draft is free again after ten seconds.
local late = {at = clock.now()}
one.mail.pending = late
Sync.expire(one)
assert(one.mail.pending == late)
Scene.passed = Scene.passed + Sync.patience
Sync.expire(one)
assert(not one.mail.pending and one.alert.failed and one.alert.detail == "Keine Antwort vom Server")

-- With a database a mail counts as sent once it is stored. Otherwise nobody sees it and its author may try again at once.
local stderr = io.stderr
io.stderr = {write = function() end}
local link, database = Scene.scripted()
s = Scene.new(database)
jo, one = s:join(1, "Jo")
bo, two = s:join(2, "Bo")

-- An address counts once it is stored. Until then it is reserved, and a failure releases it.
link.status = "pending"
s:send(jo, "mail claim kutter")
database:update()
s:send(jo, "mail claim anders")
s:send(bo, "mail claim kutter")
assert(not one.mail.address and one.alert.detail == "Bitte kurz warten" and two.alert.detail == "Diese Adresse ist schon vergeben")
link.status = "refused"
database:update()
assert(not one.mail.address and one.alert.detail == "Der Server kann gerade nichts speichern")
link.status = "pending"
s:send(jo, "mail claim kutter")
database:update()
s.sim.tick = s.sim.tick + Outbox.patience
s.service:update()
assert(not one.mail.address and not s.service.mail.owners.kutter)
-- Somebody else takes the address before the late answer arrives. That answer must not count for them.
local count = #link.sent
s:send(bo, "mail claim kutter")
link.status = "done"
database:update()
assert(two.mail.address == "kutter" and s.service.mail.owners.kutter == bo.number and #link.sent == count + 2)
assert(link.sent[count + 1].sql:match("^DELETE FROM mail_accounts WHERE address") and link.sent[count + 1].values[1] == "kutter")
s.service.mail.owners.kutter, s.service.mail.addresses[bo.number] = nil, nil
s:send(jo, "mail claim kutter")
s:send(bo, "mail claim gewitter")
database:update()
assert(one.mail.address == "kutter" and two.mail.address == "gewitter")

-- Whoever begins anew meanwhile leaves the address behind, but the new figure may choose one.
local mo = s:join(3, "Mo")
link.status = "pending"
s:send(mo, "mail claim moewe")
database:update()
s.sim:leave(3)
mo, three = s:join(3, "Mo", true)
link.status = "done"
database:update()
assert(three.mail.address == false and s.service.mail.owners.moewe == "")
s:send(mo, "mail claim moewe2")
database:update()
assert(three.mail.address == "moewe2")

link.status = "pending"
one.mail.pending = {}
local draft = one.mail.pending
write(s, jo, "gewitter", "Eins", "Text")
database:update()
assert(one.mail.pending == draft and two.mail.unread == 0 and not s:heard(1, "mail sent"))
link.status = "done"
database:update()
assert(draft.sent and not one.mail.pending and two.mail.unread == 1)
link.status, one.mail.pending = "refused", {}
draft = one.mail.pending
write(s, jo, "gewitter", "Zwei", "Text")
database:update()
assert(not draft.sent and not one.mail.pending and one.alert.failed and one.alert.detail == "Der Server kann gerade nichts speichern")
link.status, link.down, one.mail.pending = "offline", true, draft
s:send(jo, "mail send gewitter\tDrei\nText")
database:update()
assert(one.mail.pending == draft, "The pause does not count after a failure")
s.sim.tick = s.sim.tick + Outbox.patience
s.service:update()
assert(not draft.sent and not one.mail.pending and two.mail.unread == 1 and #list(s, jo, "out") == 1)
s:send(jo, "mail send gewitter\tVier\nText")
assert(one.alert.detail == "Der Server kann gerade nichts speichern")
local sentID = list(s, jo, "out")[1].id
for _, data in ipairs({"mail delete " .. sentID, "mail block 1 gewitter"}) do
    one.alert = nil
    s:send(jo, data)
    assert(one.alert.detail == "Der Server kann gerade nichts speichern", data)
end
s:send(jo, "mail blocks")
assert(#list(s, jo, "out") == 1 and #one.mail.answers.blocks == 0 and database:waiting() == 2)
link.status, link.down, Scene.passed = "done", nil, Scene.passed + 2
database:update()
assert(link.sent[#link.sent].sql:match("^DELETE FROM mails WHERE id") and two.mail.unread == 1)
s:send(jo, "mail send gewitter\tFünf\nText")
database:update()
assert(subjects(list(s, bo, "in")) == "Fünf|Eins")
Scene.close()
io.stderr = stderr
