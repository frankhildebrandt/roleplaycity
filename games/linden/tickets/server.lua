-- The server notes the place and everybody around at the moment the key goes down. The client adds a picture and a few words,
-- and nothing it sends can change what the server has seen.
local Journal = require("engine.journal")
local Protocol = require("engine.protocol")
local Receiver = require("engine.photos.server")
local Rescue = require("games.linden.tickets.rescue")
local Scene = require("games.linden.reports.scene")
local Text = require("games.linden.social.text")
local Tickets = require("games.linden.tickets")
-- Seconds: between two tickets, after a failed one, and how long an open one stays valid. "offer" is how
-- long a ticket allows one attempt to be freed. "most" uploads run at a time.
local Service = {pause = 120, retry = 5, lasting = 600, offer = 120, most = 4}
Service.__index = Service

local policy = {
    prefix = Tickets.prefix,
    grant = function(player) return player.ticket and player.ticket.text and player.ticket or nil end,
    authorize = function() return true end,
}

function Service.new(journal)
    return setmetatable({free = {}, uploads = {}, attempts = {}, journal = journal, nextStep = 0}, Service)
end

local function reply(server, player, message)
    server.host:send(player.id, Protocol.events, true, Tickets.prefix .. message)
end

-- The picture follows the report in the same message to the gateway. Each ticket has a connection of its own. Only a
-- refused one may go out again soon.
local function pipe(self, player)
    local line = net.journal and net.journal()
    if not line then return end
    local wrapped = {}
    function wrapped.begin(_, picture)
        local begun = line:begin(Journal.encode(player.ticket) .. "\n" .. picture)
        if begun then self.free[player.name] = clock.now() + Service.pause end
        return begun
    end
    function wrapped.poll()
        local status = line:poll()
        if status == "sent" or status == "kept" or status == "unknown" then
            player.ticket, player.rescue = nil, clock.now() + Service.offer
        elseif status ~= "" then
            self.free[player.name] = clock.now() + Service.retry
        end
        return status
    end
    function wrapped.reset() line:reset() end
    return wrapped
end

-- An open ticket lasts for a while and not longer, so that it never describes an old scene. One that has been sent waits
-- until the gateway takes it.
local function current(player, now)
    if player.ticket and not player.ticket.text and now >= player.ticketEnds then player.ticket = nil end
    return player.ticket
end

local function open(self, server, player, now)
    if self.uploads[player] then return reply(server, player, "busy") end
    local left = (self.free[player.name] or now) - now
    if left > 0 then return reply(server, player, ("wait %d"):format(math.ceil(left))) end
    local sim = server.sim
    player.ticket = Scene.at(sim, player, {kind = "ticket", at = math.floor(clock.unix()), person = Scene.person(player),
                                           near = Scene.around(sim, player, Tickets.radius)})
    player.ticketEnds = now + Service.lasting
    reply(server, player, "open")
end

-- The text makes a ticket complete. What the fonts cannot show is left out as a whole.
local function write(self, server, player, text, now)
    if self.uploads[player] then return end
    if not current(player, now) then return reply(server, player, "expired") end
    player.ticket.text = Text.valid(text, Tickets.limit) and Text.trim(text) or ""
end

-- One attempt to free somebody who has just sent a ticket. The team reads every attempt, and how many there were.
local function release(self, server, player, now)
    if not player.rescue or now >= player.rescue then return reply(server, player, "free late") end
    player.rescue = nil
    local count = (self.attempts[player.name] or 0) + 1
    self.attempts[player.name] = count
    local event = Scene.at(server.sim, player, {kind = "release", person = Scene.person(player), count = count})
    local result, distance = Rescue.try(server.sim, player)
    event.person.distance = distance
    if result ~= "done" then event.reason = result end
    self.journal:post(event)
    reply(server, player, "free " .. result)
end

local function upload(self, server, player, data, now)
    local receiver = self.uploads[player]
    if not receiver then
        local key = data:match("^(%d%d?%d?%d?%d?%d?%d?) start ")
        if not key or not current(player, now) then return end
        local count = 0
        for _ in pairs(self.uploads) do count = count + 1 end
        if count >= Service.most or now < (self.free[player.name] or 0) then return reply(server, player, key .. " busy") end
        receiver = Receiver.new(pipe(self, player), policy)
        self.uploads[player] = receiver
    end
    receiver:receive(server, player, data, now)
    if not receiver.job then self.uploads[player] = nil end
end

function Service:receive(server, player, data, now)
    if data == "open" then return open(self, server, player, now) end
    if data == "free" then return release(self, server, player, now) end
    if data == "drop" then
        if not self.uploads[player] then player.ticket = nil end
        return
    end
    if data:sub(1, 5) == "text " then return write(self, server, player, data:sub(6), now) end
    upload(self, server, player, data, now)
end

function Service:update(server, now)
    for player, receiver in pairs(self.uploads) do
        receiver:update(server, now)
        if not receiver.job then self.uploads[player] = nil end
    end
    if now >= self.nextStep then
        self.nextStep = now + 0.5
        for _, player in pairs(server.sim.players) do if player.created then Rescue.follow(player) end end
    end
    for name, free in pairs(self.free) do if now >= free then self.free[name] = nil end end
end

return Service
