-- Slipping somebody a single thing or a part of a stack without asking and without them noticing. Only the sender gets an
-- answer. The other one finds the thing in their bags, and neither a message nor the state of anybody tells who it was.
-- Others around see the same short reach as at a door, whether it worked or not. What they already see in a hand or in the
-- open holster would vanish in front of them, so it has to be put away first.
local Account = require("games.linden.handover.account")
local Acts = require("games.linden.activities")
local Exhibits = require("games.linden.police.exhibits")
local Reach = require("games.linden.handover.reach")
local Record = require("games.linden.economy.record")
local Transfer = require("games.linden.handover.transfer")
local visible = require("games.linden.slip.visible")
-- Seconds between two attempts, and the short pause after one that failed before anything could be seen.
local Service = {pause = 10, retry = 0.5}
Service.__index = Service

function Service.new(exchange)
    return setmetatable({exchange = exchange, sim = exchange.sim}, Service)
end

-- Why nothing can be slipped right now. What keeps the other one busy does not matter, except for a table on which every
-- thing counts.
local function hindered(self, player, peer)
    if not peer or not peer.created or not peer.number or peer.dead then return "offline" end
    if not Reach.free(player) or player.trade or self.exchange.police:working(player) then return "busy" end
    if not Reach.slip(self.sim.world, player, peer) then return "far" end
    if peer.trade then return "busy" end
end

local function move(player)
    if not player.state.sitting then Acts.begin(player, 1) end
end

local function slip(self, player, data)
    local id, key, slot, count, good = data:match("^(%d%d?%d?) ([%w_%-]+) ([1-9]%d?%d?) (%d%d?%d?) (%w+)$")
    if not id then return "invalid" end
    if self.sim.tick < (player.nextSlip or 0) then return "wait" end
    player.nextSlip = self.sim.tick + Service.retry * 60
    local peer = self.sim.players[tonumber(id)]
    local reason = hindered(self, player, peer)
    if reason then return reason end
    local draft = Record.copy(player.economy)
    local bag, thing = Transfer.find(draft, key, tonumber(slot))
    if not thing or thing.id ~= good then return "changed" end
    if thing.slots then return "bag" end
    if visible(draft, bag, good, player.state.weapon) then return "seen" end
    local serials = self.exchange.police.firearms:serials(player, draft)
    local package = Transfer.take(draft, serials, key, tonumber(slot), tonumber(count))
    if not package then return "changed" end
    player.nextSlip = self.sim.tick + Service.pause * 60
    move(player)
    local failure = Transfer.slip(self.exchange, player, draft, peer, package)
    if not failure then Account.note(self.exchange, "slip", player, peer, {package}) end
    return failure, package
end

function Service:receive(player, data)
    if self.sim.players[player.id] ~= player or not player.created then return end
    local reason, package = slip(self, player, data)
    self.exchange.send(player.id, reason and "slip refused " .. reason or "slip done " .. Exhibits.title(package))
end

return Service
