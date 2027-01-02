local Ends = require("games.linden.vehicles.coachwork.ends")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Outline = require("games.linden.vehicles.coachwork.outline")
local Arch = require("games.linden.vehicles.transit.arch")
local Nose = require("games.linden.vehicles.transit.cabin.nose")
local black, liner, steel, chrome = 0x1a2023, 0x12181b, 0x8f9a9d, 0x3dd9dedd
local spread = Ends.spread
-- The side of a cab: the door above the wheel, its step in front of it and the wheel arch below. Places are Z and the
-- height.
local Side = {}

-- The front edge of the door, which leans back beside the window.
function Side.post(shape, y)
    local d = shape.door
    if y <= d.belt then
        local t = math.max(0, (y-d.sill) / (d.belt-d.sill))
        return d.front + (d.corner-d.front)*t
    end
    return d.corner + (d.head-d.corner) * (y-d.belt)/(d.top-d.belt)
end

local function joint(list, value)
    for _, step in ipairs(Joint.full) do list[#list+1] = {value + step[1], sink = step[2]} end
end

-- Between the corner of the nose and the door. Beside the door it ends in the joint, below it reaches a little behind
-- the next panel.
local function pillar(body)
    local s, hull, across = body.shape, body.hull, {{}, {}, {}, {}}
    local lines, all, dark = Nose.lines(body), {}, 0
    lines.screen = spread(s.cowl, s.roof.top, body:steps(12, 3))
    for _, name in ipairs({"bumper", "field", "lamp", "bonnet", "screen"}) do
        for i, y in ipairs(lines[name]) do if i > 1 or name == "bumper" then all[#all+1] = y end end
        dark = name == "bumper" and #all-1 or dark
    end
    for i, line in ipairs(all) do
        local y, sink = line, 0
        if type(line) == "table" then y, sink = line[1], line.sink end
        local post, beside = Side.post(s, y), y > s.door.sill
        local deep = beside and body.near and Joint.floor or 0.0005
        across[1][i], across[2][i] = {hull:shoulder(-1, y), y, sink = sink}, {post - Joint.edge, y, sink = sink}
        across[3][i] = {post - (beside and 0.003 or Joint.edge-0.002), y, sink = deep}
        across[4][i] = {beside and post or across[3][i][1], y, sink = deep}
    end
    body:skin("wall", across, function(_, k) return k <= dark and black or body.paint end)
end

-- The metal from the sill up to the belt, with the lower half of the door in it.
local function panel(body)
    local s, d, rows, lines = body.shape, body.shape.door, {}, {}
    local columns = {}
    if body.near then joint(columns, 0) else columns[1] = {0} end
    local count, first = body:steps(5, 1), #columns
    for i = 1, count-1 do columns[#columns+1] = {i/count, share = true} end
    for _, step in ipairs(body.near and Joint.full or {{0,0}}) do columns[#columns+1] = {1, share = true, offset = step[1], sink = step[2]} end
    local last = #columns
    columns[#columns+1] = {2, share = true}
    if body.near then joint(lines, d.sill) else lines[1] = {d.sill} end
    for i, y in ipairs(spread(d.sill + body:steps(Joint.edge, 0), d.belt, body:steps(4, 1))) do if i > 1 then lines[#lines+1] = {y} end end
    for i, c in ipairs(columns) do
        rows[i] = {}
        for k, line in ipairs(lines) do
            local y, z = line[1], nil
            local post = Side.post(s, y)
            if not c.share then z = post + c[1]
            elseif c[1] <= 1 then z = post + (d.rear-post)*c[1] + (c.offset or 0)
            else z = s.back end
            local door = i >= first - 1 and i <= last - 1
            rows[i][k] = {z, y, sink = math.max(c.sink or 0, door and line.sink or 0)}
        end
    end
    body:skin("wall", rows, body.paint)
end

-- The metal above the wheel and the short piece behind it.
local function fender(body)
    local s = body.shape
    local top = s.door.sill - body:steps(Joint.edge, 0)
    local from = -body.hull.axle + s.arch.radius
    Arch.fender(body, -1, top)
    body:skin("wall", {{{from,s.low}, {from,s.plastic}, {from,top}}, {{s.back,s.low}, {s.back,s.plastic}, {s.back,top}}},
        function(_, k) return k == 1 and black or body.paint end)
end

-- In front of the wheel a step lies in a dark recess. The plastic below it has a second foothold.
local function step(body)
    local s, d, hull = body.shape, body.shape.door, body.hull
    local from, to = Side.post(s, 0) - Joint.edge, -hull.axle - s.arch.radius
    local top = d.sill - body:steps(Joint.edge, 0)
    local function at(z) return hull:along(z) end
    Ends.plate(body, -1, {at(from), at(to)}, {s.low, s.plastic}, black)
    local a, b, c, e = from + 0.035, to - 0.075, s.plastic + 0.03, top - 0.045
    local hole = {corners = Ends.box(at(a), c, at(b), e), radius = 0.035}
    local opening = Ends.opening(body, -1, Ends.box(at(from), s.plastic, at(to), top), hole)
    local depth = s.step
    Ends.ring(body, -1, {opening(0, 0), opening(0.006, 0.006), opening(0.01, depth)}, black)
    Ends.patch(body, -1, Ends.box(at(a+0.01), c+0.01, at(b-0.01), e-0.01), depth, liner)
    if not body.near then return end
    local x = s.width - s.flank[1][2]
    for side = -1, 1, 2 do
        body.g:box(side*(x-depth/2-0.004), c+0.016, (a+b)/2, depth-0.02, 0.014, b-a-0.03, steel)
        for i = -2, 2 do body.g:box(side*(x-depth/2-0.004), c+0.025, (a+b)/2 + i*(b-a)/6.5, depth-0.05, 0.006, 0.022, liner) end
    end
    local y = (s.low+s.plastic)/2
    Ends.lens(body, -1, Ends.box(at(a+0.02), y-0.05, at(b-0.02), y+0.05), 0.001, liner)
    Ends.lens(body, -1, Ends.box(at(a+0.03), y-0.045, at(b-0.03), y-0.02), 0.012, steel)
end

-- A recessed grip with a bright handle, and the lock beside it.
local function handle(body)
    local z, y = unpack(body.shape.grip)
    body:block("wall", Ends.box(z-0.1, y-0.026, z+0.1, y+0.026), 0.014, 0.002, black)
    body:block("wall", Ends.box(z-0.09, y+0.002, z+0.075, y+0.021), 0.007, 0.016, chrome)
    local lock = Outline.circle(z+0.085, y-0.012, 0.008, 10)
    local points = {}
    for i, p in ipairs(lock) do points[i] = body.hull:at("wall", p[1], p[2], -0.004) end
    body:fill(points, steel)
end

function Side.build(body)
    pillar(body)
    panel(body)
    step(body)
    fender(body)
    Arch.lip(body, -1)
    Arch.well(body, -1)
    if body.near then handle(body) end
end

return Side
