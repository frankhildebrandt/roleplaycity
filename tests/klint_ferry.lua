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
local client = require("engine.client.session").new(Game, {host = host, port = server.host:port(), name = "Nora"})
local function await(check)
    local deadline = clock.now() + 4
    repeat
        server:poll(1)
        server:update()
        client:poll()
        assert(not client.closed, client.status)
        local me = client.players[client.id]
        if me and check(me) then return end
    until clock.now() > deadline
    error("Ferry transfer timed out")
end

await(function() return true end)
local passenger = server.sim.players[client.id]
for _, port in ipairs(Ferry) do
    passenger.x, passenger.z = port.x, port.z-port.sea
    await(function(me)
        return Ferry.destination(me) == port.target and server.sim.tick >= (passenger.nextAction or 0)
    end)
    client:action("use")
    local stop = Atlas.targets[port.target]
    await(function(me) return math.abs(me.z-stop.z) < 2 and math.abs(me.x-stop.x) < 2 end)
end
client:close("Done")
