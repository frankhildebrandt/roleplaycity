-- The plates of the private cars. They travel reliably and apart from the motion, since a car keeps its plate for as long
-- as it is on the road.
local Plates = {}
local most = 80                                       -- rows of at most twelve bytes stay below one datagram

local function packets(rows)
    local result = {}
    for first = 1, #rows, most do
        result[#result + 1] = "obj P" .. table.concat(rows, ",", first, math.min(#rows, first + most - 1))
    end
    return result
end

local function row(id, plate)
    return id .. "=" .. (plate or "")
end

-- What changed since the last time and, for somebody who joins, all plates. A number can pass from a private car to
-- another one between two looks, which takes the plate away again.
function Plates.diff(sender, joining)
    local list, known, changes, all = sender.fleet.list, sender.plates, {}, {}
    for id, car in pairs(list) do
        if car.plate ~= known[id] then known[id], changes[#changes + 1] = car.plate, row(id, car.plate) end
        if joining and car.plate then all[#all + 1] = row(id, car.plate) end
    end
    for id in pairs(known) do if not list[id] then known[id] = nil end end
    return packets(changes), packets(all)
end

function Plates.receive(receiver, data)
    local applied = false
    for id, plate in data:sub(6):gmatch("(%d+)=([%u%d %-]*)") do
        local car = receiver.cars[tonumber(id)]
        if car and car.temporary then car.plate, applied = plate ~= "" and plate or nil, true end
    end
    return applied
end

return Plates
