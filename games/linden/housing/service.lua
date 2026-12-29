local Access = require("games.linden.housing.access")
local Actions = require("games.linden.economy.actions")
local Bell = require("games.linden.housing.bell")
local Furniture = require("games.linden.housing.furniture")
local Homes = require("games.linden.housing.homes")
local Leases = require("games.linden.housing.leases")
local Sync = require("games.linden.housing.sync")
local contract = require("games.linden.housing.contract")
local Service = {state = Sync.state}
Service.__index = Service

function Service.new(exchange)
    local self = setmetatable({
        exchange = exchange, sim = exchange.sim, identity = require("games.linden.life.identity"),
        leases = Leases.new(exchange.sim), online = {}, closers = {}, retired = {},
    }, Service)
    self.bell, self.doors = Bell.new(self), Access.bind(self)
    if self.leases then
        self:expire(math.floor(clock.unix()))
        for _, flat in ipairs(Homes) do Furniture.apply(self.sim.world, flat, self.leases.records[flat.id].items) end
    end
    return self
end

function Service:send(player, payload)
    if self.sim.players[player.id] == player then self.exchange.send(player.id, "housing " .. payload) end
end

function Service:note(player, flat, status)
    self:send(player, "note " .. flat.id .. " " .. status)
end

-- A prepaid lease ends at its stored timestamp, even if nobody was online when it expired.
function Service:expire(now)
    for _, flat in ipairs(Homes) do
        local old = self.leases.records[flat.id]
        if old.expires and old.expires <= now then
            self.leases.records[flat.id] = Leases.vacant(old.revision+1)
            Sync.changed(self, flat, old)
            local tenant = self.online[old.tenant]
            if tenant then self:note(tenant, flat, "ended") end
        end
    end
end

-- Only purchased property survives replacement. All keys and temporary contracts expire.
function Service:retire(who, successor)
    for _, flat in ipairs(Homes) do
        local old = self.leases.records[flat.id]
        if old.tenant == who or old.keys[who] then
            local draft = Leases.draft(old)
            if old.tenant ~= who then
                draft.keys[who] = nil
            elseif old.paid then
                draft.tenant, draft.keys = successor, {}
            else
                draft = Leases.vacant(draft.revision)
            end
            if self.leases:save(flat, draft) then
                self.retired[who] = successor
                return
            end
            Sync.changed(self, flat, old)
        end
    end
    self.retired[who] = nil
end

function Service:join(player)
    if not player.created then return end
    if self.leases then
        self:expire(math.floor(clock.unix()))
        if player.resetUsed then self:retire(self.identity({name = player.name}), self.identity(player)) end
    end
    self.online[self.identity(player)] = player
    local flat = Homes.at(player.x, player.z)
    if flat and Access.restricted(self, player, flat) then Access.exit(self.sim, player, flat) end
    if not self.leases then return self:send(player, "unavailable") end
    for _, home in ipairs(Homes) do self:state(player, home) end
end

function Service:leave(player)
    self.bell:leave(player)
    if player.created then self.online[self.identity(player)] = nil end
end

function Service:closeSoon(door)
    self.closers[door] = self.sim.tick+5*60
end

function Service:useDoor(player, door)
    if self.sim.players[player.id] ~= player then return false end
    local flat = Homes.byId[door.home]
    if Homes.at(player.x, player.z) ~= flat and Access.restricted(self, player, flat) then
        local lease = self.leases and self.leases.records[flat.id]
        self:receive(player, flat.id .. " " .. (lease and lease.revision or 0) .. " ring")
        return false
    end
    if self.leases and self.leases.records[flat.id].tenant then self:closeSoon(door) end
    return true
end

local function request(self, player, flat, revision, action)
    local now = math.floor(clock.unix())
    self:expire(now)
    local lease = self.leases.records[flat.id]
    if revision ~= tostring(lease.revision) then
        self:state(player, flat)
        return "changed"
    end
    if Actions.busy(player) then return "busy" end
    if action == "ring" then
        if not Access.restricted(self, player, flat) then return "unlocked" end
        return self.bell:ring(player, flat, lease)
    end
    local verb, ticket = action:match("^(%a+) (%d+)$")
    if verb == "admit" or verb == "decline" then
        if lease.tenant ~= self.identity(player) then return "denied" end
        return self.bell:answer(player, flat, ticket, verb == "admit")
    end
    if player.resetUsed and self.retired[self.identity({name = player.name})] then return "error" end
    local status, draft, delta = contract(self, player, flat, lease, action, now)
    if not draft then return status end
    local failure = self.leases:save(flat, draft, player, delta)
    if failure then return failure end
    Sync.changed(self, flat, lease)
    return status
end

function Service:receive(player, payload)
    if not player.created or self.sim.players[player.id] ~= player or player.economy.rest > 0
        or type(payload) ~= "string" or #payload > 96 then return end
    local id, revision, action = payload:match("^([%w_]+) (%d+) (.+)$")
    local flat, tick = Homes.byId[id], self.sim.tick
    if not flat then return end
    local credit = math.min(6, (player.homeCredit or 6)+(tick-(player.homeTick or tick))/15)
    if credit < 1 then
        if tick >= (player.homeNotice or 0) then
            self:note(player, flat, "wait")
            player.homeNotice = tick+30
        end
        return
    end
    player.homeCredit, player.homeTick = credit-1, tick
    self:note(player, flat, self.leases and request(self, player, flat, revision, action) or "error")
end

function Service:update(tick)
    tick = tick or self.sim.tick
    if self.leases and tick >= (self.nextCheck or 0) then
        self:expire(math.floor(clock.unix()))
        if next(self.retired) then self:retire(next(self.retired)) end
        self.nextCheck = tick+60
    end
    self.bell:update(tick)
    for _, player in pairs(self.sim.players) do
        local flat = Homes.at(player.x, player.z)
        if flat and Access.restricted(self, player, flat) then Access.exit(self.sim, player, flat) end
    end
    local world = self.sim.world
    for door, deadline in pairs(self.closers) do
        local state = world.doorState and world.doorState[door.id]
        if world.open[door.id] then
            if tick >= deadline then world:toggle(door, self.sim.players, self.sim.game.radius) end
        elseif not state or state.phase == 0 then
            self.closers[door] = nil
        end
    end
end

return Service
