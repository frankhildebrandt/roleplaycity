local Access = require("games.linden.partners.access")
local Catalog = require("games.linden.partners.catalog")
local Handover = require("games.linden.partners.handover")
local Service = {}
Service.__index = Service

function Service.new(exchange)
    return setmetatable({exchange = exchange, sim = exchange.sim, active = {}, sequence = 0}, Service)
end

function Service:join(player)
    player.partnerSince = self.sim.tick
end

local function send(self, player, payload)
    if self.sim.players[player.id] == player then self.exchange.send(player.id, "partners " .. payload) end
end

local function both(self, pair, payload)
    send(self, pair.from, payload)
    send(self, pair.to, payload)
end

-- End both roles together. After a successful journal write even a disconnect only ends the animation.
local function finish(self, pair, reason)
    self.active[pair] = nil
    for _, p in ipairs({pair.from, pair.to}) do
        p.partnership, p.state.partner = nil, nil
    end
    both(self, pair, "end " .. pair.key .. " " .. (pair.passed and "done" or reason))
end

function Service:interrupt(player)
    if player.partnership then finish(self, player.partnership, "cancelled") end
end

function Service:leave(player)
    if player.partnership then finish(self, player.partnership, "offline") end
end

local function check(self, pair, tick)
    local a, b = pair.from, pair.to
    if self.sim.players[a.id] ~= a or self.sim.players[b.id] ~= b then return "offline" end
    if not pair.start and tick >= pair.expires then return "timeout" end
    if not Access.ready(a) or not Access.ready(b) then return "busy" end
    if a.x ~= pair.ax or a.z ~= pair.az or b.x ~= pair.bx or b.z ~= pair.bz
        or a.state.floor ~= pair.floor then return "far" end
    if not Access.distance(self.sim.world, a, b, pair.action) then
        return pair.action == "dance" and "room" or "far"
    end
end

-- Bind the choice to the snapshot that showed the person. A reused slot is stale even for the same name.
local function offer(self, a, data)
    local tick = self.sim.tick
    local slot, stamp, name, request = data:match("^offer (%d+) (%d+) ([%w_%-]+) (.+)$")
    if not slot then return end
    if tick < (a.nextPartner or 0) then
        if tick >= (a.partnerNotice or 0) then
            a.partnerNotice = tick + 60
            send(self, a, "error wait")
        end
        return
    end
    a.nextPartner = tick + 30
    local b = self.sim.players[tonumber(slot)]
    stamp = tonumber(stamp)
    if not b or b == a or (b.publicName or b.name) ~= name or not b.partnerSince or not a.partnerSince
        or stamp <= b.partnerSince or stamp <= a.partnerSince
        or stamp > tick or tick - stamp > 1200 then return send(self, a, "error offline") end
    if b.partnership then return send(self, a, "error busy") end
    local pair = {from = a, to = b, floor = a.state.floor, ax = a.x, az = a.z, bx = b.x, bz = b.z,
        expires = tick + Catalog.wait * 60, action = request}
    local reason = check(self, pair, tick)
    if reason then return send(self, a, "error " .. reason) end
    if not Catalog.labels[request] then
        pair.bag, pair.action, pair.revision = request:match("^give (%a+) (%a+) (%d+)$")
        reason = Handover.check(self.sim, pair)
        if reason then return send(self, a, "error " .. reason) end
    end
    self.sequence = self.sequence + 1
    pair.key = tostring(self.sequence)
    a.nextPartner = tick + 180
    self.active[pair], a.partnership, b.partnership = true, pair, pair
    local detail = pair.key .. " " .. pair.action .. " "
    send(self, a, "sent " .. detail .. (b.characterName or b.publicName or b.name))
    send(self, b, "invite " .. detail .. (a.characterName or a.publicName or a.name))
end

-- Consent turns the two figures towards each other. Their positions and movement inputs never change.
local function begin(self, pair)
    local tick = self.sim.tick
    local reason = check(self, pair, tick)
    if not reason and pair.bag then reason = Handover.try(self.sim, pair, false) end
    if reason then return finish(self, pair, reason) end
    pair.start = tick
    local function face(a, b, lead)
        a.yaw = math.atan2(a.x-b.x, a.z-b.z)
        a.state.partner = {peer = b.id, action = Catalog.prop(pair.action), lead = lead, start = tick, passed = false}
    end
    face(pair.from, pair.to, true)
    face(pair.to, pair.from, false)
    both(self, pair, "begin " .. pair.key)
end

function Service:receive(player, data)
    if self.sim.players[player.id] ~= player or #data > 84 then return end
    local pair = player.partnership
    if not pair then return offer(self, player, data) end
    local verb, key = data:match("^(%a+) (%d+)$")
    if pair.key ~= key then return end
    if verb == "cancel" then return self:interrupt(player) end
    if player ~= pair.to or pair.start then return end
    if verb == "decline" then return finish(self, pair, "declined") end
    if verb == "accept" then begin(self, pair) end
end

function Service:update(tick)
    tick = tick or self.sim.tick
    for pair in pairs(self.active) do
        local reason = check(self, pair, tick)
        if reason then
            finish(self, pair, reason)
        elseif pair.start then
            local elapsed = tick - pair.start
            if elapsed >= Catalog.duration(pair.action) then
                finish(self, pair, "done")
            elseif pair.bag and not pair.passed and elapsed >= Catalog.contact then
                reason = Handover.try(self.sim, pair, true)
                if reason then
                    finish(self, pair, reason)
                else
                    pair.passed, pair.from.state.partner.passed, pair.to.state.partner.passed = true, true, true
                    both(self, pair, "passed " .. pair.key)
                end
            end
        end
    end
end

return Service
