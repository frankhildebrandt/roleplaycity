local Holdings = require("tests.holdings")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Profiles = require("engine.profiles")
local Places = require("games.linden.economy.places")
local Consume = require("games.linden.consume")
local Fixture = {}
Fixture.__index = Fixture

function Fixture.new(store, database)
    if not store then
        store = Profiles.temporary(Game.capacity)
        local write, writePair, writeAll = store.write, store.writePair, store.writeAll
        function store:write(name, data)
            return not self.failed and write(self, name, data)
        end
        function store:writePair(...)
            return not self.failed and writePair(self, ...)
        end
        function store:writeAll(...)
            return not self.failed and writeAll(self, ...)
        end
    end
    local sim = Simulation.new(Game, store)
    local self = setmetatable({sim = sim, store = store, inbox = {}, sent = {}}, Fixture)
    sim.service = Game.service.new(sim, function(id, message)
        self.sent[#self.sent+1] = {id, message}
        self.inbox[id]:receive(message)
    end, database)
    return self
end

function Fixture:join(id, name, draft)
    local p = assert(self.sim:join(id, name))
    self.inbox[id] = Game.inbox.new()
    Game.characters.join(p)
    self.sim.service:join(p)
    if not draft and not p.created then
        assert(Holdings.start(self.sim, p, "start 29 " .. p.state.look .. " " .. name .. " West") == "saved")
        p = self.sim.players[id]
        -- Public-world scenarios begin after admission, at the original Lindenkai meeting point.
        local start = Game.spawn(id, name)
        p.x, p.z, p.yaw = start.x, start.z, start.yaw
        self.sim.interest:update(p)
        self.sim.world.occupants:update(p)
    end
    return p, self.inbox[id]
end

function Fixture:send(p, message)
    self.sim.tick = self.sim.tick + 30
    self.sim.service:receive(p, message)
end

-- Skip movement and physics when exercising long periods of connected time.
function Fixture:advance(seconds)
    local Service = require("games.linden.economy.service")
    for _ = 1, seconds * 60 do
        self.sim.tick = self.sim.tick + 1
        for _, p in pairs(self.sim.players) do
            if p.created then Service.step(self.sim.service, p) end
        end
    end
end

-- Let somebody stand until they have finished eating, drinking or smoking and return the last answer. Without an effect
-- the economy stays as it was.
function Fixture:finish(p)
    self.inbox[p.id].economy, p.speed = nil, 0
    while p.meal do Consume.step(self.sim.service, p, 0.25) end
    return self.inbox[p.id].economy or {status = self.sent[#self.sent][2]:match("^econ meal (%a+)$"), state = p.economy}
end

-- Ask the economy and expect an answer. Whoever expects the effect of an article also waits until it is used up.
function Fixture:action(p, action, expected, revision)
    if not action:find("^view") then action = (revision or p.economy.revision) .. " " .. action end
    local inbox = self.inbox[p.id]
    inbox.economy = nil
    self:send(p, "econ " .. action)
    local response = assert(inbox.economy, action)
    if response.status == "started" and expected ~= "started" then response = self:finish(p) end
    assert(response.status == expected, action .. " returned " .. response.status .. " instead of " .. expected)
    return response.state
end

-- Stand on the public side, clear of the counter, stools and neighbouring walls.
function Fixture:visit(p, id)
    local site = Places[id]
    if id == "pizzeria" then
        p.x, p.z = site.x - 1.52, site.z
    elseif id == "lindwurm" then
        p.x, p.z = site.x, site.z - 1.1
    else
        p.x, p.z = site.x, site.z + ((id == "shop" or id == "klintvane") and 1 or 1.52)
    end
    assert(not self.sim.world:blocked(p.x, p.z, Game.radius), id)
    assert(Places.at(self.sim.world, p) == id, id)
end

return Fixture
