local Fixture = require("tests.economy.fixture")
local Money = require("games.linden.economy.money")
local Record = require("games.linden.economy.record")
local Fleet = require("games.linden.vehicles")
local Catalog = require("games.linden.vehicles.catalog")
local Chassis = require("games.linden.vehicles.chassis")
local Tuning = require("games.linden.vehicles.tuning")
local Garage = require("games.linden.replication.garage")
local Workshop = require("games.linden.vehicles.workshop")
local Game = require("games.linden")
local f = Fixture.new()
local world = f.sim.world
local fleet = world.vehicles
local p, inbox = f:join(1, "Nora")

local function mount(car, driver)
    driver.x, driver.z = Chassis.point(car, -car.spec.halfWidth-0.47, car.spec.seatZ)
    assert(not world:blocked(driver.x,driver.z,Game.radius) and not fleet:blocked(driver.x,driver.z,Game.radius))
    assert(Game.interaction(world,driver,f.sim.players) == "car", car.spec.name)
    assert(Game.action(world,driver,f.sim.players,"use") and driver.state.car == car.id)
end

-- Existing profiles need no migration. Even a full garage fits in the private record.
local function formats()
    local state = Record.new()
    local old = Record.encode(state)
    assert(not old:find(":G") and Record.encode(Record.decode(old)) == old)
    local maximum = {paint=128,accent=128,trim=128,rim=19,wrap=15,service=3,motor=2,brakes=2}
    local code = Tuning.encode(maximum)
    local light = Tuning.encode({paint=128,accent=128,trim=0,rim=0,wrap=0,service=0,motor=0,brakes=0})
    state.garage = {}
    for kind, spec in ipairs(Catalog) do
        assert(not Tuning.decode(spec, "______") and not Tuning.decode(spec, "00000?"))
        assert(not spec.cycle or not Tuning.decode(spec,code))
        local selected = spec.cycle and light or code
        assert(Tuning.encode(Tuning.decode(spec,selected)) == selected)
        state.garage[kind] = selected
    end
    local encoded = Record.encode(state)
    assert(#encoded == #old + 2 + 7*#Catalog and Record.encode(Record.decode(encoded)) == encoded)
    for _, suffix in ipairs({":G",":G0000000",":G1000000",":G1______",":G1"..code.."1"..code}) do
        assert(not Record.decode(old .. suffix))
    end
end

local function checkout()
    local car = fleet.list[21]
    mount(car,p)
    local sent
    local shop = Workshop.new(car, {send = function(_,message) sent = message end})
    shop:request(inbox)
    assert(sent == "econ view")
    f:send(p,sent)
    shop:sync(inbox)
    shop:choose("paint",128)
    shop:choose("rim",19)
    shop:choose("motor",2)
    shop:choose("service",1)
    assert(shop:price() == 64500 and car.code == Tuning.stock)
    shop:press("next", inbox)
    assert(shop.review and sent == "econ view")
    shop:press("back", inbox)
    assert(not shop.review and p.economy.bank == Money.bank)
    local code = shop.stage.car.code
    local command = "tune 21 " .. code
    f:action(p,"tune 20 "..code.." bank","busy")
    f:action(p,"tune 21 ______ bank","invalid")
    f:action(p,command.." other","invalid")
    f:action(p,command.." cash","funds")
    car.speed = 0.001
    f:action(p,command.." bank","busy")
    car.speed, f.store.failed = 0, true
    f:action(p,command.." bank","error")
    assert(p.economy.bank == Money.bank and p.economy.cash == Money.cash and car.code == Tuning.stock)
    f.store.failed = false
    shop:press("next",inbox)
    shop:press("next",inbox)
    local revision = p.economy.revision
    assert(sent == "econ "..revision.." "..command.." bank")
    f:send(p,sent)
    shop:sync(inbox)
    assert(not shop.review and shop:price() == 0 and shop.note and car.code == code)
    assert(p.economy.bank == Money.bank-64500 and p.economy.garage[car.kind] == code)
    f:action(p,command.." bank","changed",revision)
    f:action(p,command.." bank","invalid")
    assert(p.economy.bank == Money.bank-64500)
    f:send(p,"roof")
    assert(car.open)
    f:send(p,"roof")
    assert(car.open, "Cannot interrupt a roof cycle")
    assert(fleet:use(p))
    f:action(p,"tune 21 000000 cash","busy")
    local guest = f:join(2, "Sven")
    p.x, p.z = 0, 0
    mount(car,guest)
    assert(car.code == Tuning.stock, "Other driver inherited the purchase")
    local fit = Tuning.decode(car.spec,car.code)
    for i = 1,3 do
        fit.service = i
        f:action(guest,"tune 21 "..Tuning.encode(fit).." cash","tuned")
        assert(guest.economy.cash == Money.cash and car.fit.service == i)
    end
    fit.paint = 99
    f:action(guest,"tune 21 "..Tuning.encode(fit).." cash","tuned")
    assert(guest.economy.cash == Money.cash - 3500)
    f.sim:leave(2)
    f.sim:leave(1)
    p = f:join(1, "Nora")
    mount(car,p)
    assert(car.code == code and p.economy.bank == Money.bank-64500)
    local old = p.economy.bank
    f:action(p, "tune 21 000000 bank", "tuned")
    assert(p.economy.bank == old and car.code == Tuning.stock)
    assert(fleet:leave(p))
end

local function replication()
    local server, peer = {vehicles = Fleet.new(world), dynamic = {list = {}}}, {vehicles = Fleet.new(world), dynamic = {list = {}}}
    local sender, receiver = Game.replication.sender(server), Game.replication.receiver(peer)
    local users, sent = {{x=0,z=0}}, {}
    local function send(id, data, reliable)
        assert(reliable and data:sub(1,5) == "obj G" and #data <= 1024)
        assert(#data == #("obj G" .. data:match("^obj G(%d+)") .. " ") + 8 * #server.vehicles.list)
        sent[#sent+1] = data
    end
    sender:step(0,users,error)
    for _, car in ipairs(server.vehicles.list) do
        local fit = Tuning.decode(car.spec,Tuning.stock)
        fit.accent = car.id
        Tuning.apply(car,Tuning.encode(fit))
        if car.spec.roof then car.open,car.changedAt = true,3 end
    end
    sender:step(3,users,send)
    sender:step(6,users,error)
    local data = assert(sent[1])
    local car = peer.vehicles.list[21]
    assert(not receiver:receive(data.."00000000") and car.code == Tuning.stock)
    assert(receiver:receive(data) and not receiver:receive(data))
    for _, c in ipairs(peer.vehicles.list) do assert(c.fit.accent == c.id) end
    receiver:update(1.5)
    assert(car.open and math.abs(car.roof-0.5) < 1e-6)
    sender:leave(1)
    sender:step(93,users,send)
    assert(receiver:receive(sent[2]) and math.abs(car.roof-0.5) < 0.02 and not receiver:receive(data))
    receiver:update(1.6)
    assert(car.roof == 1)
    sender:step(183,users,error)
    Game.replication.receiver(peer)
    assert(not car.open and car.roof == 0 and car.code == Tuning.stock)
end

formats()
checkout()
replication()
print("PASS garage | checkout, account isolation, reconnect, rollback, service trials and roof events")
