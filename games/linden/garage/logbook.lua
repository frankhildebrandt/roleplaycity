-- Who changed which car, from what to what.
local Wire = require("games.linden.records.wire")
local Registration = require("games.linden.vehicles.registration")
local Logbook = require("games.linden.records.chronicle").extend({
    table = "car_log", most = 10000, size = 50, numbers = {car = true, kind = true},
    columns = {"name", "account", "role", "car", "kind", "driver", "action", "before", "after", "plate"},
})

-- The first entries only name the number in the fleet.
function Logbook.plate(entry)
    return entry.plate ~= "" and entry.plate or Registration.of(entry.car)
end

function Logbook:of(car, before)
    local plate = Registration.read(car)
    return self:page(before, function(entry) return entry.kind == car.kind and Logbook.plate(entry) == plate end)
end

-- Search the names of the people, the plate and, for the server team, the pseudonym of the account.
function Logbook:search(text, before, accounts)
    text = Wire.fold(text)
    return self:page(before, function(entry)
        local words = table.concat({entry.name, entry.driver, Logbook.plate(entry), accounts and entry.account or nil}, "\n")
        return Wire.fold(words):find(text, 1, true) ~= nil
    end)
end

return Logbook
