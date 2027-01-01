local Server = require("engine.server")
local Session = require("engine.client.session")
local Loading = require("engine.client.loading")
local Game = require("games.linden")

local address = "127.0.0.1"
local server = Server.new(Game, {host = address, port = 0})
local config = {host = address, port = server.host:port(), name = "Anna"}
config.link = net.reserve(config.host, config.port)

local function serve(seconds, work)
    local stop = clock.now() + seconds
    repeat
        server:poll(1)
        server:update()
        if work() then return true end
    until clock.now() >= stop
end

-- The launcher only forwards the first port it has seen, so a second session must use it again.
local function join()
    local session = Session.new(Game, config)
    assert(serve(3, function()
        session:poll()
        return session.count == 1
    end), session.status)
    return session, server.host:loopbackPort(session.id)
end

serve(0.1, function() end)
assert(server.sim.count == 0 and not next(server.pending), "A waiting client reached the game")
local first, port = join()
server.host:disconnect(first.id)
server.sim:leave(first.id)
assert(serve(3, function()
    first:poll()
    return first.closed
end), "The client missed the end of its session")
local second, again = join()
assert(port and port == again, "The second session came from another port")

-- A long first picture must outlast the 8 to 12 seconds after which the server drops a silent client.
local closing = window.closing
window.closing = function() return true end
local loading = setmetatable({host = second.host}, Loading)
serve(14, function() loading:show("Figuren und Kleidung laden") end)
window.closing = closing
assert(server.sim.count == 1, "The server dropped a client that was still loading")
local tick = second.tick
serve(1, function() second:poll() end)
assert(not second.closed and second.tick > tick + 600, second.status)
second:close("Beendet")
