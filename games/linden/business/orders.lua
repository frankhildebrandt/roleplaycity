local identity = require("games.linden.life.identity")
local Rules = require("games.linden.business.rules")
local Orders = {}
Orders.__index = Orders

function Orders.new(sim)
    return setmetatable({sim = sim, online = {}, list = {}, notices = {}, serial = 0}, Orders)
end

function Orders:contact(player, number)
    if self.sim.players[player.id] ~= player or not player.number or not player.contacts then return end
    local peer = player.contacts[number]
    if peer and peer ~= player and peer.number == number and peer.created and peer.name ~= player.name
        and peer.contacts and peer.contacts[player.number] == player and self.sim.players[peer.id] == peer
        and self.online[identity(peer)] == peer then return peer end
end

function Orders.side(order, player)
    if player == order.owner then return "owner" end
    if player == order.peer then return "peer" end
    if player == order.worker then return "worker" end
end

-- Promises reserve units and funds, never change the inventory or balance by themselves.
function Orders:reserved(owner)
    local reserved = {buy = {}, sell = {}, bank = 0}
    for _, order in pairs(self.list) do
        if order.owner == owner and order.good then
            local units = reserved[order.kind]
            units[order.good] = (units[order.good] or 0) + order.count
            reserved.bank = reserved.bank + order.wage + (order.kind == "buy" and order.amount or 0)
        end
    end
    return reserved
end

function Orders:count(player)
    local count = 0
    for _, order in pairs(self.list) do
        if Orders.side(order, player) then count = count + 1 end
    end
    return count
end

function Orders:offered(player)
    for _, order in pairs(self.list) do
        if order.kind == "hire" and order.peer == player then return true end
    end
end

function Orders:note(order, status)
    self.notices[order.owner], self.notices[order.peer] = status, status
    if order.worker then self.notices[order.worker] = status end
end

function Orders:add(order)
    for _, p in ipairs({order.owner, order.peer, order.worker}) do
        if self:count(p) >= Rules.orders then return "pending" end
    end
    self.serial = self.serial + 1
    order.id, order.expires = tostring(self.serial), self.sim.tick + Rules.timeout
    self.list[order.id] = order
    self:note(order, "offered")
    return "sent"
end

function Orders:remove(order, status)
    self.list[order.id] = nil
    self:note(order, status)
    return status
end

-- Changing a contract invalidates only this person's assignments and proposed terms.
function Orders:detach(owner, worker, renewed)
    if not worker then return end
    for _, order in pairs(self.list) do
        local assigned = order.worker == worker or order.kind == "hire" and order.peer == worker
        if order ~= renewed and order.owner == owner and assigned then
            self:remove(order, "cancelled")
        end
    end
    if owner then self.notices[owner] = "ended" end
    self.notices[worker] = "ended"
end

function Orders:leave(player)
    self.online[identity(player)] = nil
    for _, order in pairs(self.list) do
        if Orders.side(order, player) then self:remove(order, "cancelled") end
    end
    self.notices[player] = nil
end

function Orders:expire(tick)
    for _, order in pairs(self.list) do
        if tick >= order.expires then self:remove(order, "expired") end
    end
end

return Orders
