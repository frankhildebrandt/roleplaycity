local shapes = require("games.linden.vehicles.doors.shapes")
local Doors = {shut = 0, open = 1, jammed = 2, gone = 3}
local floor = math.floor

-- All doors of a model, numbered from 1.
function Doors.of(spec)
    return shapes[spec] or {}
end

-- One number holds two bits per door, so an undamaged car with shut doors is 0.
function Doors.read(car, id)
    return floor((car.doors or 0) / 4^(id-1)) % 4
end

function Doors.write(car, id, state)
    car.doors = (car.doors or 0) + (state - Doors.read(car, id)) * 4^(id-1)
end

-- The same number without the doors that are only open, so whole doors count as 0.
function Doors.broken(car)
    local sum, rest, place = 0, car.doors or 0, 1
    while rest > 0 do
        local state = rest % 4
        if state >= Doors.jammed then sum = sum + state * place end
        rest, place = floor(rest / 4), place * 4
    end
    return sum
end

-- People get through a door that opens and through a hole.
function Doors.usable(car, id)
    return not id or Doors.read(car, id) ~= Doors.jammed
end

-- The door on one side of the car that is closest to a place along it.
function Doors.beside(spec, side, z)
    local best, distance
    for id, door in ipairs(Doors.of(spec)) do
        local gap = math.max(door.front - z, z - door.rear, 0)
        if door.side == side and (not distance or gap < distance) then best, distance = id, gap end
    end
    return best
end

return Doors
