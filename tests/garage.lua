local Fixture = require("tests.economy.fixture")
local Record = require("games.linden.economy.record")
local Fleet = require("games.linden.vehicles")
local Catalog = require("games.linden.vehicles.catalog")
local Chassis = require("games.linden.vehicles.chassis")
local Tuning = require("games.linden.vehicles.tuning")
local Parts = require("games.linden.vehicles.tuning.parts")
local Setting = require("games.linden.vehicles.tuning.setting")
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
    assert(world.vehicles:nearest(driver) == car, car.spec.name)
    assert(Game.action(world,driver,f.sim.players,"ride") and driver.state.car == car.id)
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

    -- The newer parts append their own suffix and leave everything in front of it untouched.
    local cars = 0
    for kind, spec in ipairs(Catalog) do
        if not spec.cycle then
            local fit = Tuning.decode(spec, code)
            for key, choices in pairs(Parts) do
                if type(choices) == "table" and choices[1] and Tuning.takes(spec, key) then fit[key] = #choices-1 end
            end
            local full = Tuning.encode(fit)
            assert(#full == 14 and full:sub(1,6) == code and Tuning.encode(Tuning.decode(spec, full)) == full)
            assert(not Tuning.decode(spec, code .. "00000000") and Tuning.trim(Tuning.pad(code)) == code)
            fit.nitro = 7
            assert(not Tuning.decode(spec, Tuning.encode(fit)), "Unknown part")
            state.garage[kind], cars = full, cars+1
        end
    end
    local extended = Record.encode(state)
    assert(#extended == #encoded + 2 + 9*cars and extended:sub(1,#encoded) == encoded)
    assert(Record.encode(Record.decode(extended)) == extended)
    state.garage = {[1] = Tuning.stock .. "10000000"}
    assert(Record.encode(state) == old .. ":T110000000" and Record.decode(old .. ":T110000000").garage[1] == state.garage[1])
    local electric = Tuning.decode(Catalog[3], Tuning.stock)
    electric.nitro = 1
    assert(not Tuning.decode(Catalog[3], Tuning.encode(electric)), "Nothing burns in an electric car")
    for _, suffix in ipairs({":G",":G0000000",":G1000000",":G1______",":G1"..code.."1"..code,":T",":T100000000",":T1______"}) do
        assert(not Record.decode(old .. suffix))
    end
end

-- The drawing board on the client against the real server: try, review, build in, and follow the work of others.
local function board()
    local car = fleet.list[21]
    local sent
    local hud = {send = function(_, message) sent = message end, dismiss = function(self) self.closed = true end}
    p.x, p.z = Chassis.point(car, -car.spec.halfWidth - 0.6, 0)
    f.sim.open = true
    f.sim.service.garage:update()
    assert(inbox.garage.role == "local")
    local shop, bank = Workshop.new(car, hud, inbox), p.economy.bank
    for key, value in pairs({paint = 128, rim = 19, motor = 2, service = 1}) do shop:choose(key, value) end
    assert(shop:price() == 64500 and car.code == Tuning.stock)
    shop:nudge("power", 500)
    assert(shop.stage.car.fit.power == Setting.field("power").high and shop:price() == 64500)
    shop:choose("power", 20)
    shop:press("next")
    assert(shop.review and not sent)
    shop:choose("paint", 3)
    shop:press("undo")
    assert(shop.stage.car.fit.paint == 128, "Nothing changes during the review")
    shop:press("back")
    assert(not shop.review and not hud.closed)

    -- Somebody else changes the car first. Nothing is lost, and the next request builds on their work.
    local code = shop.stage.car.code
    shop:press("next")
    shop:press("next")
    assert(sent == ("garage fit 21 %s %s"):format(Tuning.stock, code) and shop.waiting)
    local other = Tuning.decode(car.spec, car.code)
    other.paint = 7
    Tuning.apply(car, Tuning.encode(other))
    f:send(p, sent)
    shop:sync(inbox)
    assert(not shop.waiting and shop.note:find("inzwischen", 1, true) and shop.original == car.code and shop.stage.car.code == code)
    shop:press("next")
    shop:press("next")
    f:send(p, sent)
    shop:sync(inbox)
    assert(car.code == code and shop:price() == 0 and shop.note and p.economy.bank == bank)
    shop:press("next")
    assert(hud.closed, "Without a change the button closes the board")

    f:send(p, "roof")
    assert(not car.open)
    mount(car, p)
    f:send(p, "roof")
    assert(car.open)
    f:send(p, "roof")
    assert(car.open, "Cannot interrupt a roof cycle")
    assert(fleet:use(p))
end

local function replication()
    local server, peer = {vehicles = Fleet.new(world), dynamic = {list = {}}}, {vehicles = Fleet.new(world), dynamic = {list = {}}}
    local sender, receiver = Game.replication.sender(server), Game.replication.receiver(peer)
    local users, sent = {{x=0,z=0}}, {}
    local function send(id, data, reliable)
        assert(reliable and data:sub(1,5) == "obj G" and #data <= 1024)
        assert((#data - #("obj G" .. data:match("^obj G(%d+ )"))) % (Tuning.width+3) == 0)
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
    for _, page in ipairs(sent) do assert(receiver:receive(page) and not receiver:receive(page)) end
    sent = {}
    for _, c in ipairs(peer.vehicles.list) do assert(c.fit.accent == c.id) end
    receiver:update(1.5)
    assert(car.open and math.abs(car.roof-0.5) < 1e-6)
    sender:leave(1)
    sender:step(93,users,send)
    assert(receiver:receive(sent[1]) and math.abs(car.roof-0.5) < 0.02 and not receiver:receive(data))
    receiver:update(1.6)
    assert(car.roof == 1)
    sender:step(183,users,error)
    Game.replication.receiver(peer)
    assert(not car.open and car.roof == 0 and car.code == Tuning.stock)
end

-- The page of one log entry names the car by its plate, also in entries from before cars had one of their own.
local function entry()
    local Entry = require("games.linden.devices.tuning.entry")
    local Registration = require("games.linden.vehicles.registration")
    for given, shown in pairs({["KX 417"] = "KX 417", [""] = Registration.of(7)}) do
        local words = {}
        local ui = {theme = {}, text = function(_, text) words[#words + 1] = text end}
        local row = {id = 1, at = 0, name = "Nora West", account = "nora", role = "tuner", car = 7, kind = 1, driver = "",
                     action = "fuel", before = "20", after = "100", plate = given, changes = {}}
        Entry.draw(ui, {x = 0, y = 0, w = 700, h = 400}, {page = {entry = row}, hud = {scroll = 0}})
        assert(words[1]:find(shown, 1, true), words[1])
    end
end

formats()
board()
entry()
replication()
print("PASS garage | saved formats, drawing board, conflict, replication and roof events")
