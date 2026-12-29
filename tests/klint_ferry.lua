local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Ferry = require("games.linden.klint.ferry")
local world = require("engine.world").new(Game.layout)
local rider = Game.spawn(1, "Nora")
local party = {rider}

local function walk(x, z)
    world:move(rider, x-rider.x, z-rider.z, Game.radius)
    assert(math.abs(rider.x-x) + math.abs(rider.z-z) < 0.001, "Obstructed access to the ferry")
end

local function board(port)
    assert(world.grid:at(port.x, port.z).ferry)
    assert(world:blocked(port.x, port.z + port.sea, Game.radius))
    assert(world:blocked(port.x, port.z + port.sea*24, Game.radius))
    assert(not Game.action(world, rider, party, "ferry:" .. port.target))
    assert(not Ferry.destination(rider))
    walk(port.x, port.z - port.sea)
    for _, key in ipairs({"lift", "depth", "ragdoll", "carry", "sitting", "bed", "car", "climb", "floor"}) do
        local old = rider.state[key]
        rider.state[key] = 1
        assert(Game.interaction(world, rider, party) ~= "ferry")
        rider.state[key] = old
    end
    local action, destination = Game.interaction(world, rider, party)
    assert(action == "ferry" and destination == port.target)
    rider.speed, rider.move = 2, {z = port.sea}
    assert(Game.action(world, rider, party, "use"))
    local stop = Atlas.targets[destination]
    assert(math.abs(rider.x-stop.x) < 2 and math.abs(rider.z-stop.z) < 2)
    assert(rider.speed == 0 and not rider.move and not Ferry.destination(rider))
    assert(not world:blocked(rider.x, rider.z, Game.radius))
end

-- Walk around the old harbour sign and ticket queue from the tablet arrival.
assert(Game.action(world, rider, party, "travel:sued"))
walk(430, 3575)
walk(430, 3584)
walk(432, 3589)
walk(434.6, 3589)
walk(434.6, 3601)
walk(432, 3606)
board(Ferry[1])
board(Ferry[2])

-- Exercise the ordinary use packet and the large position jump in both directions.
if not net then return end
local host = "127.0.0.1"
local server = require("engine.server").new(Game, {host = host, port = 0})
local Session = require("engine.client.session")
local function join(name)
    return Session.new(Game, {host = host, port = server.host:port(), name = name})
end
local clients = {join("Nora"),join("Tom")}

local function await(check)
    local deadline = clock.now() + 5
    repeat
        server:poll(1)
        server:update()
        local ready = true
        for _, client in ipairs(clients) do
            client:poll()
            assert(not client.closed,client.status)
            local me = client.players[client.id]
            if not me or not check(me,client) then ready = false end
        end
        if ready then return end
    until clock.now() > deadline
    error("Ferry transfer timed out")
end

await(function() return true end)
for _, port in ipairs(Ferry) do
    for i, client in ipairs(clients) do
        local p = server.sim.players[client.id]
        p.x,p.z = port.x+2*i-3,port.z-port.sea
    end
    await(function(me,client)
        local p = server.sim.players[client.id]
        return Ferry.destination(me) == port.target and server.sim.tick >= (p.nextAction or 0)
    end)
    for _, client in ipairs(clients) do client:action("use") end
    local stop = Atlas.targets[port.target]
    await(function(me,client)
        for _, other in ipairs(clients) do
            local seen = client.players[other.id]
            if not seen or math.abs(seen.z-stop.z) > 2 or math.abs(seen.x-stop.x) > 2 then return false end
        end
        return not Ferry.destination(me)
    end)
    local a,b = server.sim.players[clients[1].id],server.sim.players[clients[2].id]
    assert((a.x-b.x)^2+(a.z-b.z)^2 >= (2*Game.radius)^2)
end
for _, client in ipairs(clients) do client:close("Done") end
