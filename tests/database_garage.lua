-- The fit of a car and the log of the workshop survive a restart. A bay with another model keeps its stock look.
local Fleet = require("games.linden.vehicles")
local World = require("engine.world")
local Game = require("games.linden")
local Tuning = require("games.linden.vehicles.tuning")
local Logbook = require("games.linden.garage.logbook")
local Registration = require("games.linden.vehicles.registration")
local Shelf = require("games.linden.garage.shelf")

return function(database)
    local world = World.new(Game.layout)
    local fleet, log = Fleet.new(world), Logbook:new(database)
    local function build(car, choices)
        local fit, before = Tuning.decode(car.spec, car.code), car.code
        for key, value in pairs(choices) do fit[key] = value end
        Tuning.apply(car, Tuning.encode(fit))
        Shelf.keep(database, car)
        log:add({name = "Tara O'Neil", account = "Tara", role = "tuner", car = car.id, kind = car.kind, driver = "",
            action = "fit", before = before, after = car.code, plate = Registration.read(car)})
    end
    local car, moved = fleet.list[21], fleet.list[22]
    build(car, {paint = 9})
    build(car, {paint = 24, motor = 2, power = 35, height = -20})
    build(moved, {paint = 12})
    log:add({name = "Zoe", account = "Zoe", role = "admin", car = 21, kind = car.kind, driver = "Emil West", action = "fuel",
        before = "5", after = "100", plate = "AB 123"})
    assert(database:flush(5))
    database:read("UPDATE car_fits SET kind = kind + 1 WHERE car = 22")

    local again, book = Fleet.new(world), Logbook:new(database)
    Shelf.load(database, again)
    assert(again.list[21].code == car.code and again.list[21].fit.power == 35 and again.list[22].code == Tuning.stock)
    assert(#book.list == 4 and book.serial == log.serial)
    for i, entry in ipairs(log.list) do
        for key, value in pairs(entry) do
            local kept = book.list[i][key]
            assert(key == "at" and math.abs(kept - value) < 1 or kept == value, key)
        end
    end

    -- The oldest entry makes room in the database as well.
    local most = Logbook.most
    Logbook.most = 4
    book:add({name = "Zoe", account = "Zoe", role = "admin", car = 3, kind = 1, driver = "", action = "repair", before = "1", after = "0",
        plate = ""})
    Logbook.most = most
    assert(database:flush(5))
    local rows = Logbook:new(database).list
    assert(#rows == 4 and rows[1].id == 2 and rows[4].id == 5)
end
