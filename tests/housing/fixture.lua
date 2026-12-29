local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Profiles = require("engine.profiles")
local Homes = require("games.linden.housing.homes")
local Service = require("games.linden.housing.service")
local Fixture = {}
Fixture.__index = Fixture

-- Use the game's actual archive and character records with an isolated exchange for the housing channel.
function Fixture.new(store)
    store = store or Profiles.temporary(Game.capacity)
    local sim = Simulation.new(Game, store)
    local self = setmetatable({sim = sim, world = sim.world, store = store, sent = {}, serial = 4100}, Fixture)
    local function send(id, data)
        local payload = assert(data:match("^housing (.+)$"), data)
        assert(#data <= 420)
        for _, name in ipairs({"Nora", "Mira", "Emil", "Paul"}) do assert(not data:match(name .. "%-[01]")) end
        self.sent[#self.sent+1] = {id, payload}
        if self.receive then self.receive(id, payload) end
    end
    sim.world.exchange = {sim = sim, send = send}
    self.service = Service.new(sim.world.exchange)
    sim.world.exchange.housing = self.service
    return self
end

function Fixture:join(id, name, reset, before)
    local p = assert(self.sim:join(id, name))
    Game.characters.join(p)
    if not p.created then p.created, p.characterName, p.characterAge = true, name .. " West", 28 end
    if reset then p.resetUsed = true end
    self.serial = self.serial+1
    p.contacts, p.number = {}, tostring(self.serial)
    if before then before(p) end
    assert(self.sim.profiles:save(p))
    self.service:join(p)
    return p
end

function Fixture:leave(p)
    self.service:leave(p)
    self.sim:leave(p.id)
end

function Fixture:at(p, x, z, flat)
    p.x, p.z = Homes.point((flat or Homes[1]).site, x, z)
    self.sim.interest:update(p)
    self.world.occupants:update(p)
end

function Fixture:lease(flat)
    return self.service.leases.records[flat.id]
end

function Fixture:send(p, flat, action, expected, revision)
    self.sim.tick = self.sim.tick+30
    self.sent = {}
    self.service:receive(p, flat.id .. " " .. (revision or self:lease(flat).revision) .. " " .. action)
    local last = self.sent[#self.sent]
    assert(last and last[1] == p.id and last[2] == "note " .. flat.id .. " " .. expected,
        action .. " expected " .. expected .. ", got " .. (last and last[2] or "nothing"))
end

function Fixture:advance(ticks)
    self.sim.tick = self.sim.tick+ticks
    self.service:update(self.sim.tick)
    Game.updateDoors(self.world, self.sim.players, ticks/60, Game.radius)
end

function Fixture.connect(a, b)
    a.contacts[b.number], b.contacts[a.number] = b, a
end

return Fixture
