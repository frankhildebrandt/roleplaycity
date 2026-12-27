local World = require("engine.world")
local Interest = require("engine.interest")
local Protocol = require("engine.protocol")
local Simulation = {}
Simulation.__index = Simulation
Simulation.dt = 1 / 60

function Simulation.new(game)
    return setmetatable({
        game = game, world = World.new(game.layout), interest = Interest.new(game.layout.size),
        players = {}, count = 0, tick = 0,
    }, Simulation)
end

function Simulation:join(id, name)
    if self.players[id] or self.count >= self.game.capacity then return end
    local player = self.game.spawn(id, name)
    player.voiceBudget = 6
    self.players[id] = player
    self.interest:update(player)
    self.count = self.count + 1
    return player
end

function Simulation:leave(id)
    local player = self.players[id]
    if not player then return end
    if self.service then self.service:leave(player) end
    self.interest:remove(player)
    self.players[id] = nil
    self.count = self.count - 1
end

function Simulation:input(player, move)
    player.move, player.lastInput = move, self.tick
end

function Simulation:step()
    self.tick = self.tick + 1
    for _, player in pairs(self.players) do
        if player.lastInput and self.tick - player.lastInput > 15 then player.move = nil end
        player.voiceBudget = math.min(6, player.voiceBudget + 50 * self.dt)
        self.game.step(self.world, player, player.move, self.dt)
        self.interest:update(player)
    end
    if self.service and self.tick % 6 == 0 then self.service:update() end
    if self.tick % 120 == 0 then self.world.grid:prune(self.players, 2) end
end

function Simulation:action(player, action)
    if not self.game.action or self.tick < (player.nextAction or 0) then return false end
    if not self.game.action(self.world, player, self.players, action) then return false end
    self.interest:update(player)
    player.nextAction = self.tick + 8
    return true
end

-- Never route a stale direct frame to the room, or a room frame to a new line.
function Simulation:voice(speaker, packet, deliver, line)
    local voice = self.game.voice
    if not voice or speaker.voiceBudget < 1 or not opus.valid(packet) then return end
    speaker.voiceBudget = speaker.voiceBudget - 1
    local route, peer
    if self.service then route, peer = self.service:line(speaker) end
    if line ~= route then return end
    if line then
        deliver(peer, Protocol.audio(packet, line))
        return
    end
    local range = voice.range(speaker)
    self.interest:near(speaker, range, function(listener)
        if listener == speaker then return end
        local gain = math.floor(voice.gain(self.world, speaker, listener) * 255 + 0.5)
        if gain > 0 then
            deliver(listener.id, string.char(speaker.id, math.min(255, gain)) .. packet)
        end
    end)
end

return Simulation
