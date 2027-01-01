-- The painted bays of a parking site. Every row has a frame of its own with the aisle towards -Z, which the markings draw
-- in and which tells where a car stands.
local Sites = require("games.linden.klint.parking.sites")
local Bays = {}

local function row(level, turn, centre, z, count, width, nearest, accessible)
    return {level = level, turn = turn, centre = centre, z = z, count = count, width = width, nearest = nearest,
            accessible = accessible}
end

-- The nearest space to the entrance or the lift sees the most arrivals.
function Bays.rows(p)
    if not p.floors then
        return {row(0, -90, 0, 6.16, p.pairs, 3.04, p.pairs, true), row(0, 90, 0, 6.16, p.pairs, 3.04, 1, true)}
    end
    local rows = {
        row(0, 180, 0, 5.87, 8, 2.65, 4.5),
        row(0, 0, -6.92, 5.87, 2, 3.32, 2, true), row(0, 0, 6.92, 5.87, 2, 3.32, 1, true),
    }
    for level = 1, p.floors-1 do
        rows[#rows+1] = row(level, 180, 0, 5.87, 7, 2.83, 1)
        rows[#rows+1] = row(level, 0, 0, 5.87, 7, 2.83, 7)
    end
    return rows
end

-- World positions of a row in the frame of a site. A car at the yaw of its bay points to the aisle.
function Bays.place(site, r, list)
    local turn = math.rad(r.turn)
    local c, s = math.cos(turn), math.sin(turn)
    for i = 1, r.count do
        local u = r.centre+(i-(r.count+1)/2)*r.width
        local x, z = Sites.point(site, u*c+r.z*s, r.z*c-u*s)
        list[#list+1] = {x = x, z = z, yaw = site.yaw+turn, width = r.width, level = r.level}
    end
    return list
end

function Bays.of(site)
    local list = {}
    for _, r in ipairs(Bays.rows(site)) do Bays.place(site, r, list) end
    return list
end

return Bays
