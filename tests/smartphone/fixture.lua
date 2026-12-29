local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Profiles = require("engine.profiles")
local Fixture = {}
Fixture.__index = Fixture

-- Restart with fresh runtime state. Reuse only the profile store and its in-memory phone archive.
function Fixture.new(previous)
    local store = previous and previous.store or Profiles.temporary(128)
    local sim = Simulation.new(Game, store)
    local self = setmetatable({sim = sim, store = store, inbox = {}, sent = {}, writes = 0}, Fixture)
    sim.service = Game.service.new(sim, function(id, message)
        assert(not message:find("priv_", 1, true), "Exposed internal identity")
        assert(#message+4 <= 1152, "Oversize event")
        self.sent[#self.sent+1] = {id, message}
        self.inbox[id]:receive(message)
    end)
    local phone = sim.service.phone
    self.archive = phone.archive
    phone.archive = {
        get = function(_, key)
            if self.readError == true or key == self.readError then return nil, "unavailable" end
            return self.archive:get(key)
        end,
        write = function(_, records)
            self.writes = self.writes+1
            if self.writeError then return false end
            return self.archive:write(records)
        end,
    }
    return self
end

function Fixture:join(id, account, name)
    local sim, inbox = self.sim, Game.inbox.new()
    self.inbox[id] = inbox
    local player = assert(sim:join(id, "priv_" .. account))
    Game.characters.join(player)
    sim.service:join(player)
    if not player.created then
        assert(not player.number and not inbox.number)
        if not name then return player, inbox end
        local request = "start 29 " .. player.state.look .. " " .. name
        assert(Game.characters.request(sim, player, request) == "saved")
        player = sim.players[id]
    end
    player.x, player.z = (id%3)*0.4, 5
    assert(player.name == "priv_" .. account and player.number == inbox.number)
    return player, inbox
end

function Fixture:send(player, message, instant)
    assert(#message+4 <= 420)
    if not instant then self.sim.tick = self.sim.tick + 30 end
    self.sim.service:receive(player, message)
end

function Fixture:exchange(a, b)
    self:send(a, "offer " .. b.id)
    local invite = assert(self.inbox[b.id].invite)
    assert(invite.number ~= a.number and invite.name == a.characterName)
    self:send(b, "agree " .. invite.number)
    assert(a.contacts[b.number] == b and b.contacts[a.number] == a)
end

function Fixture:reset(player, name)
    player.resetGranted = true
    self.sim.tick = self.sim.tick + 30
    local request = "reset 32 " .. player.state.look .. " " .. name
    assert(Game.characters.request(self.sim, player, request) == "reset")
    return self.sim.players[player.id]
end

return Fixture
