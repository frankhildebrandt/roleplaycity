local Service = require("games.linden.photos.service")
local Inbox = require("games.linden.photos.inbox")
local Profiles = require("engine.profiles")
local Fixture = {}
Fixture.__index = Fixture

function Fixture.new(store)
    local sim = {tick = 0, players = {}, profiles = {store = store or Profiles.temporary(8)}}
    local self = setmetatable({sim = sim}, Fixture)
    self.service = Service.new({sim = sim, send = function(id, data)
        assert(#data + 4 <= 1100 and data:sub(1, 7) == "photos ")
        local player = assert(sim.players[id])
        assert(not data:find("Account_", 1, true))
        local payload = data:sub(8)
        player.messages = player.messages + 1
        if payload:sub(1, 5) == "part " then player.parts = player.parts + 1 end
        player.last = payload
        player.inbox:receive(payload)
    end})
    return self
end

function Fixture:join(id, name, reset)
    local player = {id = id, name = "Account_" .. name, characterName = name .. " West", resetUsed = reset,
        number = "47" .. id, inbox = Inbox.new(), messages = 0, parts = 0}
    self.sim.players[id] = player
    self.service:join(player)
    assert(player.messages == 0)
    return player
end

function Fixture:ask(player, payload, elapsed)
    self.sim.tick = self.sim.tick + (elapsed or 300)
    assert(#payload + #"app photos " <= 420)
    self.service:receive(player, payload)
    return player.last
end

return Fixture
