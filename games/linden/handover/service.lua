-- The movement with which two people hand each other what they have traded. Everything is booked before, so this only shows
-- it: both turn to each other, the hands meet, and whatever interrupts them merely ends the picture.
local Combat = require("games.linden.combat")
local Consume = require("games.linden.consume")
local Luggage = require("games.linden.economy.luggage")
local Reach = require("games.linden.handover.reach")
-- Seconds until the hands meet and until they are back again.
local Service = {contact = 0.9, length = 1.9}
Service.__index = Service
local right, left = Luggage.places.right, Luggage.places.left

function Service.new(exchange)
    return setmetatable({exchange = exchange, sim = exchange.sim, active = {}}, Service)
end

local function finish(self, pair)
    self.active[pair] = nil
    for _, player in ipairs({pair.from, pair.to}) do
        local s = player.state
        player.handover, s.pass, s.passLeft, s.passPeer, s.passGood, s.passed = nil, nil, nil, nil, nil, nil
    end
end

-- Whether the other one sits or stands rather to the left than ahead.
local function beside(player, peer)
    local dx, dz, c, s = peer.x - player.x, peer.z - player.z, math.cos(player.yaw), math.sin(player.yaw)
    return dz * s - dx * c > math.abs(dx * s + dz * c)
end

-- A free hand, the right one first, unless the left one is nearer.
local function lefty(player, peer)
    local slots = player.economy.worn.slots
    return slots[left] == nil and (slots[right] ~= nil or beside(player, peer))
end

-- Turn to each other, unless a seat decides where somebody looks.
local function reach(self, player, peer, role, good)
    Combat.holster(player)
    Consume.stop(self.exchange, player)
    local s = player.state
    if not s.sitting then player.yaw = math.atan2(player.x - peer.x, player.z - peer.z) end
    s.pass, s.passPeer, s.passGood = role, peer.id, good
    s.passLeft = lefty(player, peer) or nil
end

-- "good" is an article that everybody saw before. Without it both hold a neutral bundle.
function Service:show(from, to, good)
    local pair = {from = from, to = to, started = self.sim.tick}
    from.handover, to.handover, self.active[pair] = pair, pair, true
    reach(self, from, to, 1, good)
    reach(self, to, from, 2, good)
end

local function busy(player)
    return Reach.stuck(player) or player.state.device or player.state.weapon or (player.state.wave or 0) > 0
end

function Service:update()
    for pair in pairs(self.active) do
        local from, to, elapsed = pair.from, pair.to, (self.sim.tick - pair.started) / 60
        if elapsed >= Service.length or busy(from) or busy(to) or not Reach.to(self.sim.world, from, to, Reach.slack) then
            finish(self, pair)
        elseif elapsed >= Service.contact then
            from.state.passed, to.state.passed = true, true
        end
    end
end

function Service:interrupt(player)
    if player.handover then finish(self, player.handover) end
end

return Service
