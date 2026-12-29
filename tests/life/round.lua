local Game = require("games.linden")
local Server = require("engine.server")
local Client = require("engine.client.session")
local Profiles = require("engine.profiles")
local Files = require("engine.records")
local Round = {}
Round.__index = Round
local address = "127.0.0.1"

function Round.new()
    local directory = os.tmpname()
    os.remove(directory)
    assert(os.ensureDirectory(directory))
    local self = setmetatable({directory = directory, files = {}, clients = {}}, Round)
    self:start()
    return self
end

-- Start with a new store and no in-memory state, even on the second visit.
function Round:start()
    local directory, files = self.directory, self.files
    local store = Profiles.new(directory)
    function store:writeGroup(changes)
        local ok = Profiles.writeGroup(self, changes)
        if not ok then return false end
        for id in pairs(changes) do
            local domain, key = id:match("^([^/]+)/(.+)$")
            if domain then files[directory .. "/world-" .. domain .. "-" .. Files.hex(key) .. ".dat"] = true end
        end
        return true
    end
    self.server = Server.new(Game, {host = address, port = 0, characters = true, profiles = store})
    self.sim, self.store = self.server.sim, store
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
    self.files[self.store:path(login)] = true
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
    for path in pairs(self.files) do assert(os.remove(path)) end
    os.remove(self.directory)
end

return Round
