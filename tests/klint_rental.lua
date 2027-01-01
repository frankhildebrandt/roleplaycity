local Fixture = require("tests.economy.fixture")
local Locations = require("games.linden.klint.rental.locations")
local Tariff = require("games.linden.klint.rental.tariff")
local Collision = require("games.linden.vehicles.collision")
local Record = require("games.linden.economy.record")
local Fleet = require("games.linden.admin.fleet")
local f = Fixture.new()
local p,inbox = f:join(1,"Ari")
local guest = f:join(2,"Ben")
local sim,world = f.sim,f.sim.world
local cars = world.vehicles
local function desk()
    p.x,p.z = 131.235,13036.683
    sim.world.occupants:update(p)
    assert(Locations.terminal(p)==Locations.desk)
end
local function park(s,car)
    car.x,car.z,car.y,car.yaw,car.speed = s.x,s.z,world:height(s.x,s.z),s.yaw,0
end
local function enter(car)
    p.x,p.z = car.x-car.spec.halfWidth-0.45,car.z+car.spec.seatZ
    assert(not world:blocked(p.x,p.z,0.32))
    assert(sim.game.action(world,p,sim.players,"ride") and car.driver==p.id)
end

local copy = require("engine.world").new(sim.game.layout)
sim.game.prepare(copy)
local sender,receiver = sim.game.replication.sender(world),sim.game.replication.receiver(copy)
local function sync()
    sim.tick = sim.tick+3
    sender:step(sim.tick,{p},function(id,data)
        assert(id==p.id and receiver:receive(data))
    end)
    receiver:update(0.1)
end
sync()
local initial = p.economy.bank
f:action(p,"rent 2 12500","far")
desk()
f:action(p,"rent 2 1","changed")
p.economy.bank = 12499
f:action(p,"rent 2 12500","funds")
p.economy.bank = initial
f.store.failed = true
f:action(p,"rent 2 12500","error")
assert(not p.rental and not p.economy.lease and p.economy.bank==initial)
f.store.failed = false
local blocked = {}
for i,b in ipairs(Locations.pickup) do
    local id = assert(Fleet.available(cars,nil,i+1))
    blocked[i] = Fleet.add(cars,id,b)
end
f:action(p,"rent 2 12500","full")
assert(not p.rental and p.economy.bank==initial)
for _,car in ipairs(blocked) do Fleet.remove(cars,car) end
f:action(p,"rent 2 12500","first")
local car = assert(p.rental)
sync()
assert(copy.vehicles.list[car.id].kind==car.kind)
assert(car.keeper==p and inbox.rental==car.id and not f.inbox[2].rental)
assert(p.economy.bank==initial-12500 and p.economy.lease.kind==2)
f:action(p,"rent 2 12500","changed",p.economy.revision-1)
f:action(p,"rent 3 19000","active")
guest.x,guest.z = car.x-1.5,car.z
assert(not cars:nearest(guest))
guest.x,guest.z = 131,13037
f:action(guest,"rent return 10000","none")
guest.x,guest.z = 151,13037
enter(car)
for i=1,130 do cars:step(p,{x=0,z=-1},1/60) end
local driven = p.economy.lease.meters
assert(driven>6 and math.abs(driven-(Locations.pickup[1].z-car.z))<0.001)
f:action(p,"rent return 10000","busy")
local saved = Record.encode(p.economy)
assert(Record.decode(saved).lease.kind==2 and not Record.decode(saved..":R1,2,1,1"))
sim:leave(1)
sync()
assert(not cars.list[car.id] and not copy.vehicles.list[car.id])
p,inbox = f:join(1,"Ari")
assert(not p.rental and math.abs(p.economy.lease.meters-driven)<0.001)
desk()
f:action(p,"rent resume","first")
assert(p.economy.bank==initial-12500)
local lease = p.economy.lease
lease.meters = 12840
assert(Tariff.bill(lease,lease.start+86399).credit==9615)
assert(Tariff.bill(lease,lease.start+86400).credit==7115)
assert(Tariff.bill(lease,lease.start+86400*5).credit==-2885)
f:action(p,"rent return 10000","changed")
f.store.failed = true
f:action(p,"rent return 9615","error")
assert(p.rental and p.economy.bank==initial-12500 and p.economy.lease==lease)
f.store.failed = false
f:action(p,"rent return 9615","returned")
assert(not p.rental and not p.economy.lease and p.economy.bank==initial-2885)

-- Test all three exit lanes with all vehicle sizes, including the curb cuts.
for kind=2,4 do
    local rate = Tariff.rate(kind)
    for _,s in ipairs(Locations.stations) do
        desk()
        local bank = p.economy.bank
        f:action(p,"rent "..kind.." "..(rate.deposit+rate.daily),"first")
        car = p.rental
        assert(car.kind==kind)
        for _,bay in ipairs(Locations.pickup) do
            for i=0,148 do
                local z = bay.z-i/10
                assert(not Collision.blocked(cars,car,bay.x,world:height(bay.x,z),z,0),bay.x.." / "..z)
            end
        end
        p.x,p.z = s.terminalX+1,s.terminalZ
        f:action(p,"rent return "..rate.deposit,"park")
        enter(car)
        park(s,car)
        assert(cars:use(p,sim.players) and Locations.terminal(p)==s,s.name)
        assert(Locations.parked(car,s))
        car.yaw = s.yaw+math.pi
        assert(Locations.parked(car,s))
        car.speed = 1
        assert(not Locations.parked(car,s))
        car.speed = 0
        f:action(p,"rent return "..rate.deposit,"returned")
        assert(not cars.list[car.id] and not inbox.rental and p.economy.bank==bank-rate.daily)
    end
end
print("PASS Conway contracts, persistence, mileage, escrow, ownership and seven returns")
