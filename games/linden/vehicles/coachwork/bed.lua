local liner, cap, rib, steel = 0x2b3336, 0x1d2427, 0x3b4549, 0x8f9a9d
-- The open bed of a pick-up with its tailgate. It lies where other cars have the lid of their boot. "lift" is the
-- thickness of the cap on its walls.
local Bed = {lift = 0.012}

-- The round housing of a wheel: its radius, half its length on the floor and the angle at which it meets the floor.
local function arc(body)
    local r = body.shape.arch.radius + 0.03
    local from = math.asin((body.shape.bed.floor - body.hull.hub) / r)
    return r, r*math.cos(from), from
end

-- Places along the edge of the walls, from the gap behind the cab around the corner to the middle of the tailgate. Each
-- names its way around the plan and the place on the inner face of the wall.
local function edge(body, flank, tail)
    local s, hull, list = body.shape.bed, body.hull, {}
    local function add(u)
        local _, rim = hull:rim(u)
        list[#list+1] = {u, math.min(s.side, rim[1]), math.min(s.rear, rim[3]), rim[2]}
    end
    add(s.front)
    for _, column in ipairs(flank) do
        if column.wheel ~= -hull.axle and column.edge > s.front + 0.01 then add(column.edge) end
    end
    for _, column in ipairs(tail) do add(column.edge) end
    return list
end

-- The walls carry a cap of plastic that saves the paint when something is lifted in. They stand on the floor and on the
-- housings of the wheels.
local function walls(body, list)
    local hull, s, rows, r = body.hull, body.shape.bed, {}, arc(body)
    for i, p in ipairs(list) do
        local u, x, z, y = unpack(p)
        local low = hull.hub + math.sqrt(math.max(0, r*r - (z-hull.axle)^2))
        rows[i] = {hull:at("crown", u, 0.5, 0.002), hull:at("crown", u, 0.62, -Bed.lift), {x, y+Bed.lift, z}, {x, math.max(s.floor, low), z}}
        if not body.near then table.remove(rows[i], 1) end
    end
    local last = body:steps(3, 2)
    body:grid(rows, function(_, k) return k == last and liner or cap end)
end

-- The roof of the cab leads down to a shelf that ends at the gap. Behind the gap stands the front wall of the bed.
local function front(body)
    local s, hull, rows, count = body.shape, body.hull, {}, body:steps(12, 4)
    local bed = s.bed
    local _, rim = hull:rim(s.boot.front)
    for i = 0, count do
        local foot = hull:foot(3 + 2*i/count)
        local x = rim[1] * foot[1]/hull:foot(3)[1]
        rows[i+1] = {foot, {x, rim[2], s.boot.front}}
    end
    body:grid(rows, body.paint, true)
    body:quad({0, rim[2]-0.02, s.boot.front}, {0, rim[2]-0.02, bed.front}, {rim[1], rim[2]-0.02, bed.front}, {rim[1], rim[2]-0.02, s.boot.front}, cap)
    body:quad({0, bed.floor, bed.front}, {bed.side, bed.floor, bed.front}, {bed.side, rim[2]+0.012, bed.front}, {0, rim[2]+0.012, bed.front}, liner)
    body.g:box(0, rim[2] - 0.012, bed.front - 0.012, 2*rim[1] - 0.06, 0.05, 0.03, cap)
end

-- Ribs along the floor keep the load dry. Beside the wheels it ends at their housings.
local function floor(body)
    local s, rows = body.shape.bed, {}
    local function add(x, y) rows[#rows+1] = {{x, s.floor + y, s.front}, {x, s.floor + y, s.rear}} end
    add(0, 0)
    for i = 1, body:steps(5, 0) do
        local x = s.wheel * (i-0.5)/5
        add(x - 0.032, 0)
        add(x - 0.026, 0.009)
        add(x + 0.026, 0.009)
        add(x + 0.032, 0)
    end
    add(s.wheel, 0)
    body:grid(rows, function(i) return i % 4 == 3 and rib or liner end)
    local _, half = arc(body)
    local function beside(from, to)
        body:quad({s.wheel, s.floor, from}, {s.wheel, s.floor, to}, {s.side, s.floor, to}, {s.side, s.floor, from}, liner)
    end
    beside(s.front, body.hull.axle - half)
    beside(body.hull.axle + half, s.rear)
end

-- The wheels reach up through the floor below a round housing.
local function housing(body)
    local s, hull, rows, face = body.shape.bed, body.hull, {}, {}
    local r, _, from = arc(body)
    local count = body:steps(14, 5)
    for i = 0, count do
        local a = from + (math.pi - 2*from)*i/count
        local y, z = hull.hub + r*math.sin(a), hull.axle - r*math.cos(a)
        rows[i+1] = {{s.side, y, z}, {s.wheel + 0.012, y, z}, {s.wheel, y - 0.012, z}}
        face[i+1] = rows[i+1][3]
    end
    body:grid(rows, liner)
    face[#face+1] = face[1]
    body:fill(face, liner)
end

-- Eyes for the straps, and the hinges on which the tailgate folds down.
local function iron(body)
    local s, g = body.shape.bed, body.g
    local y = body.hull:deck(0, s.rear)[2]
    for side = -1, 1, 2 do
        for _, z in ipairs({s.front + 0.14, s.rear - 0.16}) do
            g:box(side*(s.side-0.006), y-0.12, z, 0.012, 0.07, 0.1, cap)
            g:tube(side*(s.side-0.022),y-0.12,z-0.03, side*(s.side-0.022),y-0.12,z+0.03, 0.007,0.007,6,steel)
        end
        g:box(side*(body.shape.gate.side[1][2]-0.05), body.shape.gate.low-0.012, body.shape.rear+0.004, 0.09, 0.03, 0.026, cap)
    end
    local z = body.hull:at("wall", body.hull:across(1, 0), s.grip, 0)[3]
    g:box(0, s.grip, z, 0.24, 0.07, 0.016, cap)
    g:box(0, s.grip+0.01, z+0.014, 0.19, 0.026, 0.02, 0x3dd9dedd)
end

function Bed.build(body, flank, tail)
    walls(body, edge(body, flank, tail))
    front(body)
    floor(body)
    housing(body)
    if body.near then iron(body) end
end

return Bed
