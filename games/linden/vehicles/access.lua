local Boarding = require("games.linden.vehicles.boarding")
local Chassis = require("games.linden.vehicles.chassis")
local Doors = require("games.linden.vehicles.doors")
local Hinges = require("games.linden.vehicles.doors.hinges")
local Seating = require("games.linden.vehicles.seating")
local Access = {}

local function taken(car, seat)
    return car.riders and car.riders[seat] ~= nil
end

local function gap(car, entry, player)
    local x, z = Chassis.point(car, entry.x, entry.z)
    return math.sqrt((x - player.x)^2 + (z - player.z)^2)
end

-- With every front door bent, one of them has to give way. Otherwise nobody could ever get in again.
local function sealed(car)
    local other = Seating.across(car, 1)
    return not Doors.usable(car, Seating.door(car, 1).door)
        and (not other or not Doors.usable(car, Seating.door(car, other).door))
end

-- The entrance to the wheel from the side on which the player stands: the driver's own door, or the one opposite if the
-- seat in between is free. The second result tells whether that door jams.
function Access.wheel(car, player)
    local entry, other = Seating.door(car, 1), Seating.across(car, 1)
    if #Doors.of(car.spec) == 0 then return entry, false end
    local dx, dz = player.x - car.x, player.z - car.z
    local side = dx * math.cos(car.yaw) - dz * math.sin(car.yaw) < 0 and -1 or 1
    if side ~= entry.side then
        if not other or taken(car, other) then return nil, false end
        entry = Seating.door(car, other)
    end
    if Doors.usable(car, entry.door) or sealed(car) then return entry, false end
    return nil, true
end

-- The free seat behind the closest door that opens, for everybody who does not take the wheel.
function Access.nearest(car, player)
    local best, distance, jams = nil, 1.7, false
    for seat = 2, #Seating.of(car.spec) do
        local entry = Seating.door(car, seat)
        local d = not taken(car, seat) and gap(car, entry, player) or math.huge
        if d < distance then
            if Doors.usable(car, entry.door) then best, distance = seat, d else jams = true end
        end
    end
    return best, best and distance^2 or math.huge, not best and jams
end

-- All ways out of a seat, the best one first: the own door, the one opposite over a free seat, then a kick against a
-- door that jams.
function Access.ways(car, seat)
    local own, other = Seating.door(car, seat), Seating.across(car, seat)
    local ways = {own}
    if other and not taken(car, other) then
        ways[2] = setmetatable({crossed = true}, {__index = Seating.door(car, other)})
        if not Doors.usable(car, own.door) and Doors.usable(car, ways[2].door) then ways[1], ways[2] = ways[2], own end
    end
    return ways
end

-- Open the door of an entrance, or take a jammed one off its hinges.
local function open(fleet, car, id, before)
    if not id then return end
    if Doors.read(car, id) == Doors.jammed then return Doors.write(car, id, Doors.gone) end
    Hinges.swing(fleet, car, id, Boarding.timing(before))
end

-- Somebody leaves a seat. The door waits until they have slid over or walked through the bus.
function Access.unlock(fleet, car, seat, way)
    local place = Seating.place(car, seat)
    local before = way.crossed and Boarding.cross
        or Boarding.hall(way, place) and Boarding.inside(way, place) - 0.4 or 0
    open(fleet, car, way.door, before)
end

function Access.enter(fleet, car, player, entry)
    open(fleet, car, entry.door, Boarding.walk(gap(car, entry, player)))
end

return Access
