local Wire = require("engine.photos.wire")
local Sender = {}
Sender.__index = Sender

-- Only the project leadership has the admin menu and may post photos.
local photos = {prefix = "photo ", ready = function(session) return session.inbox and session.inbox.admin end}

-- A policy names the kind of message and tells who may send pictures with it.
function Sender.new(policy)
    return setmetatable({serial = 0, policy = policy or photos}, Sender)
end

function Sender:finish(status)
    self.status, self.data, self.key = status, nil, nil
end

-- Only a confirmed photo enters the session. No file path crosses this interface.
function Sender:start(session, data, now)
    if self.key or not session.id or not self.policy.ready(session) then return false end
    if not data or #data < 4 or #data > Wire.limit or data:sub(1, 2) ~= "\255\216" then return false end
    self.serial = self.serial % 9999999 + 1
    self.key, self.data, self.size = tostring(self.serial), data, #data
    self.acked, self.sent, self.next, self.deadline = -1, 0, now, now + 7
    self.status = "upload"
    session:action(Wire.packet(self.key, "start " .. self.size, self.policy.prefix))
    return true
end

function Sender:receive(data, now)
    local key, body = Wire.header(data)
    if not key or key ~= self.key then return end
    if Wire.results[body] then return self:finish(body) end
    if body == "posting" and self.sent == self.size then
        self.status, self.acked, self.data, self.deadline = "posting", self.size, nil, now + 25
        return
    end
    local n = tonumber(body:match("^ack (%d+)$"))
    if n and n > self.acked and n <= self.sent then self.acked, self.deadline = n, now + 7 end
end

function Sender:update(session, now)
    if not self.key then return end
    if session.closed or not session.id or not self.policy.ready(session) then
        return self:finish(self.sent == self.size and "unknown" or "refused")
    end
    if now >= self.deadline then return self:finish(self.sent == self.size and "unknown" or "offline") end
    if self.acked < 0 or now < self.next or self.sent >= self.size then return end
    if self.sent - self.acked >= Wire.window * Wire.chunk then return end
    local offset = self.sent
    local chunk = self.data:sub(offset + 1, offset + Wire.chunk)
    self.sent, self.next = offset + #chunk, now + #chunk / Wire.rate
    session:action(Wire.packet(self.key, offset .. " " .. chunk, self.policy.prefix))
end

return Sender
