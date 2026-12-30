local Look = require("games.linden.character.look")
local Seating = require("games.linden.vehicles.seating")
local Weight = require("games.linden.character.weight")
local Riders = {}

-- The running mass of every model already carries a driver of 75 kg. Hips and trunk of a seated person weigh most
-- this far above the floor below the seat.
local standard, middle = 75, 0.65

-- Whether the load was measured with the same people on the same seats.
local function current(load, riders)
    local count = 0
    for seat, player in pairs(riders) do
        if load.looks[seat] ~= player.state.look then return false end
        count = count + 1
    end
    return count == load.count
end

-- Sum up the people: their mass, and its moments to the right, to the front, upwards and around the middle.
local function measure(car, riders)
    local load = {looks = {}, count = 0, mass = 0, right = 0, ahead = 0, high = 0, spin = 0}
    for seat, player in pairs(riders) do
        local place = Seating.place(car, seat)
        local kg = Weight.of(Look.decode(player.state.look)) - (seat == 1 and standard or 0)
        load.looks[seat], load.count = player.state.look, load.count + 1
        load.mass, load.right = load.mass + kg, load.right + kg * place.x
        load.ahead, load.high = load.ahead - kg * place.z, load.high + kg * (place.y + middle)
        load.spin = load.spin + kg * (place.x^2 + place.z^2)
    end
    return load
end

-- Bring the load of a car up to date. A new table stands for a new load, so whoever used the old one can tell.
function Riders.weigh(car)
    local riders = car.riders
    if not riders or not next(riders) then car.load = nil
    elseif not car.load or not current(car.load, riders) then car.load = measure(car, riders) end
end

function Riders.board(car, player, seat)
    car.riders = car.riders or {}
    car.riders[seat] = player
    if seat == 1 then car.driver = player.id end
    player.state.car, player.state.seat, player.state.sitting = car.id, seat > 1 and seat or nil, true
    Riders.weigh(car)
end

function Riders.leave(car, player)
    local seat = player.state.seat or 1
    if car.riders then car.riders[seat] = nil end
    if seat == 1 then car.driver = nil end
    player.state.car, player.state.seat, player.state.sitting = nil, nil, false
    Riders.weigh(car)
end

function Riders.aboard(car, player)
    return car ~= nil and car.riders ~= nil and car.riders[player.state.seat or 1] == player
end

-- A client learns from the states of the players who sits where.
function Riders.observe(fleet, players)
    for _, car in pairs(fleet.list) do
        if car.riders then for seat in pairs(car.riders) do car.riders[seat] = nil end end
    end
    for _, player in pairs(players) do
        local state = player.state
        local car = state and state.car and fleet.list[state.car]
        if car and Seating.place(car, state.seat) then
            car.riders = car.riders or {}
            car.riders[state.seat or 1] = player
        end
    end
    for _, car in pairs(fleet.list) do
        if car.riders or car.load then Riders.weigh(car) end
    end
end

return Riders
