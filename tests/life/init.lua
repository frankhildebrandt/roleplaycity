local Round = require("tests.life.round")
local Money = require("games.linden.economy.money")
local Homes = require("games.linden.housing.homes")
local Wire = require("games.linden.photos.wire")
local r = Round.new()

local function company(c, command, status)
    local mail = c.inbox.business
    local prev = mail.state
    local text = command == "view" and command or prev.ticket .. " " .. command
    c:action("app business " .. text)
    r:wait(command, function() return mail.state ~= prev end)
    assert(mail.status == status, command .. " returned " .. tostring(mail.status))
    return mail.state
end

local function home(c)
    return c.inbox.housing.homes.backbord
end

local function change(c, command)
    local revision = home(c).revision
    c:action("app housing backbord " .. revision .. " " .. command)
    r:wait(command, function() return home(c).revision > revision end)
end

local function open(c)
    c:action("app photos open")
    r:wait("Inselgram", function() return c.inbox.photos.ready end)
    return c.inbox.photos
end

local function introduce(a, b)
    r:at(a, 0, 5)
    r:at(b, 1, 5)
    a:action("app offer " .. b.id)
    r:wait("exchange", function() return b.inbox.invite end)
    b:action("app agree " .. b.inbox.invite.number)
    r:wait("contacts", function() return a.inbox.contacts[b.inbox.number] and b.inbox.contacts[a.inbox.number] end)
end

local a = r:join("Account_A", "Nora Strand")
local b = r:join("Account_B", "Jan Herbst")
local passerby = r:join("Account_C", "Selma West")
introduce(a, b)
assert(not next(passerby.inbox.contacts))
company(a, "view", "ready")
company(a, "found Hafenpost", "founded")
company(a, "deposit 2500", "paid")
company(a, "hire " .. b.inbox.number .. " sell 150", "sent")
r:wait("offer", function() return b.inbox.business.status == "offered" end)
company(b, "accept 1", "signed")
r:wait("signed", function() return a.inbox.business.status == "signed" end)
assert(not passerby.inbox.business.state)
require("tests.life.ride")(r, a, b, passerby)

local flat = Homes[1]
r:at(a, Homes.point(flat.site, -.42, -1.3))
r:at(b, Homes.point(flat.site, .42, -1.3))
change(a, "rent")
local bank = Money.bank - 2500 - flat.rent
assert(home(a).role == "owner" and r.sim.players[a.id].economy.bank == bank)
-- A quote created before the rent payment must never authorize the next debit.
assert(company(a, "deposit 2500", "changed").bank == bank)
r:at(a, Homes.point(flat.site, -3.3, -3.05))
change(a, "set 1 chair")
change(a, "grant " .. b.inbox.number)
r:wait("keys", function() return home(b).role == "key" and home(passerby).role == "occupied" end)
assert(home(b).items[1] == "chair" and #home(passerby).keys == 0)
local feed = open(a)
local other = open(b)
local pixels = ("\0\255\nX"):rep(Wire.bytes/4)
a:action("app photos publish 71 Einzug im Möwenhof")
Wire.send(pixels, Wire.upload, "part 71 ", function(part) a:action("app photos " .. part) end)
r:wait("feed", function() return feed.items[1] and other.items[1] end)
assert(not other.picture and not next(passerby.inbox.photos.items))
local album, slot = feed.key, a.id
local first, second = a.inbox.number, b.inbox.number
a:action("app group Hafenpost")
r:wait("work chat", function() return a.inbox.rooms[1] end)
local room = a.inbox.rooms[1].number
a:action("app invite " .. room .. " " .. second)
r:wait("invite", function() return b.inbox.groups[room] end)
b:action("app accept " .. room)
r:wait("members", function() return b.inbox.groups[room].members end)
assert(not passerby.inbox.groups[room] and not next(passerby.inbox.contacts))
r:drop(b)
r:wait("offline", function() return not a.inbox.contacts[second].slot end)
a:action("app text " .. second .. " Der Schlüssel ist für dich")
a:action("app text " .. room .. " Morgen zur ersten Schicht")
r:wait("offline messages", function()
    return a.inbox.contacts[second].history[1] and a.inbox.groups[room].history[1]
end)
r:stop()
r:start()
b = r:join("Account_B", "Jan Herbst")
a = r:join("Account_A", "Nora Strand")
assert(b.id == slot and home(b).role == "key" and home(a).role == "owner")
assert(a.inbox.number == first and b.inbox.number == second)
r:wait("return", function() return b.inbox.contacts[first] and b.inbox.contacts[first].slot == a.id end)
assert(b.inbox.ownerName == "Jan Herbst" and b.inbox.contacts[first].history[1].text == "Der Schlüssel ist für dich")
assert(b.inbox.groups[room].history[1].author == "Nora Strand")
assert(b.inbox.groups[room].history[1].text == "Morgen zur ersten Schicht")
assert(home(a).items[1] == "chair" and #home(a).keys == 1)
local restored = company(a, "view", "ready")
assert(restored.firm.bank == 2500 and restored.bank == bank)
assert(company(b, "view", "ready").job.wage == 150)
assert(open(a).key == album)
other = open(b)
local id = other.items[1].id
other.loading = {id = id}
b:action("app photos image " .. id)
r:wait("download", function() return other.picture end)
assert(other.picture.pixels == pixels and other.key ~= album)
-- The same connected player exchanges the old role for a new one, with no client restart.
local employee = r.sim.players[b.id]
employee.resetGranted = true
b:action("reset 35 " .. b.profile.code .. " Marie Nord")
r:wait("reset", function() return b.profile.status == "reset" and home(b) end)
assert(b.inbox.ownerName == "Marie Nord" and b.inbox.number ~= second)
assert(not next(b.inbox.contacts) and not next(b.inbox.groups) and not b.inbox.photos.key)
assert(home(b).role == "occupied" and not company(b, "view", "ready").job)
r:wait("revoke", function() return not a.inbox.contacts[second] and #home(a).keys == 0 end)
assert(not next(company(a, "view", "ready").firm.staff))
assert(open(b).key ~= other.key)
r:finish()
print("PASS Inselleben | three clients, lease, job, photo, offline SMS, group, reversed slots and character reset")
