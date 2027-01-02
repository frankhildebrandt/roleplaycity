-- The line of the own client to the server: the answer to an open ticket and the upload of its picture.
local Photos = require("engine.photos.client")
local Tickets = require("games.linden.tickets")
local Sender = {}
Sender.__index = Sender

local policy = {prefix = Tickets.prefix, ready = function() return true end}

function Sender.new()
    return setmetatable({upload = Photos.new(policy)}, Sender)
end

function Sender:open(session)
    self.answer, self.wait = nil, nil
    session:action(Tickets.prefix .. "open")
end

function Sender:drop(session) session:action(Tickets.prefix .. "drop") end

function Sender:free(session)
    self.freed = nil
    session:action(Tickets.prefix .. "free")
end

function Sender:send(session, text, picture, now)
    session:action(Tickets.prefix .. "text " .. text)
    return self.upload:start(session, picture, now)
end

function Sender:receive(data, now)
    local seconds, freed = data:match("^wait (%d+)$"), data:match("^free (%a+)$")
    if freed then
        self.freed = freed
    elseif seconds then
        self.answer, self.wait = "wait", now + tonumber(seconds)
    elseif data == "open" or data == "busy" or data == "expired" then
        self.answer = data
        if data == "expired" and self.upload.key then self.upload:finish("expired") end
    else
        self.upload:receive(data, now)
    end
end

function Sender:update(session, now) self.upload:update(session, now) end

return Sender
