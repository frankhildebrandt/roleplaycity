local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Kit = require("tests.luggage")
local Pace = require("tests.pace")
local Places = require("games.linden.economy.places")
local targets = require("games.linden.island.atlas").targets
local f = Fixture.new()
local p = f:join(1, "Nora")
local sim, world = f.sim, f.sim.world

-- Walk from the real map arrivals with ordinary server input, including the manually operated café door.
local function walk(id, x, z)
    local origin = targets[id] and targets[id].origin or {x = 0, z = 0, yaw = 0}
    local c, s = math.cos(math.rad(origin.yaw)), math.sin(math.rad(origin.yaw))
    local tx, tz = origin.x+c*x+s*z, origin.z-s*x+c*z
    for _ = 1, Pace.ticks(tx-p.x, tz-p.z, true) do
        local dx, dz = tx-p.x, tz-p.z
        local d = math.sqrt(dx*dx+dz*dz)
        if d < .06 then return end
        local door = world:nearDoor(p, Game.reach)
        if door and not door.automatic and not world.open[door.id] then sim:action(p, "use") end
        sim:input(p, {x = dx/d, z = dz/d, run = true})
        sim:step()
    end
    error(("Blocked on the way to %s at %.2f / %.2f (target %.2f / %.2f)"):format(id, p.x, p.z, tx, tz))
end

local function visit(id, action, ...)
    if id ~= "cafe" then assert(sim:action(p, "travel:" .. id)) end
    assert(not Places.at(world, p))
    for _, point in ipairs({...}) do walk(id, point[1], point[2]) end
    sim:input(p, nil)
    for _ = 1, 60 do sim:step() end
    assert(Places.at(world, p) == id, id)
    f:action(p, action, "bought")
end

visit("cafe", "buy pastry cash", {0, 1}, {0, -6.25})
visit("shop", "buy pack bank", {0, -1}, {3.94, -1})
f:action(p, "deposit 165", "paid")
visit("restaurant", "buy stew cash", {0, -1}, {-1.25, -1})
visit("lindwurm", "buy bandage cash", {0, -1.3}, {1.7, -4.03})
visit("kneipe", "buy beer bank", {0, -4.15}, {-.75, -5.14})
visit("gaengeviertel", "buy haze cash", {0, 2}, {0, -8.67}, {-5.42, -8.67}, {-5.42, -18.52},
    {-14.5, -18.52}, {-14.5, -19.75}, {-14.5, -23.76})
visit("motel", "buy locker bank", {0, -8.1})
f:action(p, "drop " .. Kit.at(p.economy.pocket, "bread") .. " locker 0", "moved")
assert(Kit.count(p.economy.locker, "bread") == 1)

-- Reach all outdoor terminals from the advertised destinations and use the same server actions as the till.
for _, box in ipairs(require("games.linden.island.terminals")) do
    local id = box.destination
    assert(sim:action(p, "travel:" .. id))
    assert(not Places.at(world, p))
    local cell = world.grid:at(box.x, box.z)
    assert(cell.terminal == box and world:blocked(box.x, box.z, Game.radius))
    local z = box.z - (targets[id].origin and targets[id].origin.z or 0)
    walk(id, box.offset, z + 1.52)
    sim:input(p, nil)
    for _ = 1, 60 do sim:step() end
    local here = Places.at(world, p)
    assert(here == "atm" .. id and Places.bank(here), id)
    local cash, bank = p.economy.cash, p.economy.bank
    f:action(p, "deposit 165", "paid")
    assert(p.economy.cash == cash - 165 and p.economy.bank == bank + 165)
    f:action(p, "withdraw 165", "paid")
    assert(p.economy.cash == cash and p.economy.bank == bank)
    f:action(p, "buy water bank", "unavailable")
    p.z = box.z - 1
    assert(not Places.bank(Places.at(world, p)), id)
    f:action(p, "withdraw 165", "far")
end
