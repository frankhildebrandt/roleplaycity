local Game = require("games.linden")
local Server = require("engine.server")
local World = require("engine.world")
local Client = require("engine.client.session")
local Storage = require("tests.storage")
local Round = {}
Round.__index = Round
local address = "127.0.0.1"

function Round.new()
    local self = setmetatable({disk = Storage.new(), accounts = {}, clients = {}}, Round)
    self:start()
    return self
end

-- Start with a new store and no in-memory state, even on the second visit.
function Round:start()
    self.server = Server.new(Game, {host = address, port = 0, characters = true, profiles = self.disk:open()})
    self.sim = self.server.sim
end

function Round:wait(label, ready)
    local limit = clock.now()+5
    repeat
        self.server:poll(1)
        self.server:update()
        for c in pairs(self.clients) do
            c:poll(c.listen)
            assert(not c.closed, c.status)
        end
        if ready() then return end
    until clock.now() >= limit
    error("Lindenholm loopback timeout on " .. label)
end

function Round:join(login, name)
    local c = Client.new(Game, {name = login, host = address, port = self.server.host:port()})
    local world = World.new(Game.layout)
    Game.prepare(world)
    c.replication = Game.replication.receiver(world)
    self.accounts[login] = true
    self.clients[c] = true
    local receive = c.receive
    function c:receive(channel, data, voice)
        assert(not data:find("Account_", 1, true), "Exposed admission name")
        return receive(self, channel, data, voice)
    end
    self:wait("welcome", function() return c.profile and c.players[c.id] end)
    if not c.profile.created then
        c:action("start 28 " .. c.profile.code .. " " .. name)
    end
    self:wait("character", function()
        return c.profile.created and c.inbox.number and c.inbox.housing.homes.backbord
    end)
    assert(c.profile.name == name)
    return c
end

-- Skip the walk between distant fixtures. All actions, acknowledgements and voice still use ENet.
function Round:at(c, x, z)
    local p, world = self.sim.players[c.id], self.sim.world
    assert(not p.state.car and not world:blocked(x, z, Game.radius, p), c.profile.name)
    p.x, p.z = x, z
    self.sim.interest:update(p)
    world.occupants:update(p)
end

function Round:drop(c)
    local id = c.id
    self.clients[c] = nil
    c:close("Test ended")
    self:wait("disconnect", function() return not self.sim.players[id] end)
end

function Round:stop()
    while next(self.clients) do self:drop(next(self.clients)) end
    assert(self.sim:flush())
end

function Round:finish()
    self:stop()
    local names = {}
    for login in pairs(self.accounts) do names[#names+1] = login end
    self.disk:close(names)
end

return Round
