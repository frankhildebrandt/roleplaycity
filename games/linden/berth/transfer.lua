-- What Berth takes for bringing a parked car to another car park, and how long its driver needs. Money is in cents.
local Transfer = {fee = {base = 1500, kilometre = 500, ferry = 3000, step = 500}}
local fee = Transfer.fee
local minutes = {base = 2, kilometre = 0.5, ferry = 3}

-- Klint lies far to the south of Lindenholm.
function Transfer.island(place)
    return place.z > 10000 and "Klint" or "Lindenholm"
end

-- The fee and the whole minutes between two places that keep cars.
function Transfer.quote(from, to)
    local kilometres = math.sqrt((from.x - to.x)^2 + (from.z - to.z)^2) / 1000
    local ferry = Transfer.island(from) ~= Transfer.island(to) and 1 or 0
    local cents = fee.base + fee.kilometre * kilometres + fee.ferry * ferry
    return math.ceil(cents / fee.step) * fee.step,
        math.ceil(minutes.base + minutes.kilometre * kilometres + minutes.ferry * ferry)
end

return Transfer
