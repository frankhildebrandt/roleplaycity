local Doors = require("games.linden.doors")
local Leases = require("games.linden.klint.homes.leases")
local Levels = require("games.linden.levels")
local Roster = require("games.linden.jobs.roster")
-- Ringing at a locked flat. Everybody online with a key hears it on their phone and can let the visitor in from anywhere.
-- A visitor who walks away or hides ends the ring. Nobody learns whether the people with a key are online.
local Bell = {life = 30*60, pause = 10*60, stay = 45*60, reach = 4}
Bell.__index = Bell

function Bell.new(exchange)
    return setmetatable({exchange = exchange, rings = {}, last = 0}, Bell)
end

-- Everybody online who may answer. A blocked number does not ring.
local function residents(self, lease, visitor)
    local list = {}
    for _, peer in pairs(self.exchange.sim.players) do
        local entry = peer.phone and peer ~= visitor and peer.phone.contacts[visitor.number]
        if peer.phone and peer ~= visitor and Leases.holds(lease, Roster.figure(peer)) and not (entry and entry.blocked) then
            list[peer] = entry and entry.name or "Unbekannt"
        end
    end
    return list
end

local function present(ring)
    local p, door = ring.visitor, ring.door
    return not p.hidden and (p.state.floor or 0) == door.floor and (p.x - door.x)^2 + (p.z - door.z)^2 < Bell.reach^2
end

-- The ring is over. An admitted visitor can no longer open the door either.
local function finish(self, ring, note)
    self.rings[ring.ticket], ring.visitor.ring = nil, nil
    ring.lease.guests[ring.visitor] = nil
    for peer in pairs(ring.peers) do self.exchange.send(peer.id, "homes quiet " .. ring.ticket) end
    if note then self.exchange.send(ring.visitor.id, ("homes note %s %s"):format(note, ring.lease.unit)) end
end

function Bell:ring(visitor, lease, door)
    local tick = self.exchange.sim.tick
    if not visitor.number or tick < (visitor.nextRing or 0) then return end
    if visitor.ring then finish(self, visitor.ring) end
    self.last = self.last + 1
    local ring = {ticket = self.last, visitor = visitor, lease = lease, door = door, expires = tick + Bell.life,
                  peers = residents(self, lease, visitor)}
    self.rings[ring.ticket], visitor.ring, visitor.nextRing = ring, ring, tick + Bell.pause
    self.exchange.send(visitor.id, "homes note rang " .. lease.unit)
    for peer, name in pairs(ring.peers) do
        self.exchange.send(peer.id, ("homes ring %d %s %s"):format(ring.ticket, lease.unit, name))
    end
end

-- The ring that somebody may answer right now.
local function open(self, player, ticket)
    local ring = self.rings[tonumber(ticket)]
    return ring and ring.peers[player] and not ring.admitted and Leases.holds(ring.lease, Roster.figure(player)) and ring
end

-- Open the door for the visitor. If it jams they have a moment to open it themselves.
function Bell:admit(player, ticket)
    local ring = open(self, player, ticket)
    if not ring or not present(ring) then return "gone" end
    local sim, visitor = self.exchange.sim, ring.visitor
    ring.admitted, ring.expires = true, sim.tick + Bell.stay
    ring.lease.guests[visitor] = true
    for peer in pairs(ring.peers) do self.exchange.send(peer.id, "homes quiet " .. ring.ticket) end
    self.exchange.send(visitor.id, "homes note admitted " .. ring.lease.unit)
    if not sim.world.open[ring.door.id] then
        Doors.toggle(sim.world, visitor, Levels.peers(visitor, sim.players), ring.door, sim.game.radius)
    end
end

function Bell:decline(player, ticket)
    local ring = open(self, player, ticket)
    if not ring then return "gone" end
    finish(self, ring, "refused")
end

-- End everything at a flat whose contract is over.
function Bell:silence(lease)
    for _, ring in pairs(self.rings) do if ring.lease == lease then finish(self, ring) end end
end

function Bell:leave(player)
    if player.ring then finish(self, player.ring) end
    for _, ring in pairs(self.rings) do ring.peers[player] = nil end
end

function Bell:update()
    for _, ring in pairs(self.rings) do
        if self.exchange.sim.tick >= ring.expires then
            finish(self, ring, not ring.admitted and "unanswered")
        elseif not ring.admitted and not present(ring) then
            finish(self, ring)
        end
    end
end

return Bell
