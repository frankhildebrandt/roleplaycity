local Chassis = require("games.linden.vehicles.chassis")
local Doors = require("games.linden.vehicles.doors")
local models = require("games.linden.vehicles.catalog")
local Ward = require("games.linden.vehicles.transit.ambulance.ward")
local Seating = {}

-- Every seat names the floor point below the hips, like seatX, seatY and seatZ of a model, and how the legs lie:
-- "stretched" in front of the dashboard, "bent" on a rear bench, "upright" on a chair. The first seat drives.
-- A seat behind a door of the other side names that side, and the aisle on the way to it.
local function seat(x, y, z, legs)
    return {x = x, y = y, z = z, legs = legs}
end

local function front(spec)
    local seats = {seat(spec.seatX, spec.seatY, spec.seatZ, "stretched")}
    if not spec.cycle then seats[2] = seat(-spec.seatX, spec.seatY, spec.seatZ, "stretched") end
    return seats
end

local function bench(seats, y, z, places)
    for _, x in ipairs(places) do seats[#seats+1] = seat(x, y, z, "bent") end
    return seats
end

-- The bench of the big cars stands right before the rear wheels.
local function lounge(spec)
    return bench(front(spec), spec.seatY + 0.033, spec.axle - spec.arch - 0.27, {0.41, -0.41})
end

-- The saloon of the bus: four rows in its low part, then three and a last row on the raised floor.
local function saloon(spec)
    local seats = {seat(spec.seatX, spec.seatY, spec.seatZ, "stretched")}
    local function add(x, y, z) seats[#seats+1] = seat(x, y - 0.015, z + 0.035, "upright") end
    for i = 0, 3 do
        local z = -1.12 + i*0.777
        if i < 2 then add(0.857, 0.399, z) end
        add(-0.864, 0.399, z)
        add(-0.428, 0.399, z)
    end
    for i = 0, 2 do
        for side = 1, -1, -2 do add(side*0.826, 0.945, 2.179 + i*0.734) end
    end
    for side = 1, -1, -2 do add(side*0.277, 0.945, 3.647) end
    return seats
end

local rows = {
    [1] = function(spec) return bench(front(spec), 0.01, 0.86, {0.38, -0.38}) end,
    [2] = function(spec) return bench(front(spec), spec.seatY + 0.033, 0.564, {0.41, -0.41}) end,
    [3] = lounge, [4] = lounge,
    [5] = function(spec) return bench(front(spec), spec.seatY + 0.017, 0.758, {0.455, -0.455, 0}) end,
    [7] = function(spec)
        local seats = bench(front(spec), spec.seatY, 0.32, {0.43, -0.43})
        return bench(seats, spec.seatY + 0.017, 1.268, {0.455, -0.455, 0})
    end,
    [9] = saloon,
    -- The attendants of an ambulance sit beside the stretcher and use the sliding door on the right.
    [17] = function(spec)
        local seats = front(spec)
        for _, z in ipairs(Ward.seats) do
            local place = seat(Ward.seatX, spec.floorY - 0.015, z + 0.035, "upright")
            place.side, place.aisle = 1, -0.3
            seats[#seats+1] = place
        end
        return seats
    end,
}
local seats, entries, neighbours = {}, {}, {}

-- Everybody uses the door beside the seat. The bus has doors on the right only, so its people take the nearer one.
-- Behind a wide door or on a cycle one stands next to the seat.
local function entry(spec, place, shared)
    local side = place.side or (shared or place.x > 0) and 1 or -1
    local id = Doors.beside(spec, side, place.z)
    local door, z = Doors.of(spec)[id], place.z
    if shared then z = id > 2 and 0.89 or -3.3
    elseif door then z = math.max(door.front + 0.3, math.min(door.rear - 0.15, z)) end
    return {side = side, x = side * spec.halfWidth, z = z, door = id}
end

-- The seat in the same row at the other side of the car, over which one gets to the door there.
local function across(places, seat)
    local own, best = places[seat], nil
    for i, other in ipairs(places) do
        if other.legs ~= "upright" and other.z == own.z and other.x * own.x < 0
            and (not best or math.abs(other.x) > math.abs(places[best].x)) then best = i end
    end
    return best
end

for kind, spec in ipairs(models) do
    seats[spec], entries[spec] = (rows[kind] or front)(spec), {}
    neighbours[spec] = {}
    for i, place in ipairs(seats[spec]) do
        entries[spec][i], neighbours[spec][i] = entry(spec, place, kind == 9), across(seats[spec], i)
    end
end

-- All seats of a model.
function Seating.of(spec)
    return seats[spec or Chassis]
end

-- One seat of a car, or nothing if it does not have that many.
function Seating.place(car, seat)
    return Seating.of(car.spec)[seat or 1]
end

-- The door of a seat: its number, the side of the car, and the place in its frame.
function Seating.door(car, seat)
    return entries[car.spec][seat]
end

-- The seat beside this one, if there is one at the other side.
function Seating.across(car, seat)
    return neighbours[car.spec][seat]
end

return Seating
