-- Two real loopback clients steer exclusively from the positions received in snapshots.
local Server = require("engine.server")
local Session = require("engine.client.session")
local Game = require("games.linden")
local origin = require("games.linden.island.atlas").targets.motel.origin
local host = "127.0.0.1"
local server = Server.new(Game, {host = host, port = 0})

local function connect(name)
    return Session.new(Game, {host = host, port = server.host:port(), name = name})
end

local a, b = connect("Alma"), connect("Ben")
local both = {a, b}

local function await(label, done)
    local deadline = clock.now() + 6
    repeat
        server:poll(1)
        server:update()
        for _, client in ipairs(both) do
            client:poll()
            assert(not client.closed, client.status)
        end
        if done() then return end
    until clock.now() > deadline
    error("Network timeout at " .. label)
end

local function walk(clients, x, z)
    await(("walk to %.2f/%.2f"):format(x, z), function()
        local resting = true
        for _, client in ipairs(clients) do
            local player = client.players[client.id]
            local dx, dz = origin.x+x-player.x, origin.z+z-player.z
            local distance = math.sqrt(dx*dx+dz*dz)
            if distance > .05 then
                local divisor = math.max(.81, distance)
                client:move(dx/divisor, dz/divisor, true)
                resting = false
            else
                client:move(0, 0, false)
                resting = resting and player.speed == 0
            end
        end
        return resting
    end)
end

local ids = {}
for _, door in ipairs(server.sim.world.objects.motelDoors) do ids[door.number] = door.id end
local function openings(lower, upper)
    await("room doors", function()
        for _, client in ipairs(both) do
            if (client.open[ids[4]] or false) ~= lower or (client.open[ids[14]] or false) ~= upper then
                return false
            end
        end
        return true
    end)
end

local function furniture(field, value)
    for _, client in ipairs(both) do client:action("use") end
    await(field, function()
        for _, client in ipairs(both) do
            local lower, upper = client.players[a.id], client.players[b.id]
            if (not not lower.state[field]) ~= value or (not not upper.state[field]) ~= value then return false end
            assert(lower.state.floor == 0 and upper.state.floor == 1)
            if value then assert(lower.x == upper.x and lower.z == upper.z) end
            if field == "bed" and value then assert(lower.state.bed ~= upper.state.bed) end
        end
        return true
    end)
end

local function useBoth(field)
    furniture(field, true)
    local tick = math.max(a.tick, b.tick) + 9
    await("action cooldown", function() return math.min(a.tick, b.tick) >= tick end)
    furniture(field, false)
end

await("join", function() return a.count == 2 and b.count == 2 end)
for _, client in ipairs(both) do client:action("travel:motel") end
await("arrival", function()
    return a.players[b.id] and b.players[a.id] and math.abs(a.players[b.id].x-origin.x) < 3
        and math.abs(b.players[a.id].x-origin.x) < 3
end)
walk({a}, 0, -2.775)
walk({a}, 4.105, -2.775)
walk({b}, 0, 6.42)
walk({b}, 4.3125, 6.42)
walk({b}, 4.3125, 1.935)
await("stairs", function() return a.players[b.id].state.floor == 3 end)
walk({b}, 4.3125, -2.775)
walk(both, 4.105, -3.51)
a:action("use")
openings(true, false)
b:action("use")
openings(true, true)
walk(both, 4.105, -6.17)
for _, client in ipairs(both) do client:action("use") end
openings(false, false)
walk(both, 4.105, -6.505)
walk(both, 5.635, -6.505)
walk(both, 6.581, -6.224)
useBoth("sitting")
walk(both, 5.305, -6.505)
walk(both, 5.305, -8.44)
walk(both, 6.386, -8.44)
useBoth("bed")
for _, client in ipairs(both) do client:close("Test complete") end
print("PASS two UDP clients, travel, stairs, doors 04 and 14, simultaneous seats, beds and standing")
