local Cabin = {}

-- A door lists the places reached through it, in boarding order. Seat 1 always owns the controls.
local function door(spec, side, z)
    local entrance = {side = side, z = z}
    spec.doors[#spec.doors+1] = entrance
    return entrance
end

local function place(spec, entrance, x, y, z, window)
    local index = #spec.seats+1
    spec.seats[index] = {x = x, y = y, z = z, door = entrance, window = window}
    entrance[#entrance+1] = index
    if window then spec.windows = window end
end

local function front(spec)
    spec.seats, spec.doors, spec.windows = {}, {}, 0
    local left = door(spec, -1, spec.seatZ)
    place(spec, left, spec.seatX, spec.seatY, spec.seatZ, not spec.cycle and 1 or nil)
    return left
end

-- The coupé shares its front doors. Both rear rows of the van use the sliding doors.
function Cabin.car(spec, layout)
    local left = front(spec)
    local right = door(spec, 1, spec.seatZ)
    if spec.cycle then
        right[1] = 1
        return
    end
    place(spec, right, -spec.seatX, spec.seatY, spec.seatZ, 2)
    if not spec.benchZ then return end
    if layout ~= "coupe" then
        local z = spec.middleZ or spec.benchZ-0.19
        left, right = door(spec, -1, z), door(spec, 1, z)
    end
    if spec.middleZ then
        place(spec, left, spec.seatX, spec.seatY, spec.middleZ, 3)
        place(spec, right, -spec.seatX, spec.seatY, spec.middleZ, 4)
    end
    local x = layout == "bench" and 0.455 or layout == "coupe" and 0.26 or 0.38
    place(spec, left, -x, spec.seatY, spec.benchZ, spec.windows+1)
    place(spec, right, x, spec.seatY, spec.benchZ, spec.windows+1)
    if layout == "bench" then
        place(spec, right, 0, spec.seatY, spec.benchZ)
        left[#left+1] = #spec.seats
    end
end

-- Either folding door reaches all 18 seats. Prefer a short walk along the aisle.
function Cabin.bus(spec)
    spec.saloon = true
    front(spec)
    local first, middle = door(spec, 1, -3.304), door(spec, 1, 0.894)
    for _, p in ipairs(require("games.linden.vehicles.transit.places")) do
        local exit = p.z < 0 and first or middle
        place(spec, exit, p.x, p.floor-0.028, p.z)
        local other = exit == first and middle or first
        other[#other+1] = #spec.seats
    end
    table.sort(middle, function(a, b)
        local da = math.abs(spec.seats[a].z-middle.z)
        local db = math.abs(spec.seats[b].z-middle.z)
        return da < db or da == db and a < b
    end)
end

return Cabin
