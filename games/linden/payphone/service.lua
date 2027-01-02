-- Public telephones on the server. It decides where somebody can call from, who is called, what it costs and when the
-- call is over. The person who is called learns neither the name nor the number. Only whoever answers a hotline
-- learns the place, and only the project lead can read who it was.
local Economy = require("games.linden.economy.service")
local Flows = require("games.linden.treasury.flows")
local Log = require("games.linden.payphone.log")
local Phonebook = require("games.linden.social.phonebook")
local Record = require("games.linden.economy.record")
local Sites = require("games.linden.payphone.sites")
local Terms = require("games.linden.payphone.terms")
local Payphones = {}
Payphones.__index = Payphones

function Payphones.new(exchange, database)
    return setmetatable({exchange = exchange, log = Log:new(database)}, Payphones)
end

-- The running call of somebody who stands at a public telephone.
local function calling(player)
    local call = player.call
    return call and call.booth and call.caller == player and call
end

local function taken(self, site)
    for _, other in pairs(self.exchange.sim.players) do
        local call = calling(other)
        if call and Sites.same(call.booth.site, site) then return true end
    end
    return false
end

local function affordable(player, cents)
    return cents == 0 or player.economy ~= nil and player.economy.cash >= cents
end

-- Somebody with this number who is there and has not turned off calls from booths. A block also holds from here, and
-- the caller cannot tell it from a telephone that is switched off.
local function person(self, player, number)
    local peer = self.exchange:reach(player, number)
    if not peer or peer.phone.contacts[Terms.number] then return nil, "offline" end
    if peer.call or peer.economy and peer.economy.rest > 0 then return nil, "busy" end
    return peer
end

local requests = {}

function requests.dial(self, player, number)
    local exchange = self.exchange
    if not number:match("^%d%d?%d?%d?%d?%d?$") then return "invalid" end
    if player.call then return "busy" end
    local site = Sites.at(exchange.sim.world, player)
    if not site then return "far" end
    if taken(self, site) then return "taken" end
    local booth = {site = site, cost = Terms.cost(number)}
    if not affordable(player, booth.cost) then return "coins" end
    local peer, result, line
    if Phonebook.hotline(number) then
        peer, result = exchange.hotline:operator(player, tonumber(number))
        line = peer and tostring(result.number)
    else
        peer, result = person(self, player, number)
    end
    if not peer then return result end
    local entry = {place = Sites.name(site), name = player.characterName or player.name, account = player.name,
                   number = player.number, dialled = number, reached = peer.characterName or peer.name}
    function booth.ended(seconds)
        entry.seconds = seconds
        self.log:add(entry)
    end
    exchange.calls:dial(player, peer, exchange.sim.tick, line, booth)
    player.state.device = 3
    if line then exchange.send(peer.id, "case ring " .. result.name) end
end

-- Whether calls from booths reach somebody. The answer is kept like a blocked number.
function requests.allow(self, player, on)
    local directory = self.exchange.directory
    if not on:match("^[01]$") then return "invalid" end
    if directory:offline() then return "storage" end
    if on == "1" then directory:forget(player.phone, Terms.number)
    else directory:keep(player.phone, Terms.number, Terms.name, true) end
    self.exchange.send(player.id, "booth allow " .. on)
end

-- Returns the reason if a request is refused.
function Payphones:receive(player, data)
    local verb, detail = data:match("^(%l+) (%d+)$")
    if not requests[verb] then return "invalid" end
    return requests[verb](self, player, detail)
end

-- The coins drop when somebody answers. Returns whether the call may begin. Without money it ends for both.
local function pay(self, player, cents)
    if cents == 0 then return true end
    if not affordable(player, cents) then return false end
    local draft = Record.copy(player.economy)
    Flows.change(draft, "cash", -cents, "phones")
    return Economy.book(self.exchange, player, draft)
end

-- Somebody answers a call. From a booth it only begins if the caller is still there and has paid.
function Payphones:accept(player, key)
    local exchange, call = self.exchange, player.call
    local calls, booth = exchange.calls, call.booth
    if not booth or call.key ~= key or call.live then return calls:accept(player, key) end
    local caller, site = call.caller, booth.site
    if not Sites.holds(exchange.sim.world, caller, site) then return calls:finish(caller, "ended") end
    if not pay(self, caller, booth.cost) then
        calls:finish(caller, "ended")
        return exchange.send(caller.id, "booth refused coins")
    end
    calls:accept(player, key)
    if call.hotline then
        exchange.send(player.id, ("booth spot %s %d %d %s"):format(key, math.floor(site.x + 0.5), math.floor(site.z + 0.5),
            Sites.name(site)))
    end
end

-- Whoever walks away hangs up. So does a car that takes the booth with it.
function Payphones:update()
    local exchange = self.exchange
    for _, player in pairs(exchange.sim.players) do
        local call = calling(player)
        if call and not Sites.holds(exchange.sim.world, player, call.booth.site) then
            exchange.calls:finish(player, "ended")
        end
    end
end

return Payphones
