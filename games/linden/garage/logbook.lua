-- Who changed which car, from what to what.
local Wire = require("games.linden.records.wire")
local Registration = require("games.linden.vehicles.registration")
local Logbook = require("games.linden.records.chronicle").extend({
    table = "car_log", most = 10000, size = 50, numbers = {car = true, kind = true},
    columns = {"name", "account", "role", "car", "kind", "driver", "action", "before", "after"},
})

function Logbook:of(car, before)
    return self:page(before, function(entry) return entry.car == car.id and entry.kind == car.kind end)
end

-- Search the names of the people, the pseudonym of the account and the plate.
function Logbook:search(text, before)
    text = Wire.fold(text)
    return self:page(before, function(entry)
        local words = table.concat({entry.name, entry.account, entry.driver, Registration.of(entry.car)}, "\n")
        return Wire.fold(words):find(text, 1, true) ~= nil
    end)
end

return Logbook
