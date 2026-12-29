local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Profiles = require("engine.profiles")
local Files = require("engine.records")
local Money = require("games.linden.economy.money")
local Service = require("games.linden.business.service")
local Inbox = require("games.linden.business.inbox")
local directory = os.tmpname()
os.remove(directory)
assert(os.ensureDirectory(directory))

local function restart()
    local sim = Simulation.new(Game, Profiles.new(directory))
    local service = Service.new({sim = sim, send = function(id, message)
        assert(message:sub(1, 9) == "business ")
        sim.players[id].mail:receive(message:sub(10))
    end})
    local function act(p, command, status, ticket)
        sim.tick = sim.tick + 30
        if command ~= "view" then command = (ticket or p.mail.state.ticket) .. " " .. command end
        p.mail.status = nil
        service:receive(p, command)
        assert(p.mail.status == status, command .. " returned " .. tostring(p.mail.status))
    end
    local function join(id, name)
        local p = assert(sim:join(id, name))
        Game.characters.join(p)
        if not p.created then
            local request = "start 29 " .. p.state.look .. " " .. name .. " West"
            assert(Game.characters.request(sim, p, request) == "saved")
            p = sim.players[id]
        end
        p.mail, p.contacts, p.number = Inbox.new(), {}, tostring(4100+id)
        service:join(p)
        act(p, "view", "ready")
        return p
    end
    return join, act, sim.profiles.store
end

local join, act, store = restart()
local a, b, c = join(1, "Mira"), join(2, "Emil"), join(3, "Jan")
for _, peer in ipairs({b, c}) do a.contacts[peer.number], peer.contacts[a.number] = peer, a end
b.x, b.z, c.x, c.z = 0, 5, 1, 5
act(a, "found Miras Hafenladen", "founded")
act(a, "deposit 500", "paid")
act(a, "store bread 1", "moved")
act(a, "hire " .. b.number .. " sell 150", "sent")
act(b, "accept 1", "signed")
act(a, "sell " .. c.number .. " bread 1 620 1", "sent")
act(c, "accept 2", "accepted")

-- A refused rename before publication rolls back both live profiles, the salary and the stock.
local replace, fail = os.replace, directory .. "/profile-pair.txn"
os.replace = function(from, to) return to ~= fail and replace(from, to) end
act(b, "deliver 2", "error")
assert(a.mail.state.firm.bank == 500 and b.economy.bank == Money.bank and c.economy.pocket.bread == 1)

-- Failing after journal publication must recover the entire sale before another profile is read.
local ticket = b.mail.state.ticket
fail = store:path(c.name)
act(b, "deliver 2", "delivered")
assert(not store.clean and b.economy.bank == Money.bank + 150 and c.economy.pocket.bread == 2)
os.replace = replace
join, act, store = restart()
c, a, b = join(1, "Jan"), join(2, "Mira"), join(3, "Emil")
act(b, "deliver 2", "changed", ticket)
assert(a.mail.state.firm.bank == 970 and a.mail.state.firm.stock.bread.count == 0)
assert(a.economy.bank == Money.bank - 500 and not a.economy.pocket.bread)
assert(b.economy.bank == Money.bank + 150 and b.mail.state.job.wage == 150)
assert(c.economy.bank == Money.bank - 620 and c.economy.pocket.bread == 2)
assert(not next(a.mail.state.orders) and not next(c.mail.state.orders))
for _, p in ipairs({a, b, c}) do assert(os.remove(store:path(p.name))) end
assert(os.remove(directory .. "/world-business-" .. Files.hex("firms") .. ".dat"))
assert(os.remove(directory))
