local Server = require("engine.server")
local Session = require("engine.client.session")
local Game = require("games.linden")

-- Only write test records to the dedicated CTest fixture.
local directory = assert(arg[3])
assert(directory:match("/test%-admissions$") and directory == os.getenv("RPC_ADMISSIONS"))
assert(not pcall(Server.new, Game, {host = "0.0.0.0", port = 0}))
local address = "127.0.0.1"
local server = Server.new(Game, {host = address, port = 0})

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
        return client, path
    end
    assert(client.closed and not client.id)
    write(path, nil)
end

connect("Anna")
for _, bad in ipairs({"", "Anna\n", "Anna\0", "A nna", string.rep("a", 17), "Ben"}) do
    connect("Anna", bad)
end
assert(server.sim.count == 0)
local name = "U_0123456789-ABC"
local member, path = connect(name, name, true)
connect(name, name)
assert(server.sim.count == 1 and server.sim.players[member.id])
write(path, "Other")
await(member, function() return member.closed and server.sim.count == 0 end)
write(path, nil)
member, path = connect(name, name, true)
write(path, nil)
await(member, function() return member.closed and server.sim.count == 0 end)
