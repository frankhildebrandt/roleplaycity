local Bags = require("games.linden.economy.bags")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Keys = require("games.linden.economy.keys")
local Kit = require("tests.luggage")
local Reach = require("games.linden.ground.reach")
local Record = require("games.linden.economy.record")
local Seats = require("games.linden.seats")
local place = require("games.linden.ground.spot")
-- A bag only goes where its owner gets hold of it again, and it never takes the place of another one.
local f = Fixture.new()
local world, ground = f.sim.world, f.sim.service.ground
local p = f:join(1, "Nora")
local function stand(x, z, yaw)
    p.x, p.z, p.yaw, p.state.floor = x, z, yaw or 0, 0
    f.sim.interest:update(p)
end

-- Under the furniture of the Ruby Rooms a bag at the feet would be out of reach for everybody.
local worn = Kit.pack(p.economy, {apple = 2})
stand(-227.53029010412, 11857.3779252)
assert(not world:blocked(p.x, p.z, Game.radius))
local before = Record.encode(p.economy)
f:action(p, "lay worn 1", "tight")
assert(Record.encode(p.economy) == before and Kit.worn(p.economy, "back").key == worn.key)
assert(not next(ground:spots(p.x, p.z)))

-- Whoever lays something down on a seat gets hold of it after standing up.
math.randomseed(3)
local sat = 0
for _ = 1, 1500 do
    stand(-226.5 + (math.random() - 0.5)*16, 11857 + (math.random() - 0.5)*16, math.random()*6 - 3)
    local seat = not world:blocked(p.x, p.z, Game.radius) and Seats.nearest(world, p, {p})
    if seat then
        Seats.sit(p, seat)
        local spot = place(world, p, {})
        assert(Seats.stand(p, world, {p}))
        assert(not spot or Reach.to(world, p, spot))
        sat = sat + 1
    end
end
assert(sat > 50)

-- After the clock was set back a new bag can carry a known name. Both stay, also if the name is hidden inside.
stand(2, 5)
local first = f:action(p, "lay worn 1", "laid") and next(ground:spots(p.x, p.z))
assert(first == worn.key)
local twin, inner = Kit.pack(p.economy, {pistol = 1}), Bags.new("shopping")
assert(not Bags.stow(twin, inner))
twin.key, inner.key = first, first
f:action(p, "lay worn 1", "laid")
local names, lying = {}, 0
ground:around(p.x, p.z, 3, function(key, entry)
    lying = lying + 1
    local function note(thing)
        if thing.slots then
            assert(not names[thing.key])
            names[thing.key] = true
        end
    end
    assert(key == entry.bag.key)
    note(entry.bag)
    Bags.each(entry.bag, note)
    assert(Kit.count(entry.bag, key == first and "apple" or "pistol") > 0)
end)
assert(lying == 2)

-- The booking itself refuses to replace a bag.
local cell = ground:cell(0, 0)
local other = Bags.new("pack")
other.key = first
assert(ground:book(p, p.economy, first, {x = 9, z = 9, yaw = 0, floor = 0}, other) == "error")
assert(Kit.count(cell[first].bag, "apple") == 2 and Keys.next() ~= first)
