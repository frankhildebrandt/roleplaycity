-- The connections of the server under the numbers of their figures. ENet gives a new connection the lowest free slot, but
-- a figure may stay in the world after its connection has ended and keeps its number, see Simulation:part. Whoever
-- connects in that slot then gets another number. Everything outside of this file only knows the numbers of the figures.
local Links = {}
Links.__index = Links

-- "figures" holds the players by their number and may change at any time.
function Links.new(host, capacity, figures)
    return setmetatable({host = host, capacity = capacity, figures = figures, slots = {}, ids = {}}, Links)
end

-- The slot itself if its number is free, otherwise the last free number. A full world has none left, then a number comes
-- back whose figure has no connection.
local function choose(self, slot)
    if not self.slots[slot] and not self.figures[slot] then return slot end
    local absent
    for id = self.capacity, 1, -1 do
        if not self.slots[id] then
            if not self.figures[id] then return id end
            absent = absent or id
        end
    end
    return absent
end

local function release(self, id)
    local slot = self.slots[id]
    if slot then self.slots[id], self.ids[slot] = nil, nil end
    return slot
end

-- The same as the poll of the host, with the number of the figure. Zero belongs to a connection the server already closed.
function Links:poll(timeout)
    local event, slot, channel, data = self.host:poll(timeout)
    if event == "connect" then
        release(self, self.ids[slot])
        local id = choose(self, slot)
        self.slots[id], self.ids[slot] = slot, id
    end
    local id = self.ids[slot] or 0
    if event == "disconnect" then release(self, id) end
    return event, id, channel, data
end

-- Nothing arrives at a figure without a connection, and nothing for it at somebody who only waits for its number.
function Links:send(id, ...)
    local slot, figure = self.slots[id], self.figures[id]
    return slot ~= nil and not (figure and figure.absent) and self.host:send(slot, ...)
end

-- The host reports no end of a connection that the server closes itself.
function Links:disconnect(id)
    local slot = release(self, id)
    if slot then self.host:disconnect(slot) end
end

function Links:loopbackPort(id)
    local slot = self.slots[id]
    return slot and self.host:loopbackPort(slot)
end

function Links:traffic(id) return self.host:traffic(self.slots[id] or 0) end
function Links:port() return self.host:port() end
function Links:flush() self.host:flush() end

return Links
