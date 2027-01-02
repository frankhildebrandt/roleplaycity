local Game = require("games.linden")
local Holdings = require("tests.holdings")
local Profiles = require("engine.profiles")
local Protocol = require("engine.protocol")
local Server = require("engine.server")
-- Ten registered players on a server without a socket. Every answer also goes to the phone of a client.
local Crowd = {size = 10}
Crowd.__index = Crowd

function Crowd.new(collector)
    local self = setmetatable({collector = collector, inboxes = {}, profiles = {}, answers = 0}, Crowd)
    local listen, host = net.listen, {disconnect = function() end, flush = function() end, poll = function() return "" end}
    function host.send(_, id, _, _, data) self:answer(id, data) end
    net.listen = function() return host end
    self.server = Server.new(Game, {host = "127.0.0.1", port = 0, characters = true,
        profiles = Profiles.temporary(Game.capacity)})
    net.listen = listen
    self.sim = self.server.sim
    self.players = self.sim.players
    for id = 1, Crowd.size do self:admit(id) end
    return self
end

function Crowd:answer(id, data)
    if data:sub(1, 8) == "profile " then
        self.profiles[id] = Game.characters.parse(data)
        self.inboxes[id] = self.inboxes[id]:follow(self.profiles[id].status)
    end
    if data:sub(1, 4) ~= "app " then return end
    self.answers = self.answers + 1
    local inbox = self.inboxes[id]
    self.collector:try("client reads " .. data, inbox.receive, inbox, data:sub(5))
end

-- Join and register like a new client.
function Crowd:admit(id)
    self.inboxes[id] = Game.inbox.new()
    self.server.pending[id] = {deadline = math.huge}
    self.server:receive(id, Protocol.events, Protocol.join(Game, "Figur" .. id))
    local player = self.players[id]
    if player.created then return end
    local look = Holdings.basic(player.state.look)
    assert(Game.characters.request(self.sim, player, ("start 29 %s Nora%s West"):format(look, ("x"):rep(id))) == "saved")
    self.profiles[id] = Game.characters.parse(Game.characters.packet(self.players[id], "saved"))
end

local function shown(player)
    local words = {"rest=" .. player.economy.rest}
    for key, value in pairs(player.state) do words[#words + 1] = key .. "=" .. tostring(value) end
    table.sort(words)
    return table.concat(words, " ")
end

-- Ask as if the last request was long ago.
function Crowd:ask(id, request)
    local player = self.players[id]
    player.credits, player.tradeCredits, player.aidCredits = 6, 5, 4
    player.nextEdit, player.nextPost, player.nextCase = 0, 0, 0
    self.collector:try(function() return request .. " by " .. shown(player) end,
        self.server.receive, self.server, id, Protocol.events, request)
end

-- The network carries every figure and the profile can be saved, whatever the figure is doing.
local function readable(player)
    local state = Game.state.encode(player.state)
    assert(#state <= Protocol.stateLimit and state:match("^[%w_:~%-]+$") and Game.state.decode(state), "Nobody can read the state")
    assert(math.abs(player.yaw) <= 3.15, "Nobody can read the heading")
    assert(not player.created or player.guest or Game.profile.encode(player), "The profile cannot be saved")
end

function Crowd:step()
    self.collector:try("step", self.sim.step, self.sim)
    for id, player in pairs(self.players) do
        if (self.sim.tick + id) % Crowd.size == 0 then
            self.collector:try(function() return shown(player) end, readable, player)
        end
    end
    if self.sim.tick % 20 > 0 then return end
    self.collector:try("snapshots", function()
        local rows = Protocol.rows(self.sim)
        for _, player in pairs(self.players) do player.snapshots:encode(self.sim, player, rows, function() end) end
    end)
end

return Crowd
