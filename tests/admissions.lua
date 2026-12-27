local Server = require("engine.server")
local Session = require("engine.client.session")
local Game = require("games.linden")

-- Only write test records to the dedicated CTest fixture.
local directory = assert(arg[3])
assert(directory:match("/test%-admissions$") and directory == os.getenv("RPC_ADMISSIONS"))
assert(not pcall(Server.new, Game, {host = "0.0.0.0", port = 0}))
local address = "127.0.0.1"
local memory = {profiles = {}}
function memory:write(name, data) self.profiles[name] = data return true end
function memory:read(name) return self.profiles[name] end
local server = Server.new(Game, {host = address, port = 0, characters = true, profiles = memory})

local function write(path, name)
    if not name then
        os.remove(path)
        return
    end
    local file = assert(io.open(path, "wb"))
    assert(file:write(name))
    assert(file:close())
end

local function await(client, condition)
    local deadline = clock.now() + 2
    repeat
        client:poll()
        server:poll(1)
        server:update()
        if condition() then return end
    until clock.now() > deadline
    error("Admission timeout")
end

local function connect(name, record, accepted)
    local client = Session.new(Game, {host = address, port = server.host:port(), name = name})
    client.host:flush()
    local port = client.host:port()
    assert(port > 0)
    local path = directory .. "/" .. port
    write(path, record)
    await(client, function() return client.closed or client.id end)
    if accepted then
        assert(client.id and server.host:loopbackPort(client.id) == port)
        assert(server.sim.players[client.id].name == name)
        await(client, function() return client.profile and client.players[client.id] end)
        return client, path
    end
    assert(client.closed and not client.id)
    write(path, nil)
end

connect("Anna")
for _, bad in ipairs({"", "Anna\n", "Anna\0", "A nna", string.rep("a", 17), "Ben", "Anna\nreset!", "Anna\nreset\n"}) do
    connect("Anna", bad)
end
assert(server.sim.count == 0)
local name = "U_0123456789-ABC"
local member, path = connect(name, name, true)
assert(not member.profile.created and not member.profile.reset)
local code = member.profile.code
member:action("wave")
member:action("start 24 " .. code .. " Nova Ludwig")
await(member, function() return member.profile.created end)
assert(not member.profile.reset and member.profile.name == "Nova Ludwig")
local function restart(status)
    await(member, function() return server.sim.tick >= (server.sim.players[member.id].nextEdit or 0) end)
    local old = member.profile
    member:action("reset 32 " .. code .. " Mika Vogt")
    await(member, function() return member.profile ~= old and member.profile.status == status end)
end
restart("denied")
write(path, name .. "\nreset")
local identity, granted = server.admissions:name(server.host, member.id)
assert(identity == name and granted)
await(member, function() return member.profile.reset end)
write(path, name)
await(member, function() return not member.profile.reset end)
restart("denied")
write(path, name .. "\nreset")
await(member, function() return member.profile.reset end)
restart("reset")
assert(member.profile.name == "Mika Vogt" and not member.profile.reset)
connect(name, name)
assert(server.sim.count == 1 and server.sim.players[member.id])
write(path, "Other")
await(member, function() return member.closed and server.sim.count == 0 end)
write(path, nil)
member, path = connect(name, name .. "\nreset", true)
assert(member.profile.created and member.profile.name == "Mika Vogt" and not member.profile.reset)
restart("denied")
write(path, nil)
await(member, function() return member.closed and server.sim.count == 0 end)
