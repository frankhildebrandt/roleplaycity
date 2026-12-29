local Game = require("games.linden")
local Money = require("games.linden.economy.money")
local Places = require("games.linden.economy.places")
local Server = require("engine.server")
local Session = require("engine.client.session")
local disk = require("tests.smartphone.storage").new()
local store = disk:open()
local address, active = "127.0.0.1", {}
local server = Server.new(Game, {host = address, port = 0, characters = true, profiles = store})

local function await(condition)
    local deadline = clock.now() + 3
    repeat
        server:poll(1)
        server:update()
        for client in pairs(active) do client:poll() end
        if condition() then return end
    until clock.now() > deadline
    error("Economy network timeout")
end

local function connect(name)
    local client = Session.new(Game, {host = address, port = server.host:port(), name = name})
    active[client] = true
    await(function() return client.profile and client.players[client.id] end)
    assert(not client.inbox.economy and not client.profile.economy)
    if not client.profile.created then
        local draft = client.inbox
        client:action("app econ view")
        client:action("start 24 " .. client.profile.code .. " " .. name .. " West")
        await(function() return client.profile.created end)
        assert(client.inbox ~= draft and not client.inbox.economy)
        assert(client.inbox.number and client.inbox.number == server.sim.players[client.id].number)
    end
    return client
end

local function ask(client, action, status)
    local previous = client.inbox.economy
    client:action("app econ " .. action)
    await(function() return client.inbox.economy ~= previous end)
    local answer = client.inbox.economy
    assert(answer.status == status, answer.status)
    return answer.state
end

local function connectNumbers(a, b, first)
    local left, right = server.sim.players[a.id], server.sim.players[b.id]
    left.x, left.z, right.x, right.z = 0, 5, 1, 5
    if first then
        a:action("app offer " .. b.id)
        await(function() return b.inbox.invite end)
        b:action("app agree " .. b.inbox.invite.number)
    end
    await(function()
        local to, from = a.inbox.contacts[b.inbox.number], b.inbox.contacts[a.inbox.number]
        return to and to.slot == b.id and from and from.slot == a.id
    end)
    assert(left.contacts[right.number] == right and right.contacts[left.number] == left)
end

local function drop(client)
    local id = client.id
    active[client] = nil
    client:close("Test disconnect")
    await(function() return not server.sim.players[id] end)
end

-- Losing the target before submission must not pay whoever takes their network slot.
local a, b = connect("Mira"), connect("Emil")
connectNumbers(a, b, true)
local start = ask(a, "view", "ready")
assert(not b.inbox.economy and not b.players[a.id].economy)
local old = start.revision .. " give " .. b.inbox.number .. " 135"
local slot = b.id
drop(b)
local stranger = connect("Lea")
assert(stranger.id == slot)
assert(ask(a, old, "contact").cash == Money.cash and not stranger.inbox.credit)
b = connect("Emil")
assert(b.id ~= slot and ask(b, "view", "ready").cash == Money.cash)
connectNumbers(a, b)

-- Closing before flushing the client's queue leaves both balances alone.
a:action("app econ " .. start.revision .. " give " .. b.inbox.number .. " 135")
drop(a)
a = connect("Mira")
assert(ask(a, "view", "ready").cash == Money.cash and ask(b, "view", "ready").cash == Money.cash)
connectNumbers(a, b)

-- Commit, lose both responses, then reconnect on different slots. Even a repeated request pays once.
local request = start.revision .. " give " .. b.inbox.number .. " 135"
local oldSender, oldTarget = a.id, b.id
active[a], active[b] = nil, nil
a:action("app econ " .. request)
a:action("app econ " .. request)
a.host:flush()
await(function() return server.sim.players[b.id].economy.cash == Money.cash + 135 end)
assert(not b.inbox.credit and a.inbox.economy.state.cash == Money.cash)
drop(a)
drop(b)
b, a = connect("Emil"), connect("Mira")
assert(a.id ~= oldSender and b.id ~= oldTarget)
local left, right = ask(a, "view", "ready"), ask(b, "view", "ready")
assert(left.cash == Money.cash - 135 and right.cash == Money.cash + 135)
assert(ask(a, request, "changed").cash == left.cash)
assert(not stranger.inbox.credit and not stranger.inbox.economy)
connectNumbers(a, b)
local sender = server.sim.players[a.id]
sender.x, sender.z = Places.shop.x, Places.shop.z + 1
local wire = left.revision .. " wire " .. b.inbox.number .. " 205"
assert(ask(a, wire, "paid").bank == Money.bank - 205)
await(function() return b.inbox.credit end)
assert(b.inbox.credit.amount == 205 and ask(b, "view", "ready").bank == Money.bank + 205)

-- A gated character replacement clears the old inbox and contacts but cannot repeat a grant.
sender.resetGranted = true
local old = a.inbox
a:action("reset 32 " .. a.profile.code .. " Lea Nord")
await(function() return a.profile.status == "reset" end)
assert(a.inbox ~= old and a.inbox.number and a.inbox.number == server.sim.players[a.id].number)
assert(not a.inbox.economy and not next(a.inbox.contacts))
assert(a.inbox.ownerName == "Lea Nord" and a.inbox.number ~= old.number)
local reset = ask(a, "view", "ready")
assert(reset.cash == left.cash and reset.bank == Money.bank - 205)
assert(ask(a, wire, "changed").bank == reset.bank)
drop(a)
a = connect("Mira")
local restored = ask(a, "view", "ready")
assert(restored.cash == reset.cash and restored.bank == reset.bank and a.profile.name == "Lea Nord")
assert(not a.inbox.credit and not stranger.inbox.economy)
drop(a)
drop(b)
drop(stranger)
assert(server.sim:flush())
disk:close({"Mira", "Emil", "Lea"})
