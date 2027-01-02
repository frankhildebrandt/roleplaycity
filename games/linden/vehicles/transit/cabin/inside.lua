local Cockpit = require("games.linden.vehicles.coachwork.cockpit")
local Seats = require("games.linden.vehicles.coachwork.seats")
local cloth, dark, mat = 0x39454b, 0x12181b, 0x232a2d

-- The lining of the sides from the floor up to the windows. What lies on a door goes with it.
local function walls(body)
    local s, hull, rows, count = body.shape, body.hull, {}, body:steps(8, 2)
    for i = 0, count do
        local function at(y)
            local from = hull:shoulder(-1, y)
            return hull:at("wall", from + (s.back-from)*i/count, y, 0.045)
        end
        rows[i+1] = {at(s.floor), at((s.floor+s.door.belt)/2), at(s.door.belt+0.02)}
    end
    body:grid(rows, cloth, true)
end

-- The wall before the feet and the one behind the seats, which closes the cab against the box.
local function ends(body)
    local s, hull, rows, count = body.shape, body.hull, {}, body:steps(6, 2)
    local _, _, side = hull:corner(-1)
    for i = 0, count do
        local function at(y) return hull:at("wall", hull:across(-1, side*i/count), y, 0.05) end
        rows[i+1] = {at(s.floor), at((s.floor+s.cowl)/2), at(s.cowl)}
    end
    body:grid(rows, dark, true)
    for _, face in ipairs({{s.back, body.paint, false}, {s.back-0.04, cloth, true}}) do
        local back = {}
        for i, y in ipairs(body.near and {s.low, s.plastic, s.door.sill, s.door.belt, (s.door.belt+s.roof.top)/2, s.roof.top} or {s.low, s.door.belt, s.roof.top}) do
            local x = s.width - hull.flank(y)
            back[i] = {{0,y,face[1]}, {x,y,face[1]}}
        end
        body:grid(back, face[2], face[3])
    end
end

local function floor(body)
    local s, g = body.shape, body.g
    local from = s.nose[1][2] + 0.12
    g:box(0, s.floor-0.03, (from+s.back)/2, 2*s.width-0.14, 0.05, s.back-from, dark)
    if body.near then g:box(0, s.floor, (from+s.back)/2, 2*s.width-0.2, 0.012, s.back-from-0.1, mat) end
    g:box(0, s.low+0.05, (from+s.back)/2, 1.2, 0.08, s.back-from, dark)
end

-- Pedals below the wheel, and a visor for each of both seats.
local function details(body)
    local s, spec, g = body.shape, body.spec, body.g
    for i, x in ipairs({0.1, -0.02, -0.16}) do
        g:box(spec.seatX+x, s.floor+0.12, spec.seatZ-0.72, i == 1 and 0.05 or 0.08, 0.1, 0.014, 0x2c3438, 0, 0.5)
    end
    local y = s.windscreen.high - 0.02
    local z = body.hull:at("wall", body.hull:across(-1, 0.5), y, 0.07)[3]
    for side = -1, 1, 2 do g:box(side*0.52, y, z+0.05, 0.56, 0.02, 0.14, 0x5d625f, 0, 0.25) end
end

return function(body)
    walls(body)
    ends(body)
    floor(body)
    Cockpit.panel(body)
    Seats.build(body)
    if body.near then details(body) end
end
