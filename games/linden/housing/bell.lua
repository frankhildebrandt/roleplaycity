local Homes = require("games.linden.housing.homes")
local Bell = {}
Bell.__index = Bell
local wait = 45*60

function Bell.new(service)
    return setmetatable({service = service, visits = {}, serial = 0}, Bell)
end

-- A ticket is scoped to the visitor object and its current host. Neither phone numbers nor slots are keys.
function Bell:ring(player, flat, lease)
    if not Homes.atBell(flat, player) then return "door" end
    local service = self.service
    if self.visits[player] then return "pending" end
    local tick = service.sim.tick
    if tick < (player.nextBell or 0) then return "wait" end
    player.nextBell = tick + 10*60
    local host = service.online[lease.tenant]
    if not host or host.economy.rest > 0 then return "silent" end
    self.serial = self.serial+1
    local ticket = tostring(self.serial)
    self.visits[player] = {flat = flat, ticket = ticket, host = host, deadline = tick+wait}
    service:send(host, ("ring %s %s %s"):format(flat.id, ticket, player.characterName))
    return "rang"
end

local function clear(service, visit)
    service:send(visit.host, "gone " .. visit.flat.id .. " " .. visit.ticket)
end

function Bell:cancel(player, reason)
    local visit = self.visits[player]
    if not visit then return end
    self.visits[player] = nil
    if not visit.accepted then clear(self.service, visit) end
    if reason then
        self.service:state(player, visit.flat)
        self.service:note(player, visit.flat, reason)
    end
end

function Bell:answer(host, flat, ticket, admit)
    local service = self.service
    for peer, visit in pairs(self.visits) do
        if visit.host == host and visit.flat == flat and visit.ticket == ticket and not visit.accepted then
            if service.sim.players[peer.id] ~= peer or service.sim.tick >= visit.deadline or not Homes.atBell(flat, peer) then
                self:cancel(peer, "expired")
                return "expired"
            end
            if not admit then
                self:cancel(peer, "refused")
                return "declined"
            end
            clear(service, visit)
            visit.accepted, visit.deadline, visit.host = true, service.sim.tick+wait, nil
            local door = service.doors[flat.id]
            service.sim.world.open[door.id] = true
            service:closeSoon(door)
            service:state(peer, flat)
            service:note(peer, flat, "admitted")
            return "opened"
        end
    end
    return "expired"
end

function Bell:admitted(player, flat)
    local visit = self.visits[player]
    if not visit or visit.flat ~= flat or not visit.accepted then return false end
    if visit.inside then return Homes.at(player.x, player.z) == flat end
    return self.service.sim.tick < visit.deadline
end

-- Once across the threshold, the invitation lasts until the guest leaves the flat or disconnects.
function Bell:update(tick)
    for peer, visit in pairs(self.visits) do
        if visit.accepted and Homes.at(peer.x, peer.z) == visit.flat then
            visit.inside = true
        elseif visit.inside then
            self:cancel(peer, "departed")
        elseif tick >= visit.deadline or not Homes.atBell(visit.flat, peer) then
            self:cancel(peer, "expired")
        end
    end
end

function Bell:leave(player)
    self:cancel(player)
    for peer, visit in pairs(self.visits) do
        if visit.host == player and not visit.accepted then self:cancel(peer, "silent") end
    end
end

return Bell
