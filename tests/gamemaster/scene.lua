local Environment = require("games.linden.environment")
local Fixture = require("tests.admin.fixture")
local Protocol = require("engine.protocol")
-- A game master, three players and the sky of a server, asked through the ordinary server dispatch. Numbers stand for
-- connections, because a guest role puts another object in the place of the player.
local Scene = {gamemaster = 1, near = 2, far = 3, klint = 4}
Scene.__index = Scene

function Scene.new(store, database)
    local f, _, _, server = Fixture(store, database)
    local self = setmetatable({f = f, sim = f.sim, server = server, tools = f.sim.service.gamemaster}, Scene)
    self.sim.environment = Environment.new()
    self.sim.introduce = function(id, status) f.inbox[id] = f.inbox[id]:follow(status) end
    for id, name in pairs({[2] = "Ben", [3] = "Ida", [4] = "Nora"}) do f:join(id, name) end
    self:put(1, -108, 80)
    self:put(2, -104, 80)
    self:put(3, -108, 180)
    self:put(4, self.sim.players[4].x, 20000)
    self:grant(1, {gamemaster = true})
    return self
end

function Scene:player(id) return self.sim.players[id] end
function Scene:inbox(id) return self.f.inbox[id] end

function Scene:put(id, x, z)
    local player = self.sim.players[id]
    player.x, player.z, player.move, player.speed = x, z, nil, 0
    self.sim.interest:update(player)
    self.sim.world.occupants:update(player)
end

-- The gateway knows the account, no matter which figure is played.
function Scene:grant(id, roles)
    local player = self.sim.players[id]
    self.server.admissions.records[id] = {name = player.account or player.name, roles = roles}
    player.teamRoles = roles
    self:wait(1)
end

-- Connect once more with the same account and roles.
function Scene:rejoin(id)
    self.sim:leave(id)
    local entry = self.server.admissions.records[id]
    self.f:join(id, entry.name)
    self:grant(id, entry.roles)
end

-- Let time pass for the services without moving anybody.
function Scene:wait(seconds)
    for _ = 1, seconds * 2 do
        self.sim.tick = self.sim.tick + 30
        self.tools:update()
    end
end

-- Send a request and return the status of the answer, or nothing if there was none.
function Scene:ask(id, request)
    self.sim.tick, self.f.sent = self.sim.tick + 15, {}
    self.server:receive(id, Protocol.events, "app " .. request)
    for _, entry in ipairs(self.f.sent) do
        local note = entry[1] == id and entry[2]:match("^direct note (%l+)$")
        if note then return note end
    end
end

function Scene:direct(request, status)
    local answer = self:ask(Scene.gamemaster, "direct " .. request)
    assert(answer == status, ("%s returned %s instead of %s"):format(request, tostring(answer), tostring(status)))
end

-- The messages somebody received for the last request.
function Scene:heard(id, pattern)
    local list = {}
    for _, entry in ipairs(self.f.sent) do
        if entry[1] == id and entry[2]:find(pattern) then list[#list + 1] = entry[2] end
    end
    return list
end

return Scene
