local Permissions = require("engine.permissions")
local Protocol = require("engine.protocol")
local Wire = require("engine.photos.wire")
local Receiver = {}
Receiver.__index = Receiver

-- Posting a photo takes the admin menu and its own permission.
local photos = {
    prefix = "photo ",
    grant = function(player) return Permissions.allows(player, "postPhoto") and player.admin or nil end,
    authorize = function(server, player) return player.admin and server.admin.authorize(server, player) end,
}

-- A policy names the kind of message and decides who may send a picture. Nothing outlives the "grant" it began with.
function Receiver.new(pipe, policy)
    return setmetatable({pipe = pipe, policy = policy or photos, nextStart = 0}, Receiver)
end

local function reply(self, server, player, key, result)
    if server.sim.players[player.id] == player then
        server.host:send(player.id, Protocol.events, true, Wire.packet(key, result, self.policy.prefix))
    end
end

-- Validate the current port admission both before accepting bytes and before handoff.
local function allowed(self, server, player)
    return self.policy.authorize(server, player) and self.policy.grant(player)
end

function Receiver:finish(server, result)
    local job = self.job
    self.job = nil
    if job.posting then self.pipe:reset() end
    reply(self, server, job.player, job.key, result)
end

function Receiver:start(server, player, key, size, now)
    if not allowed(self, server, player) then return end
    if size < 4 or size > Wire.limit then return reply(self, server, player, key, "invalid") end
    if not self.pipe then return reply(self, server, player, key, "offline") end
    if self.job or now < self.nextStart then return reply(self, server, player, key, "busy") end
    self.nextStart = now + 2
    self.job = {player = player, grant = self.policy.grant(player), key = key, size = size, received = 0,
                chunks = {}, expires = now + 30}
    reply(self, server, player, key, "ack 0")
end

function Receiver:receive(server, player, data, now)
    if not self.policy.grant(player) or #data > Wire.chunk + 32 then return end
    local key, body = Wire.header(data)
    if not key then return end
    local start = body:match("^start ([1-9]%d*)$")
    if start and #start <= 7 then return self:start(server, player, key, tonumber(start), now) end
    local job = self.job
    if not job or job.player ~= player or job.key ~= key or job.posting then return end
    if now >= job.expires or job.grant ~= self.policy.grant(player) then return self:finish(server, "refused") end
    local offset, index = body:match("^(%d+) ()")
    if tonumber(offset) ~= job.received or #body - index + 1 ~= math.min(Wire.chunk, job.size - job.received) then
        return self:finish(server, "invalid")
    end
    local chunk = body:sub(index)
    if job.received == 0 and chunk:sub(1, 2) ~= "\255\216" then return self:finish(server, "invalid") end
    job.chunks[#job.chunks+1], job.received = chunk, job.received + #chunk
    if job.received < job.size then return reply(self, server, player, key, "ack " .. job.received) end
    if not allowed(self, server, player) or self.policy.grant(player) ~= job.grant then return self:finish(server, "refused") end
    if not self.pipe:begin(table.concat(job.chunks)) then return self:finish(server, "offline") end
    self.nextStart = now + 12
    job.posting, job.expires, job.chunks = true, now + 22, nil
    reply(self, server, player, key, "posting")
end

-- Never keep an image on disk or retry a delivery after a restart.
function Receiver:update(server, now)
    local job = self.job
    if not job then return end
    local player = job.player
    if self.policy.grant(player) ~= job.grant or server.sim.players[player.id] ~= player then
        return self:finish(server, "refused")
    end
    if now >= job.expires then return self:finish(server, job.posting and "unknown" or "offline") end
    if not job.posting then return end
    local status = self.pipe:poll()
    if status ~= "" then self:finish(server, Wire.results[status] and status or "unknown") end
end

return Receiver
