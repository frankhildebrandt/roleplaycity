local Garages = {rows = {}, pitch = 4.2, depth = 6.5}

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
end

-- Courtyard garages along the southern bends, and the back of the old customs row.
add("brick", -10, 161, 0, "open")
add("render", 63.8, 161, 0, "open")
add("brick", 63, -224, 0, "shut", "open", "open", "space")
add("render", -84, -225, 0, "open", "shut", "space")
add("brick", -181, -21, -90, "open", "open", "shut", "space")

-- Short drives between the cottages, with a lowered kerb wherever the street has paving.
add("timber", 216.8, 81.5, -90, "open")
add("brick", 149, 118, 0, "open")
add("render", -151, 117, 0, "open")
add("brick", -178, 1, 0, "open", "space")
add("render", 76.5, 1, 0, "open")
add("brick", 219, 180, -90, "shut", "open", "open", "space")
add("render", 171.5, 72, 180, "open", "space")

-- Fishing village, shipyards and cottages on the approach to the baths.
add("timber", -3383.5, -710, 0, "open")
add("brick", -3500, -690, 180, "open", "shut", "space")
add("brick", 371, 3429, -90, "open", "shut")
add("render", 479, 3500, 90, "open", "space")
add("brick", 409, 3360.5, 90, "open", "shut")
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
