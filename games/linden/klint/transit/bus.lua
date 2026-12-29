local destinations = require("games.linden.klint.airport.destinations")
local buses, displays = {}, {}
local function service(line, name)
    return {number = ("%02d"):format(line), name = name, paint = 0x193342, accent = 0xe9dfc6}
end
for n, name in ipairs(destinations) do displays[n] = service(n, name) end

-- Append in network order. A return run can override the line's usual destination.
local function park(x, z, yaw, line, destination)
    buses[#buses+1] = {
        x = x, z = z, yaw = yaw, kind = 9, marked = true,
        display = destination and service(line, destination) or assert(displays[line]),
    }
end

-- Ironhook Field. Keep the centre aisle clear for manoeuvring.
park(74, 13031.94, -90, 3)
park(94, 13031.94, -90, 5)
park(94, 13024.06, 90, 6)

-- Klint Central. The doors on the right face the island platform.
park(253.6, 12024, 180, 3)
park(242.4, 12024, 0, 6)
park(269.6, 12024, 180, 1)
park(258.4, 12024, 0, 4)
park(285.6, 12024, 180, 2)

-- Eastbank Depot. Face the aisle and leave the cross passage open.
park(1059, 12096, 90, 4, "Ironhook Field")
park(1059, 12105.4, 90, 1)
park(1059, 12110.1, 90, 3)
park(1059, 12132.2, 90, 5)
park(1059, 12141.6, 90, 4)
park(1008, 12114, -90, 4)
park(1006, 12138, -90, 6)

return buses
