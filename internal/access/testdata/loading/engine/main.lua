-- Run the real client loop without a window. Like the real client it loads the game only after the loop has reserved the
-- way to the server. Loading blocks the thread for arg[4] seconds like a cold shader cache.
package.path = arg[1] .. "/?.lua;" .. arg[1] .. "/?/init.lua"
window = {closing = function() return false end, visible = function() return false end}
local Client = require("engine.client")
local Session = require("engine.client.session")

-- Whoever loads the game waits, so loading it before the first sign of life breaks the connection on every computer.
local function slow(module)
    if module == "games.linden" then clock.sleep(1000 * tonumber(arg[4])) end
end
table.insert(package.loaders, 1, slow)

local Loaded = {}
Loaded.__index = Loaded

function Client.new(_, config)
    return setmetatable({config = config, game = require("games.linden")}, Loaded)
end

function Loaded:connect() self.session = Session.new(self.game, self.config) end

function Loaded:poll()
    self.session:poll()
    assert(not self.session.closed, self.session.status)
    self.quit = self.session.count == 1 and self.session.profile ~= nil
end

function Loaded:control() self.session.host:flush() end
function Loaded:render() clock.sleep(1) end
function Loaded:close() self.session:close("Beendet") end

Client.run({host = "127.0.0.1", port = tonumber(arg[2]), name = arg[3]})
