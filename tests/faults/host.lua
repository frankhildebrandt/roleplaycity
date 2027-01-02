local Faults = require("engine.faults")
local Journal = require("engine.journal")
local Server = require("engine.server")
local Stays = require("engine.stays")
-- A server for a simulation without a socket. Messages wait in a list until the next poll.
local Host = {}
Host.__index = Host

function Host.new()
    return setmetatable({events = {}, sent = {}, closed = {}}, Host)
end

-- Serve an existing simulation, as the real server does after opening its socket.
function Host.serve(sim)
    local host = Host.new()
    local journal = Journal.new()
    return setmetatable({host = host, sim = sim, journal = journal, stays = Stays.new(journal), pending = {}, faults = Faults.new(), nextTick = clock.now(), nextEnvironment = 0}, Server), host
end

function Host:push(event, id, channel, data)
    table.insert(self.events, {event, id, channel or 0, data or ""})
end

function Host:poll()
    return unpack(table.remove(self.events, 1) or {""})
end

function Host:send(id, _, _, data) self.sent[#self.sent + 1] = {id, data} end
function Host:disconnect(id) self.closed[id] = (self.closed[id] or 0) + 1 end
function Host:flush() end

-- Run an action and return what the server wrote to its log meanwhile, and the error the action ended with.
function Host.logged(action)
    local lines, stderr = {}, io.stderr
    io.stderr = {write = function(_, text) lines[#lines + 1] = text end}
    local ok, err = pcall(action)
    io.stderr = stderr
    return table.concat(lines), not ok and err or nil
end

return Host
