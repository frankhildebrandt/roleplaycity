local Consent = require("games.linden.character.consent")
local Holdings = require("tests.holdings")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Protocol = require("engine.protocol")
local Game = require("games.linden")
require("tests.permissions")

-- Only write test records to the dedicated CTest fixture.
local directory = assert(arg[3])
assert(directory:match("/test%-admissions$") and directory == os.getenv("RPC_ADMISSIONS"))
assert(not pcall(Server.new, Game, {host = "0.0.0.0", port = 0}))
local address = "127.0.0.1"
local memory = {profiles = {}, directory = directory}
local liveFile = directory .. "/live-packages.txt"
os.remove(liveFile)
function memory:write(name, data) self.profiles[name] = data return true end
function memory:read(name) return self.profiles[name] end
local server = Server.new(Game, {host = address, port = 0, characters = true, profiles = memory})

local function write(path, record)
    if not record then
        os.remove(path)
        return
    end
    local file = assert(io.open(path, "wb"))
    assert(file:write(record))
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

local name = "U_0123456789-ABC"
local full = name .. "\nreset\nteam\nsupport\nmoderation\ndevelopment\nleadership\ngamemaster"
connect("Anna")
for _, bad in ipairs({
    "", "Anna\n", "Anna\0", "A nna", string.rep("a", 17), "Ben", "Anna\nreset!", "Anna\nreset\n",
    "Anna\nreset\nreset", "Anna\nteam\nreset", "Anna\nsupport\nsupport", "Anna\nteam\nunknown",
    "Anna\nTEAM", "Anna\nteam\n", "Anna\n\nsupport", "Anna\nleadership\0", "Anna\n444",
    "Anna\nadmin", "Anna\nLeadership", "Anna\nleadership\nleadership",
}) do
    connect("Anna", bad)
end
connect(name, full .. "!")
assert(server.sim.count == 0)

-- A periodic refresh must not hide a missing check at join or character creation.
server.admissions.nextCheck = math.huge
local member, path = connect(name, name .. "\nteam\nsupport", true)
local function roles() return server.sim.players[member.id].teamRoles end
assert(roles().team and roles().support and not roles().leadership)
assert(not member.profile.teamRoles and not member.players[member.id].teamRoles)
assert(not member.profile.created and not member.profile.reset)
local code = member.profile.code
write(path, name .. "\nleadership")
member:action("wave")
member:action("start 24 " .. Holdings.basic(code) .. " Nova Ludwig")

-- Nothing starts before the rules are accepted. The answer belongs to the account.
await(member, function() return member.profile.status == "denied" end)
assert(member.profile.consentDue and not member.profile.created)
member:action("agree 0")
member:action("agree " .. Consent.version)
await(member, function() return not member.profile.consentDue end)
assert(server.sim.service.consent:has(name) and not server.sim.service.consent:has("Anna"))
member:action("start 24 " .. Holdings.basic(code) .. " Nova Ludwig")
await(member, function() return member.profile.created end)
assert(not member.profile.reset and member.profile.name == "Nova Ludwig")
assert(roles().leadership and not roles().team and not roles().support)
require("tests.photo_admissions")(server, member, await)
require("tests.klint_admissions")(server, member, name, path, write, await)
require("tests.admin.admissions")(server, member, name, path, write, await)
require("tests.gamemaster.admissions")(server, member, name, path, write, await, connect)
require("tests.packages.admissions")(server, member, name, path, write, await, connect)
os.remove(liveFile)

local function restart(status)
    await(member, function() return server.sim.tick >= (server.sim.players[member.id].nextEdit or 0) end)
    local old = member.profile
    member:action("reset 32 " .. Holdings.basic(code) .. " Mika Vogt")
    await(member, function() return member.profile ~= old and member.profile.status == status end)
end
restart("denied")

-- Replacing the role set may dismiss the private menu but never changes the profile.
local profile = member.profile
server.admissions.nextCheck = 0
write(path, name .. "\nmoderation\ndevelopment")
await(member, function() return roles().moderation end)
assert(roles().development and not roles().leadership)
write(path, name)
await(member, function() return not next(roles()) end)
assert(member.profile == profile)

write(path, name .. "\nreset")
local identity, granted, empty = server.admissions:name(server.host, member.id)
assert(identity == name and granted and not next(empty))
await(member, function() return member.profile.reset end)
write(path, name)
await(member, function() return not member.profile.reset end)
restart("denied")
write(path, full)
await(member, function() return member.profile.reset end)
server.admissions.nextCheck = math.huge
restart("reset")
assert(member.profile.name == "Mika Vogt" and not member.profile.reset)
await(member, function() return member.inbox.admin end)
assert(not member.inbox.admin.immortal and member.inbox.admin.mode == "off")
assert(roles().team and roles().support and roles().moderation and roles().development and roles().leadership)

-- The same character must serialize identically with or without team roles.
local player = server.sim.players[member.id]
local saved = assert(Game.profile.encode(player))
local packet = Game.characters.packet(player, "ready")
local snapshot = Protocol.snapshot(server.sim, player)
local verified = player.teamRoles
player.teamRoles = nil
assert(saved == Game.profile.encode(player) and packet == Game.characters.packet(player, "ready"))
assert(snapshot == Protocol.snapshot(server.sim, player))
player.teamRoles = verified
server.admissions.nextCheck = 0
connect(name, name)
assert(server.sim.count == 1 and server.sim.players[member.id])
write(path, "Other")
await(member, function() return member.closed and server.sim.count == 0 end)
write(path, nil)
member, path = connect(name, name .. "\nreset", true)
assert(member.profile.created and member.profile.name == "Mika Vogt" and not member.profile.reset)
assert(not next(roles()))
assert(not member.inbox.admin)
restart("denied")
write(path, nil)
await(member, function() return member.closed and server.sim.count == 0 end)
