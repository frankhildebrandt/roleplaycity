-- Sales between players in the database: the new step leaves older cars alone, one statement moves everything, and a server
-- that dies halfway finishes the sale at its next start.
local Condition = require("games.linden.replication.condition")
local History = require("games.linden.ownership.sale.history")
local Register = require("games.linden.ownership.register")
local Schema = require("games.linden.social.schema")
local Tuning = require("games.linden.vehicles.tuning")
local own = require("games.linden.ownership.sale.schema")
local Sales = {}

-- What the server before this step reads of the cars.
local function previous(database, plate)
    local row = database:read("SELECT owner, garage, condition FROM cars WHERE plate = '" .. plate .. "'")[1]
    return row[1], tonumber(database:read("SELECT count(*) FROM car_keys WHERE plate = '" .. plate .. "'")[1][1])
end

-- `database` works in an empty schema and stops before the step of the sales at first.
function Sales.migrate(database)
    local step
    for i, sql in ipairs(Schema) do if sql == own then step = i end end
    database:migrate({unpack(Schema, 1, step - 1)})
    database:read([[INSERT INTO cars (plate, owner, kind, code, condition, doors, garage)
        VALUES ('AB 1', 'Mira:0', 2, ']] .. Tuning.stock .. "', '" .. Condition.write(Condition.new) .. [[', 0, 'osttor');
        INSERT INTO car_keys VALUES ('AB 1', 'Zoe:0'), ('AB 1', 'Emil O''Neil:0')]])
    database:migrate(Schema)
    local deeds = Register.new()
    deeds:load(database)
    assert(#deeds.history:of("AB 1") == 0 and deeds.plates["AB 1"].keys["Zoe:0"])
    local other = deeds:issue("Mira:0", 1, Tuning.stock, Condition.new, "osttor")
    deeds:grant(other, "Zoe:0")

    local sale = {id = 1, plate = "AB 1", seller = "Mira:0", buyer = "Emil O'Neil:0", sellerName = "Mira Möwe",
                  buyerName = "Emil O'Neil; DROP TABLE cars; --", at = 1000}
    local job = deeds:sell(sale)
    assert(not job.done and database:flush(5) and job.done)
    local owner, keys = previous(database, "AB 1")
    assert(owner == sale.buyer and keys == 0)
    owner, keys = previous(database, other.plate)
    assert(owner == "Mira:0" and keys == 1, "Another car changed")

    -- The same statement again, as after a lost answer, leaves a new key and a later owner alone.
    deeds:grant(deeds.plates["AB 1"], "Zoe:0")
    deeds:inherit("Emil O'Neil:0", "Emil O'Neil:1")
    database:write(History.statement, 1, sale.plate, sale.seller, sale.buyer, sale.sellerName, sale.buyerName, sale.at)
    assert(database:flush(5))
    owner, keys = previous(database, "AB 1")
    assert(owner == "Emil O'Neil:1" and keys == 1)

    local again = Register.new()
    again:load(database)
    local known = again.history:of("AB 1")
    assert(#known == 1 and known[1].buyerName == sale.buyerName and known[1].sellerName == "Mira Möwe" and known[1].at == 1000)
    assert(again.history.serial == 1 and again.plates["AB 1"].keys["Zoe:0"])

    -- A refused statement is never done.
    local stderr = io.stderr
    io.stderr = {write = function() end}
    job = database:write("INSERT INTO car_sales (id) VALUES ($1)", 2)
    assert(database:flush(5) and not job.done)
    io.stderr = stderr
end

Sales.crash = require("tests.car_sale_crash")
return Sales
