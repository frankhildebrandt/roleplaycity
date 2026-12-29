local Game = require("games.linden")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Profiles = require("engine.profiles")
local Files = require("engine.records")
local Wire = require("games.linden.photos.wire")
local directory = os.tmpname()
os.remove(directory)
assert(os.ensureDirectory(directory))
local address, active, server, store = "127.0.0.1", {}
local written = {}

local function restart()
    store = Profiles.new(directory)
    function store:writeGroup(changes)
        for id in pairs(changes) do
            local domain, key = id:match("^([^/]+)/(.+)$")
            if domain then written[directory .. "/world-" .. domain .. "-" .. Files.hex(key) .. ".dat"] = true end
        end
        return Profiles.writeGroup(self, changes)
    end
    server = Server.new(Game, {host = address, port = 0, characters = true, profiles = store})
end

local function await(condition)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        for client in pairs(active) do client:poll() end
        if condition() then return end
    until clock.now() > deadline
    error("Inselgram network timeout")
end

local function send(client, payload)
    local request = "app photos " .. payload
    assert(#request <= 420)
    client:action(request)
end

local function join(name)
    local client = Session.new(Game, {host = address, port = server.host:port(), name = name})
    active[client] = true
    await(function() return client.profile and client.players[client.id] end)
    if not client.profile.created then
        client:action("start 31 " .. client.profile.code .. " " .. name .. " Strand")
        await(function() return client.profile.created end)
    end
    local inbox = client.inbox.photos
    assert(not inbox.key and not inbox.ready)
    send(client, "open")
    await(function() return inbox.ready end)
    return client, inbox
end

local function disconnect(client)
    local id = client.id
    active[client] = nil
    client:close("Test")
    await(function() return not server.sim.players[id] end)
end

-- Use all byte values, including the separators used by application messages.
local values = {}
for i = 0, 255 do values[#values+1] = string.char(i) end
local bytes = table.concat(values):rep(Wire.bytes / 256)
restart()
local first, a = join("Henrik")
local second, b = join("Elif")
local key, author = a.key, a.me
send(first, "publish 123456789 Grüße vom Kai")
Wire.send(bytes, Wire.upload, "part 123456789 ", function(packet) send(first, packet) end)
await(function() return a.items[1] and b.items[1] end)
assert(not b.picture and b.items[1].caption == "Grüße vom Kai" and b.items[1].name == "Henrik Strand")
local id = b.items[1].id
b.loading = {id = id}
send(second, "image " .. id)
await(function() return b.picture end)
assert(b.picture.pixels == bytes and not a.picture)
send(second, "like " .. id .. " 1")
send(second, "follow " .. author .. " 1")
send(second, "comment " .. id .. " Schön!")
await(function() return a.items[1].count == 1 and b.follows[author] and b.items[1].liked end)
disconnect(first)
disconnect(second)
assert(server.sim:flush())

-- Reopen the real archive in a new simulation. Reverse the network slots.
restart()
second, b = join("Elif")
first, a = join("Henrik")
assert(a.key == key and a.me == author and b.key ~= key)
assert(a.items[1].likes == 1 and not a.items[1].liked and b.items[1].liked and b.follows[author])
a.thread, b.loading = {id = id, notes = {}}, {id = id}
send(first, "notes " .. id)
send(second, "image " .. id)
await(function() return a.thread.ready and b.picture end)
assert(a.thread.notes[1].text == "Schön!" and not a.thread.notes[1].mine and b.picture.pixels == bytes)
send(first, "remove " .. id)
await(function() return not b.picture and not a.thread and #b.items == 0 end)
disconnect(first)
disconnect(second)
assert(server.sim:flush())
restart()
second, b = join("Elif")
assert(not next(b.items))
send(second, "image " .. id)
await(function() return b.message end)
assert(not b.picture and b.message == "Nicht mehr verfügbar")
local previous = b.key
server.sim.players[second.id].resetGranted = true
second:action("reset 32 " .. second.profile.code .. " Marie Nord")
await(function() return second.profile.status == "reset" end)
b = second.inbox.photos
assert(not b.key and not b.album and not b.ready)
send(second, "open")
await(function() return b.ready end)
assert(b.key ~= previous and not next(b.follows))
disconnect(second)
assert(server.sim:flush())
for path in pairs(written) do assert(os.remove(path)) end
for _, name in ipairs({"Elif", "Henrik"}) do assert(os.remove(store:path(name))) end
os.remove(directory)
print("PASS photos network | two clients, binary transport, profile slots, two restarts, revocation")
