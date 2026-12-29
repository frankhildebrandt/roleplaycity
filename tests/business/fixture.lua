local Archive = require("engine.archive")
local identity = require("games.linden.life.identity")
local Record = require("games.linden.economy.record")
local Service = require("games.linden.business.service")
local Inbox = require("games.linden.business.inbox")
local Fixture = {}
Fixture.__index = Fixture

local function copy(t)
    if type(t) ~= "table" then return t end
    local data = {}
    for k, v in pairs(t) do data[k] = copy(v) end
    return data
end

-- Each read returns an independent snapshot, including after a refused commit.
local function memory()
    local store = {profiles = {}, attempts = 0}
    function store:get(key)
        assert(key == "firms")
        if self.unreadable then return nil, "inaccessible" end
        return copy(self.data)
    end
    function store:write(values, players)
        self.attempts = self.attempts + 1
        assert(not self.unreadable and values.firms and #players <= 2)
        local profiles = {}
        for _, p in ipairs(players) do
            assert(not profiles[p.name])
            profiles[p.name] = assert(Record.encode(p.economy))
        end
        if self.fail then return false end
        self.data, self.last = copy(values.firms), profiles
        for name, value in pairs(profiles) do self.profiles[name] = value end
        return true
    end
    return store
end

function Fixture.new(previous)
    local world = {height = function() return 0 end, trace = function(w) return w.blocked and .4 or 1 end}
    local sim = {tick = 0, players = {}, world = world}
    local self = setmetatable({sim = sim, store = previous or memory(), sent = {}, number = 4100}, Fixture)
    local function send(id, data)
        assert(data:sub(1, 9) == "business " and #data < 8192)
        local p = assert(sim.players[id])
        for _, other in pairs(sim.players) do assert(not data:find(identity(other), 1, true)) end
        self.sent[#self.sent+1] = {to = id, data = data}
        p.notice = p.mail:receive(data:sub(10))
    end
    local factory = Archive.new
    Archive.new = function(s, name) assert(s == sim and name == "business") return self.store end
    self.service = Service.new({sim = sim, send = send})
    Archive.new = factory
    return self
end

function Fixture:join(id, name, reset, expected)
    self.number = self.number + 1
    local p = {
        id = id, name = name, resetUsed = reset, created = true, characterName = name .. " West",
        x = id, z = 5, state = {floor = 0}, number = tostring(self.number), contacts = {}, mail = Inbox.new(),
        economy = Record.decode(self.store.profiles[name]) or Record.new(),
    }
    self.sim.players[id] = p
    self.service:join(p)
    self:act(p, "view", expected or "ready")
    return p
end

function Fixture:leave(p)
    self.service:leave(p)
    for _, contact in pairs(p.contacts) do contact.contacts[p.number] = nil end
    self.sim.players[p.id] = nil
end

function Fixture:connect(a, b)
    a.contacts[b.number], b.contacts[a.number] = b, a
end

function Fixture:act(player, action, expected, ticket)
    self.sim.tick = self.sim.tick + 30
    local message = action
    if action ~= "view" then message = (ticket or player.mail.state.ticket) .. " " .. action end
    player.mail.status = nil
    self.service:receive(player, message)
    local actual = player.mail.status
    assert(actual == expected, action .. " expected " .. expected .. ", got " .. tostring(actual))
    return player.mail.state
end

return Fixture
