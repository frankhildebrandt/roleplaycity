local Game = require("games.linden")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Profiles = require("engine.profiles")
local Money = require("games.linden.economy.money")
local Places = require("games.linden.economy.places")
local address, clients = "127.0.0.1", {}
local server = Server.new(Game, {host = address, port = 0, characters = true, profiles = Profiles.temporary(8)})

local function await(condition)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        for _, c in ipairs(clients) do c:poll() end
        if condition() then return end
    until clock.now() > deadline
    error("Business loopback timeout")
end

local function business(c, action, status)
    local mail = c.inbox.business
    local before = mail.state
    if action ~= "view" then action = before.ticket .. " " .. action end
    c:action("app business " .. action)
    await(function() return mail.state ~= before or mail.status == "busy" or mail.status == "unavailable" end)
    assert(mail.status == status, action .. " returned " .. tostring(mail.status))
    return mail.state
end

local function inventory(c, action)
    local before = c.inbox.economy
    c:action("app econ " .. (action and before.state.revision .. " " .. action or "view"))
    await(function() return c.inbox.economy ~= before end)
    return c.inbox.economy.state
end

local function connect(name)
    local c = Session.new(Game, {host = address, port = server.host:port(), name = name})
    clients[#clients+1] = c
    await(function() return c.profile and c.players[c.id] end)
    c:action("start 24 " .. c.profile.code .. " " .. name .. " West")
    await(function() return c.profile.created and c.inbox.number end)
    business(c, "view", "ready")
    local p = server.sim.players[c.id]
    p.x, p.z = c.id-1, 5
    return c
end

local function contacts(a, b)
    a:action("app offer " .. b.id)
    await(function() return b.inbox.invite end)
    b:action("app agree " .. b.inbox.invite.number)
    await(function() return a.inbox.contacts[b.inbox.number] and b.inbox.contacts[a.inbox.number] end)
end

-- A real café purchase supplies one pastry. Four independent clients complete its delivery.
local a, b, c, d = connect("Mira"), connect("Emil"), connect("Jan"), connect("Lea")
for _, peer in ipairs({b, c, d}) do contacts(a, peer) end
local supplier = server.sim.players[c.id]
supplier.x, supplier.z = Places.cafe.x, Places.cafe.z + 1.52
inventory(c)
assert(inventory(c, "buy pastry bank").pocket.pastry == 1)
supplier.x, supplier.z = 2, 5
business(a, "found Miras Küstenkorb", "founded")
business(a, "deposit 500", "paid")
business(a, "hire " .. b.inbox.number .. " sell 150", "sent")
await(function() return b.inbox.business.status == "offered" end)
business(b, "accept 1", "signed")
await(function() return a.inbox.business.status == "signed" end)
business(a, "buy " .. c.inbox.number .. " pastry 1 270 0", "sent")
await(function() return c.inbox.business.status == "offered" end)
business(c, "accept 2", "accepted")
await(function() return a.inbox.business.status == "accepted" end)
business(a, "deliver 2", "delivered")
assert(not inventory(c).pocket.pastry)
-- The seventh owner request exceeds the initial burst if all four loopback clients share one frame.
local nextQuote = server.sim.tick + 12
await(function() return server.sim.tick >= nextQuote end)
business(a, "sell " .. d.inbox.number .. " pastry 1 620 1", "sent")
await(function() return d.inbox.business.status == "offered" end)
business(d, "accept 3", "accepted")
await(function() return b.inbox.business.status == "accepted" end)
local pay = "app business " .. b.inbox.business.state.ticket .. " deliver 3"
b:action(pay)
b:action(pay)
await(function() return b.inbox.business.status == "changed" and a.inbox.business.status == "delivered" end)
local client = inventory(d)
assert(client.pocket.pastry == 1 and client.bank == Money.bank - 620)
assert(inventory(b).bank == Money.bank + 150 and inventory(c).bank == Money.bank + 60)
local firm = a.inbox.business.state.firm
assert(firm.bank == 700 and firm.stock.pastry.count == 0 and not d.inbox.business.state.firm)
for _, c in ipairs(clients) do c:close("Test disconnect") end
clients = {}
await(function() return server.sim.count == 0 end)
assert(server.sim:flush())
