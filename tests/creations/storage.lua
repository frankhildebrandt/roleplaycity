-- Created articles on the shelves of a container and in the cupboard of a flat: put in, read again after a restart and
-- taken out, also if the article has become bigger in the meantime and lies over its neighbours and the edge.
local Containers = require("games.linden.tenancy.containers")
local Cupboard = require("games.linden.tenancy.cupboard")
local Fields = require("games.linden.creations.fields")
local Fixture = require("tests.admin.fixture")
local Goods = require("games.linden.economy.goods")
local Kit = require("tests.luggage")
local Luggage = require("games.linden.economy.luggage")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local reset = require("tests.creations.reset")
local database = require("tests.creations.shelf").new()
local container, flat = Containers[1].units[1], Stock.all()[1].units[1]
local last = Luggage.cupboard.columns * Luggage.cupboard.rows
local store, f, p, tenancy, world

-- The database in memory forgets the contracts, so they are signed again.
local function start(rented)
    reset()
    f, p = Fixture(store, database)
    store, tenancy, world = f.store, f.sim.service.tenancy, f.sim.world
    for _, unit in ipairs(rented and {container, flat} or {}) do world.leases:sign("Test:0", unit, math.floor(clock.unix())) end
    tenancy:tell(p)
end

local function stop() f.sim:leave(p.id) end

local function stand(x, z, floor)
    p.x, p.z, p.state.floor = x, z, floor
    f.sim.interest:update(p)
    world.occupants:update(p)
end

local places = {
    function() stand(container.x + container.nx, container.z, 0) end,
    function()
        for _, front in ipairs(Cupboard.fronts(Storeys.get(world.objects, flat.building, flat.level))) do
            if front.unit == flat then return stand(front.x + .45*front.nx, front.z + .45*front.nz, flat.level) end
        end
        error("No cupboard in " .. flat.id)
    end,
}

local function look() return f:action(p, "view cupboard-1", "ready").ground end

-- An answer with the bag open also names the revision of that bag.
local function move(text, status)
    local state = f.inbox[p.id].economy.state
    f:action(p, text, status or "moved", state.revision .. "." .. state.groundRevision)
end

-- One piece in the first corner with an apple beside it and one in the last field.
start(true)
f:admin(p, "goods new " .. Fields.write({name = "Kiste", text = "", grams = 300, w = 1, h = 1, stack = false, sign = "box",
                                         color = "red", state = "open", note = ""}), "created")
p.economy.pocket.slots = {}
for _, place in ipairs(places) do
    for _, id in ipairs({"neuaaa", "neuaaa", "apple"}) do f:admin(p, ("item %d %s"):format(p.economy.revision, id), "added") end
    place()
    local key = look().key
    for _, entry in ipairs({{"neuaaa", 1}, {"apple", 2}, {"neuaaa", last}}) do
        move(("drop %s %s %d"):format(Kit.at(p.economy.pocket, entry[1]), key, entry[2]))
    end
end
local saved = store:read("&Test")
stop()

local function lies(bag, pieces, apples)
    assert(Kit.count(bag, "neuaaa") == pieces and Kit.count(bag, "apple") == apples)
end

-- The same size. Nothing in the file changes by reading it.
start(true)
for _, place in ipairs(places) do
    place()
    lies(look(), 2, 1)
end
assert(store:read("&Test") == saved and Goods.neuaaa.w == 1)
stop()

-- Now the article is bigger. Both stores open, and everything comes out again in any order.
local row = database.rows.created_goods[2048]
assert(row[6] == "1" and row[7] == "1")
row[6], row[7] = "3", "2"
start(true)
assert(Goods.neuaaa.w == 3 and Goods.neuaaa.h == 2)
p.economy.pocket.slots = {}
for i, place in ipairs(places) do
    place()
    local bag = look()
    lies(bag, 2, 1)
    -- Nothing else gets in its way any more.
    for _, slot in ipairs(i == 1 and {last, 2} or {1, 2}) do move(("drop %s %d pocket 0"):format(bag.key, slot)) end
    lies(look(), 1, 0)
    lies(p.economy.pocket, 1, 1)
    p.economy.pocket.slots = {}
end
stop()

-- What is left waits at the City Hall once the contracts are over.
start()
stand(Cupboard.counter.x, Cupboard.counter.z + 1.4, 0)
assert(#f.inbox[p.id].homes.waiting == 2)
for left = 1, 0, -1 do
    local bag = look()
    move(("drop %s pocket 0"):format(Kit.at(bag, "neuaaa")))
    assert(#f.inbox[p.id].homes.waiting == left)
end
lies(p.economy.pocket, 2, 0)
stop()
reset()
