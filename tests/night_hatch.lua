-- Both pharmacies lock up for the night, let everybody out and sell through the hatch.
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Night = require("games.linden.doors.night")
local Places = require("games.linden.economy.places")
local f = Fixture.new()
local sim = f.sim
local world, radius = sim.world, Game.radius
local p, q = f:join(1, "Nora"), f:join(2, "Emil")
assert(#Night == 2 and Night.is(22*3600) and Night.is(5.99*3600) and not Night.is(6*3600) and not Night.is(21.9*3600))

local function move(player, x, z)
    player.x, player.z, player.move = x, z, nil
    assert(not world:blocked(x, z, radius), ("Blocked at %.2f / %.2f"):format(x, z))
    sim.interest:update(player)
    world.occupants:update(player)
end

local function hour(n)
    world.environment = {stamp = n*3600}
    Game.updateDoors(world, sim.players, 0, radius)
    require("games.linden.doors").hours(world, sim.players, radius)
end

-- Walk through a door and tell whether it opened.
local function approach(player, door, side)
    local far = side*door.swing > 0 and door.depth + 0.8 or 1.1
    local x, z = door.x + side*door.sin*far, door.z + side*door.cos*far
    move(player, x, z)
    player.move = {x = -side*door.sin, z = -side*door.cos}
    Game.updateDoors(world, sim.players, 0.5, radius)
    player.move = nil
    return world.open[door.id] == true
end

local function settle(door)
    move(p, 0.5, 6) move(q, 2, 6)
    for _ = 1, 8 do Game.updateDoors(world, sim.players, 0.5, radius) end
    return not world.open[door.id]
end

for _, shop in ipairs(Night) do
    local id, hatch = shop.id .. "night", shop.hatch
    local site = assert(Places[id])
    hour(14)
    assert(not Night.closed(world, shop))
    local list = world.nightDoors[shop.id]
    assert(#list == #shop.doors, shop.id)
    local front = list[1]
    local inside = front.sin*(shop.inner.x - front.x) + front.cos*(shop.inner.z - front.z) > 0 and 1 or -1
    assert(front.automatic and approach(p, front, -inside) and settle(front), shop.id)

    -- By day the shutter is down. Even right in front of it nothing is for sale.
    local function queue() move(p, hatch.x + 1.1*hatch.nx, hatch.z + 1.1*hatch.nz) end
    queue()
    assert(not Places.at(world, p) and not Night.at(world, p))

    -- Somebody in the doorway delays the lock.
    assert(approach(p, front, -inside))
    for _ = 1, 5 do Game.updateDoors(world, sim.players, 0.1, radius) end
    move(p, front.x, front.z)
    hour(22)
    assert(not Night.closed(world, shop))
    assert(settle(front))
    hour(22.1)
    assert(Night.closed(world, shop))

    -- From outside neither walking up nor the key opens the door, from inside both do.
    assert(not approach(p, front, -inside) and Night.at(world, p) == shop)
    assert(not Game.action(world, p, sim.players, "use") and not world.open[front.id])
    assert(approach(q, front, inside) and settle(front) and Night.closed(world, shop))
    move(q, front.x + inside*front.sin*0.8, front.z + inside*front.cos*0.8)
    assert(not Night.at(world, q))
    assert(Game.action(world, q, sim.players, "use") and world.open[front.id])
    assert(settle(front) and Night.closed(world, shop))
    world.locks:release(sim.players)
    assert(Night.closed(world, shop))
    for i = 2, #list do assert(world.open[list[i].lockId]) end

    -- Even a door that the police looks after is only saved as locked if somebody did that, not for the night.
    local locks = world.locks
    local item = locks.byDoor[front]
    locks.entries[item.key] = {key = item.key, job = 1, lowest = 1, name = "Test"}
    locks:release(sim.players)
    assert(Night.closed(world, shop) and not item.locked)
    hour(7)
    world.open[front.lockId] = true
    locks:release(sim.players)
    assert(item.locked)
    world.open[front.lockId], locks.entries[item.key] = nil, nil
    locks:release(sim.players)
    hour(22.2)
    assert(Night.closed(world, shop) and not item.locked)

    -- The hatch takes cash and cards like the till inside. Nobody can buy through the pane from indoors.
    queue()
    assert(Places.at(world, p) == id and Places[id].stock == Places[shop.id].stock)
    p.state.activity, p.state.remaining = nil, nil
    f:action(p, "buy bandage cash", "bought")
    f:action(p, "buy tablets bank", "script")
    -- The lock reaches the client near the door.
    local seen = {}
    world:openDoorsNear(p, Game.visibility, function(key) seen[key] = true end)
    assert(seen[front.lockId])

    -- Staff who unlock the door at night open the shop again until the next evening.
    world.open[front.lockId] = nil
    hour(23)
    assert(not Night.closed(world, shop) and not Places.at(world, p))
    hour(6)
    for _, door in ipairs(list) do assert(not world.open[door.lockId] and not world.nightly[door.id]) end
    assert(approach(p, front, -inside) and settle(front))

    -- A broken door has no lock for the night until it is repaired. The seal of the police holds inside, outside and by day.
    world.open[front.brokenId] = true
    hour(22)
    assert(not Night.closed(world, shop) and not Places.at(world, p))
    world.open[front.brokenId] = nil
    hour(22.1)
    assert(Night.closed(world, shop))
    world.open[front.brokenId] = true
    assert(not approach(q, front, inside))
    hour(6)
    assert(Night.closed(world, shop) and not approach(p, front, -inside))
    world.open[front.lockId], world.open[front.brokenId] = nil, nil
    hour(7)
    assert(approach(p, front, -inside) and settle(front))
end

-- The clock of the running server starts both changes.
sim.environment = Game.environment.new()
sim.environment:setClock({mode = "cycle", startHour = 23, startMinute = 0, dayMinutes = 120, offsetMinutes = 0})
for _ = 1, 130 do sim:step() end
for _, shop in ipairs(Night) do assert(Night.closed(world, shop)) end
sim.environment:setClock({mode = "cycle", startHour = 9, startMinute = 0, dayMinutes = 120, offsetMinutes = 0})
for _ = 1, 130 do sim:step() end
for _, shop in ipairs(Night) do assert(not Night.closed(world, shop)) end
