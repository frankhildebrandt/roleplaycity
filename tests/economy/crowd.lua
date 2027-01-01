local Bags = require("games.linden.economy.bags")
local Cells = require("games.linden.ground.cells")
local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
local Record = require("games.linden.economy.record")
local Stream = require("games.linden.ground.stream")
-- Hundreds of bags: what everybody hears of them, in which order, and when a place is full.
local f = Fixture.new()
local p, inbox = f:join(1, "Nora")
local q, other = f:join(2, "Emil")
local service, ground = f.sim.service, f.sim.service.ground

-- Bags whose place is known without walking there.
local lying = {}
local function lay(x, z, id)
    local bag = Bags.new(id or "food")
    local spot = {x = math.floor(x*100)/100, z = math.floor(z*100)/100, yaw = 0, floor = 0}
    assert(not ground:book(p, p.economy, bag.key, spot, bag))
    lying[bag.key] = spot
    return bag.key
end
local function apart(player, spot)
    return math.sqrt((spot.x - player.x)^2 + (spot.z - player.z)^2)
end

-- Every bag within the radius is known at its true place, and none that is gone or far away.
local function check(player, list)
    for key, spot in pairs(lying) do
        assert(list.ground[key] or apart(player, spot) > Stream.radius, key)
    end
    for key, spot in pairs(list.ground) do
        assert(lying[key] and spot.x == lying[key].x and spot.z == lying[key].z, key)
        assert(apart(player, spot) < Stream.radius + Stream.margin + 2*Cells.size, key)
    end
end
local function settle()
    repeat
        f.sent = {}
        service:look()
    until #f.sent == 0
end

-- The closest bags come first, page by page and across the borders of the squares.
math.randomseed(5)
p.x, p.z, q.x, q.z = 48, 3, 4000, 4000
for _ = 1, 700 do lay(math.random()*130 - 30, math.random()*130 - 60) end
local last, pages = 0, 0
repeat
    local known = {}
    for key in pairs(inbox.ground) do known[key] = true end
    f.sent = {}
    service:look()
    local farthest, count = last, 0
    for key, spot in pairs(inbox.ground) do
        if not known[key] then
            count = count + 1
            assert(math.floor(apart(p, spot)) >= last, "A closer bag came later")
            farthest = math.max(farthest, math.floor(apart(p, spot)))
        end
    end
    assert(count <= Stream.page)
    last, pages = farthest, pages + 1
until #f.sent == 0
assert(pages > 4)
check(p, inbox)
assert(not next(other.ground))

-- Walking, travelling, laying and lifting in any order lead to the same picture as the world itself.
local function wander(player)
    local far = math.random(12) == 1
    player.x = far and 400 or math.max(-60, math.min(130, player.x + math.random(-20, 20)))
    player.z = math.max(-90, math.min(90, player.z + math.random(-20, 20)))
end
for round = 1, 400 do
    wander(p)
    wander(q)
    for _ = 1, 3 do
        local key = next(lying, math.random(2) == 1 and next(lying) or nil)
        local spot = lying[key]
        assert(not ground:book(p, p.economy, key, spot))
        lying[key] = nil
        for _, player in ipairs({p, q}) do Stream.tell(service, player, key, spot) end
        local laid = lay(math.random()*130 - 30, math.random()*130 - 60)
        for _, player in ipairs({p, q}) do Stream.tell(service, player, laid, lying[laid]) end
    end
    if round % 2 == 0 then service:look() end
    if round % 40 == 0 then
        settle()
        check(p, inbox)
        check(q, other)
    end
end

-- The same bag laid down in another square keeps its new place, whatever is reported late.
local key = next(lying)
local bag = ground:cell(Cells.index(lying[key].x, lying[key].z))[key].bag
assert(not ground:book(p, p.economy, key, lying[key]))
lying[key] = {x = 75.5, z = -20, yaw = 0, floor = 0}
assert(not ground:book(p, p.economy, key, lying[key], bag))
p.x, p.z = 60, -10
settle()
check(p, inbox)

-- One more bag costs everybody one line. A change of its content costs the others nothing.
p.x, p.z, q.x, q.z = 0, 5, 0.6, 3.2
settle()
Kit.pack(p.economy, {apple = 2})
f.sent = {}
f:action(p, "lay worn 1", "laid")
local lines = 0
for _, message in ipairs(f.sent) do
    if message[2]:sub(1, 7) == "ground " then
        lines = lines + 1
        assert(not message[2]:find("\n"))
    end
end
assert(lines == 2)
f.sent = {}
service:look()
assert(#f.sent == 0)

-- A full square refuses with a clear answer. The bag stays on the back, and those on the ground stay usable.
local cell = ground:cell(0, 0)
repeat lay(25, 25) until Cells.full(cell)
local worn = Kit.pack(p.economy, {apple = 2})
p.x, p.z = 2, 5
f.sim.interest:update(p)
local before = Record.encode(p.economy)
f:action(p, "lay worn 1", "crowded")
assert(Record.encode(p.economy) == before and Kit.worn(p.economy, "back").key == worn.key)
local first = next(cell)
assert(not ground:book(p, p.economy, first, cell[first].spot, cell[first].bag) and Cells.full(cell))
assert(not ground:book(p, p.economy, first, cell[first].spot) and not Cells.full(cell))
f:action(p, "lay worn 1", "laid")
