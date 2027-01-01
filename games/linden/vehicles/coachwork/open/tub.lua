local Inside = require("games.linden.vehicles.coachwork.inside")
-- The open cabin: its lining up to the padded edge of the metal, the wall behind the seats and the box for the top.
local Tub = {}

-- A place on the lining, counted around the cabin like the foot of its windows from 2 at the windscreen to 5 in the
-- middle behind the seats.
local function inner(body, v)
    local s, hull = body.shape, body.hull
    local from, window = s.cabin.cowl + s.cabin.post, s.boot.window
    local back = window[2] - 0.045
    if v <= 3 then return s.lining, from + (hull.heel-from)*(v-2) end
    if v >= 4 then return (5-v)*window[1], back end
    local a = (v-3) * math.pi/2
    return window[1] + (s.lining-window[1])*math.cos(a), hull.heel + (back-hull.heel)*math.sin(a)
end

-- Behind the seats the wall passes over the wells of the rear wheels and reaches the floor between them.
local function lining(body)
    local s, hull, rows, pieces = body.shape, body.hull, {}, body.near and {18,6,6} or {2,1,1}
    local floor, colors = Inside.ground(body.spec), Inside.colors(body)
    local function add(v, between)
        local x, z = inner(body, v)
        local edge = hull:foot(v)
        local low = between and floor + 0.026 or Inside.skirting(hull, z, 0.06, floor)
        rows[#rows+1] = Inside.row(body, x, z, low, edge[2] - 0.022, edge)
    end
    for i = 0, pieces[1] do add(2 + i/pieces[1]) end
    for i = 1, pieces[2] do add(3 + i/pieces[2]) end
    local share = s.arch.rear / s.boot.window[1]
    add(5 - share)
    for i = 0, pieces[3] do add(5 - share*(1 - i/pieces[3]), true) end
    body:grid(rows, function(_, k) return colors[k] end, true)
end

-- The top folds into a dark box in front of the boot. It stays clear of the rear wheels.
local function box(body)
    local s, hull, rows = body.shape, body.hull, {}
    local window, step, x = s.boot.window, hull.hub + s.arch.radius + 0.03, s.arch.rear - 0.02
    local floor = Inside.ground(body.spec) + 0.2
    for i, p in ipairs({window, {s.boot.side, s.boot.front}}) do
        rows[i] = {{p[1], hull:deck(p[1], p[2])[2] - 0.03, p[2]}, {x, step, p[2]}, {x, floor, p[2]}, {0, floor, p[2]}}
    end
    body:grid(rows, Inside.dark, true)
    for i, row in ipairs(rows) do
        local top = {0, row[1][2], row[1][3]}
        body:fill({row[1], row[2], row[3], row[4], top, row[1]}, Inside.dark, i == 1)
    end
end

function Tub.build(body)
    lining(body)
    box(body)
    Inside.floor(body)
end

return Tub
