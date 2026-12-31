-- What the workshop built into the cars of the city survives a restart. Rented and temporary cars leave with their fit.
local Tuning = require("games.linden.vehicles.tuning")
local Shelf = {}

-- A bay may carry another model after an update. Its old fit then stays unused until somebody works on the new car.
function Shelf.load(database, fleet)
    for _, row in ipairs(database:read("SELECT car, kind, code FROM car_fits")) do
        local car, code = fleet.list[tonumber(row[1])], row[3]
        if car and car.kind == tonumber(row[2]) and Tuning.decode(car.spec, code) then Tuning.apply(car, code) end
    end
end

function Shelf.keep(database, car)
    if car.temporary then return end
    database:write([[INSERT INTO car_fits (car, kind, code) VALUES ($1, $2, $3)
        ON CONFLICT (car) DO UPDATE SET kind = excluded.kind, code = excluded.code]], car.id, car.kind, car.code)
end

return Shelf
