local Library = require("engine.packages.library")
local Client = {}
Client.__index = Client

function Client.new(services)
    local empty = Library.new(services)
    return setmetatable({live = empty, active = empty}, Client)
end

function Client:reset()
    self.active, self.preview, self.confirm, self.pending = self.live, nil, nil, nil
end

-- Keep local edits isolated. Never rebase an approved preview silently over another admin's edit.
function Client:receive(packet)
    local fresh, err = Library.restore(self.live.services, packet)
    if not fresh then self.note = err return false end
    if self.connected and fresh.revision <= self.live.revision then return false end
    self.live, self.connected = fresh, true
    if not self.preview then self.active = fresh
    elseif not self.pending then
        self.confirm, self.note = nil, "Server aktualisiert. Bitte erneut testen."
    end
    return true
end

function Client:stage(request)
    if self.pending then return nil, "Freigabe läuft" end
    self.confirm = nil
    local next, err, id = self.live:prepare(request)
    if not next then self.note = err return nil, err end
    local preview = {request = request, id = id, base = self.live.revision,
                     target = next.byID[id], removed = self.live.byID[id]}
    self.active, self.preview, self.confirm = next, preview, nil
    self.note = "Lokale Vorschau"
    return preview
end

function Client:canPublish()
    local preview = self.preview
    return self.connected and preview and preview.displayed and preview.base == self.live.revision
        and not self.pending and
        (not preview.target or not self.live.byID[preview.id] or
            self.live.byID[preview.id].code ~= preview.target.code)
end

-- The first click freezes the exact preview. A replacement or server update cancels confirmation.
function Client:publish(send)
    if not self:canPublish() then return false end
    if self.confirm ~= self.preview then self.confirm = self.preview return end
    self.pending, self.confirm, self.note = clock.now(), nil, "Freigabe läuft"
    send("deploy " .. self.preview.base .. " " .. self.preview.request)
end

function Client:reply(result)
    if not self.pending then return end
    self.pending = nil
    if result == "ok" and self.live.revision == self.preview.base+1 then
        self:reset()
        self.note = "Freigabe bestätigt"
    else
        self.note = result == "ok" and "Serverstand hat sich geändert" or result
    end
end

function Client:tick(stamp)
    self.active:tick(stamp)
    if self.pending and clock.now() - self.pending > 8 then
        self.pending, self.note = nil, "Keine Bestätigung. Serverstand prüfen."
    end
end

return Client
