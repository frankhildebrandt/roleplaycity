-- Figures keep their number while their connection is gone, and the slot of that connection serves somebody else.
local Links = require("engine.links")
local events, sent, closed = {}, {}, {}
local host = {}
function host:poll() return unpack(table.remove(events, 1) or {"", 0, 0, ""}) end
function host:send(slot, channel, _, data) sent[#sent + 1] = {slot, channel, data} return true end
function host:disconnect(slot) closed[#closed + 1] = slot end
function host:loopbackPort(slot) return 4000 + slot end
local figures = {}
local links = Links.new(host, 3, figures)

local function hear(event, slot, data)
    events[1] = {event, slot, 1, data or ""}
    return select(2, links:poll(0))
end

assert(links:poll(0) == "")
assert(hear("connect", 1) == 1 and hear("data", 1, "join") == 1 and links:loopbackPort(1) == 4001)
figures[1] = "Ida"

-- "Ida" loses the connection and stays. The next one in the slot is not Ida, and nothing for Ida arrives there.
assert(hear("disconnect", 1) == 1 and not links:send(1, 1, true, "secret") and not links:loopbackPort(1))
assert(hear("connect", 1) == 3)
assert(links:send(3, 2, true, "hello") and #sent == 1 and sent[1][1] == 1 and sent[1][3] == "hello")
assert(hear("data", 1) == 3 and links:loopbackPort(3) == 4001)
assert(hear("connect", 2) == 2)
figures[2], figures[3] = "Ben", "Ria"

-- A full world gives up a figure without a connection, never one with it.
assert(hear("connect", 3) == 1)

-- Until then nothing for that figure arrives at the new connection.
figures[1] = {absent = 5}
assert(not links:send(1, 1, true, "secret") and #sent == 1)
figures[1] = "Tom"
assert(links:send(1, 1, true, "welcome") and #sent == 2)

-- Nobody hears from a connection the server has closed, and its number is free again.
links:disconnect(3)
links:disconnect(3)
figures[3] = nil
assert(#closed == 1 and closed[1] == 1 and hear("disconnect", 1) == 0 and hear("connect", 1) == 3)
