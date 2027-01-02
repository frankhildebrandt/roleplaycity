-- "first" is the number of the first door of a garage that can be rented, and a row takes ten of them.
local Garages = {rows = {}, pitch = 4.2, depth = 6.5, first = 16190000}

-- Start at the centre of the first threshold. A space at the end shares the apron without a roof.
local function add(style, x, z, degrees, ...)
    local bays = {...}
    local yaw = math.rad(degrees)
    local half = (#bays-1)*Garages.pitch/2
    local roofed = #bays - (bays[#bays] == "space" and 1 or 0)
    Garages.rows[#Garages.rows+1] = {
        style = style, x = x, z = z, angle = degrees, bays = bays, roofed = roofed,
        cx = x + half*math.cos(yaw), cz = z - half*math.sin(yaw), half = half,
    }
    return Garages.rows[#Garages.rows]
end

-- The city rents the open boxes of this row. Contracts and parked cars name them by the id, so it never changes.
local function let(id, address, ...)
    local row = add(...)
    row.id, row.address, row.doors = id, address, {}
    for i, bay in ipairs(row.bays) do
        if bay == "open" then row.doors[i] = Garages.first + 10*#Garages.rows + i end
    end
end

-- Courtyard garages along the southern bends, and the back of the old customs row.
let("seilerstieg", "Garage Seilerstieg", "brick", -10, 161, 0, "open")
let("glutmoewe", "Garage an der Glutmöwe", "render", 63.8, 161, 0, "open")
let("kontorbogen", "Garagen Kontorbogen", "brick", 63, -224, 0, "shut", "open", "open", "space")
let("nordbogen", "Garage am Nordbogen", "render", -84, -225, 0, "open", "shut", "space")
let("stadtring", "Garagen Stadtring", "brick", -181, -21, -90, "open", "open", "shut", "space")

-- Short drives between the cottages, with a lowered kerb wherever the street has paving.
let("wattfein", "Garage am Wattfein", "timber", 216.8, 81.5, -90, "open")
let("zwillingshaus", "Garage am Zwillingshaus", "brick", 149, 118, 0, "open")
let("stadttor", "Garage am Stadttor", "render", -151, 117, 0, "open")
let("weststrasse", "Garage am Autohof", "brick", -178, 1, 0, "open", "space")
let("kornkoje", "Garage an der Kornkoje", "render", 76.5, 1, 0, "open")
let("ostring", "Garagen Ostring", "brick", 219, 180, -90, "shut", "open", "open", "space")
let("waschhof", "Garage am Waschhof", "render", 171.5, 72, 180, "open", "space")

-- Fishing village, shipyards and cottages on the approach to the baths.
let("fischerweg", "Garage Fischerweg", "timber", -3383.5, -710, 0, "open")
let("speicher", "Garage am Speicher 7", "brick", -3500, -690, 180, "open", "shut", "space")
let("werftstrasse", "Garage Werftstraße", "brick", 371, 3429, -90, "open", "shut")
let("hafenbecken", "Garage am Hafenbecken", "render", 479, 3500, 90, "open", "space")
let("faehrkai", "Garage am Fährkai", "brick", 409, 3360.5, 90, "open", "shut")
add("timber", 3040, -2099, 0, "open")
add("render", 2999, -2080, 180, "open")
add("timber", 3249, -2073, -90, "open")

-- Inland farms, the cape and the pass. Leave some driveways as grass between two wheel strips.
add("timber", -971, -6503, 90, "open")
add("render", -948, -6502, -90, "open")
add("render", 671, -1636.5, 90, "open")
add("brick", 691, -1640.5, -90, "open")
add("timber", 543.5, -1549, 0, "open")
add("brick", 859, 1474.5, 90, "open")
add("render", 881, 1525.5, -90, "open")
add("brick", 879, 1478, -90, "shut", "open")
add("timber", -1290, 1555.5, -90, "open")

-- Run before the kerbs are built. No terrain or layout dependencies belong in this pass.
function Garages.lower(roads)
    for _, row in ipairs(Garages.rows) do
        local horizontal = row.angle % 180 == 0
        local side = (row.angle == 0 or row.angle == 90) and -1 or 1
        local t, axis = row.cx, row.cz
        if not horizontal then t, axis = axis, t end
        for _, road in ipairs(roads) do
            local gap = side*(axis-road.axis)-road.radius
            if road.horizontal == horizontal and t >= road.a and t <= road.b and gap > 2 and gap < 12 then
                road.drives = road.drives or {}
                road.drives[#road.drives+1] = {side, t, row.half + Garages.pitch/2 - 0.04}
                row.kerb = gap
            end
        end
    end
end

return Garages
