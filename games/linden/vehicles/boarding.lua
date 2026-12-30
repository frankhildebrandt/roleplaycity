local Boarding = {open = 0.28, sit = 0.75, cross = 0.8, pace = 2.4}

-- How long somebody walks to the door before they get in.
function Boarding.walk(distance)
    return math.min(1.1, distance / Boarding.pace)
end

-- Whether one walks inside from the door to the seat instead of sitting down right behind the door.
function Boarding.hall(entry, place)
    return place.legs == "upright" or entry.side * place.x < -0.2
end

-- How long it takes from the door to the seat.
function Boarding.inside(entry, place)
    if not Boarding.hall(entry, place) then return Boarding.sit end
    return 0.9 + (math.abs(entry.z - place.z) + math.abs(entry.x)) / Boarding.pace
end

-- When the door opens and how long it stays open, for somebody who first walks up to it or slides over from the next
-- seat for this long.
function Boarding.timing(before)
    return math.max(0, before - Boarding.open), Boarding.open + Boarding.sit + 0.2
end

return Boarding
