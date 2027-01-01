local Kit = require("tests.luggage")
local Fixture = require("tests.admin.fixture")
local Game = require("games.linden")
local Money = require("games.linden.economy.money")
local Grants = require("games.linden.admin.grants")
local f, p, inbox, server = Fixture()
local peer, other = f:join(2, "Leitung")
local peerBefore = Game.profile.encode(peer)
local function request(verb, value, status)
    return f:admin(p, verb .. " " .. p.economy.revision .. " " .. value, status)
end

-- Receiving the owner's wire message does not grant another character any rights.
local none = {support = true, moderation = true, team = true, development = true, admin = true}
f:roles(peer, none)
for _, action in ipairs({"view", "cash 1 500", "item 1 apple", "vehicle 1", "immortal 1", "flight fly", "debug 1"}) do
    f:admin(peer, action)
end
assert(not other.admin and not peer.admin and not peer.flight)
assert(Game.profile.encode(peer) == peerBefore)
local draft = f:join(3, "Draft", true)
f:roles(draft, {leadership = true})
assert(not draft.admin)

-- A burst cannot debit or credit past the request budget. Even a busy reply requires the live role.
for _ = 1, 5 do Game.admin.receive(server, p, "view") end
local amount = p.economy.cash
server.admissions.records[p.id].roles = {support=true}
Game.admin.receive(server, p, "cash " .. p.economy.revision .. " 1")
assert(not p.admin and not inbox.admin and p.economy.cash == amount)
f:roles(p, {leadership=true})
for _ = 1, 5 do Game.admin.receive(server, p, "view") end
Game.admin.receive(server, p, "cash " .. p.economy.revision .. " 1")
assert(inbox.admin.status == "busy" and p.economy.cash == amount)

local before = Game.profile.encode(p)
for _, text in ipairs({"0", "011", "-1", "12.5", "1e2", "1000001", "500 2", "500\0", "99999999999"}) do
    request("cash", text, "invalid")
end
for _, text in ipairs({"pocket", "stack", "boat", "1", "apple 2", "wallet"}) do
    request("item", text, "invalid")
end
f:admin(p, "cash 0 1", "changed")
f:admin(p, "immortal 2", "invalid")
f:admin(p, "debug 1 2", "invalid")
f:admin(p, "vehicle 99", "invalid")
f:admin(p, "flight unknown", "invalid")
f:admin(p, "cash " .. string.rep("0", 70))
assert(Game.profile.encode(p) == before)
f.store.failed = true
request("cash", "1", "error")
request("item", "pack", "error")
assert(Game.profile.encode(p) == before)
f.store.failed = false

local first = p.economy.revision
request("cash", tostring(Grants.limit), "paid")
f:admin(p, "cash " .. first .. " " .. Grants.limit, "changed")
assert(p.economy.cash == Money.cash + Grants.limit and inbox.admin.cash == p.economy.cash)
request("item", "apple", "added")
inbox.keyRevision = p.economy.revision
request("item", "pack", "added")
assert(inbox.keyRevision == p.economy.revision)
request("item", "pack", "added")
request("item", "pack", "added")
request("item", "pack", "full")
request("item", "unknown", "invalid")
request("item", "locker", "added")
request("item", "locker", "owned")
assert(Kit.count(p.economy.pocket, "apple") == 1 and Kit.worn(p.economy, "right").id == "pack" and p.economy.locker)
local saved = assert(Game.profile.encode(p))
assert(f.store:read(p.name) == saved and Game.profile.encode(peer) == peerBefore)
p.economy.pocket, p.economy.worn.slots = Kit.fill("pocket", {apple = 32}), {}
request("item", "apple", "full")
p.economy.cash = Money.limit
request("cash", "1", "limit")
assert(p.economy.cash == Money.limit)

-- Losing leadership resumes the private timer even when the character stays connected.
p.economy.effect, p.economy.remaining = "beer", 17
f:admin(p, "immortal 1", "updated")
assert(inbox.conditions.frozen == 17)

-- The current slot and the account in its admission both have to match.
server.admissions.records[p.id].name = peer.name
f:admin(p, "immortal 1", "off")
assert(not p.admin and not inbox.admin)
assert(not inbox.conditions.frozen and math.ceil(inbox.conditions.expires - clock.now()) == 17)
local stale = p
f.sim:leave(p.id)
p = f:join(1, "Guest")
f:roles(p, {leadership = true})
local value = p.economy.cash
Game.admin.receive(server, stale, "cash " .. p.economy.revision .. " 100")
assert(p.economy.cash == value)
f.sim:leave(p.id)
p, inbox = f:join(1, "Test")
assert(not p.admin and not inbox.admin and p.economy.cash == Money.limit and Kit.count(p.economy.pocket, "apple") == 32)
