local Joint = require("games.linden.vehicles.coachwork.joint")
local Bed = require("games.linden.vehicles.coachwork.bed")
local Ends = require("games.linden.vehicles.coachwork.ends")
local boot = require("games.linden.vehicles.coachwork.boot")
local lid = require("games.linden.vehicles.coachwork.lid")
-- Everything that lies on top: the rounded edge all around, the bonnet with both wings, the cowl and the
-- boot or the bed.
local Deck = {}

-- Part a "plain" bonnet from the wings with a joint that takes the place of the nearest column. The rounded edge draws
-- its columns together, so they start further apart.
local function part(list, joint)
    local best = 1
    for i, p in ipairs(list) do
        if math.abs(p[1]-joint) < math.abs(list[best][1]-joint) then best = i end
    end
    table.remove(list, best)
    for i, step in ipairs(Joint.full) do table.insert(list, best+i-1, {joint + 1.5*step[1], sink = step[2]}) end
end

-- Columns of the nose or the tail from the middle out to a joint, like those of the flank.
local function middle(body, sign, x, pieces)
    local list, columns, plain = {}, {}, sign < 0 and body.shape.bonnet.plain
    local last = plain and x or x - Joint.edge
    for i = 0, pieces-1 do list[i+1] = {last*i/pieces, sink = 0} end
    Joint.insert(list, x, body.near and not plain, function(at, sink) return {at, sink = sink} end)
    if plain and body.near and body.shape.bonnet.joint then part(list, body.shape.bonnet.joint) end
    for i, p in ipairs(list) do
        local u = body.hull:across(sign, p[1])
        columns[i] = {high = u, edge = u, sink = p.sink, x = p[1]}
    end
    return columns
end

-- A "plain" bonnet reaches to the nose as one shell. Only a joint before the cabin ends it, or also one towards the
-- wings and the nose.
local function edge(body, columns, front, far)
    local s = body.shape.bonnet
    local rows, pieces, near = {}, body:fine(3, far or 1), body.near and not (front and s.plain and not s.joint)
    local narrow = math.min(1, 0.06 / body.hull.ledge(body.shape.front))
    for i, column in ipairs(columns) do
        if front and near and not s.plain and i > #columns - #Joint.full + 1 then break end
        rows[i] = {}
        for k = 0, pieces do
            local t = k/pieces
            rows[i][k+1] = {column.high + (column.edge-column.high)*t, t, sink = column.sink}
        end
        if front and near then
            local outside = s.plain and column.x > s.joint + Joint.edge
            for k, step in ipairs({{0,Joint.floor}, {0.05*narrow,Joint.floor}, {0.18*narrow,0}}) do
                table.insert(rows[i], k+1, {column.high, step[1], sink = outside and 0 or math.max(step[2], s.plain and column.sink or 0)})
            end
        end
    end
    body:skin("crown", rows, body.paint)
end

-- The tailgate or the lid of the boot goes on over the edge, so its joint does too. The list leads on from the flank.
local function tail(body)
    local gate = body.shape.gate
    local columns = middle(body, 1, gate.side[#gate.side][2], body:steps(5, 2))
    local from, count = columns[#columns].x, body:steps(4, 2)
    for i = 1, count do
        local x = from + (body.hull.reach-from)*i/count
        local u = body.hull:across(1, x)
        columns[#columns+1] = {high = u, edge = u, sink = 0, x = x}
    end
    local result = {}
    for i = #columns, 1, -1 do result[#result+1] = columns[i] end
    return result
end

-- The corners of the wing along the bonnet as shares of its length.
local function shares(body, columns)
    local s, hull, list = body.shape.bonnet, body.hull, {0}
    local _, first = hull:rim(hull:across(-1, s.front))
    for _, column in ipairs(columns) do
        local t = (select(2, hull:rim(column.edge))[3]-first[3]) / (s.rear-first[3])
        if t > list[#list] + 1e-6 and t < 0.98 and column.sink == 0 then list[#list+1] = t end
    end
    list[#list+1] = 1
    return list
end

-- The wing keeps the columns of the flank up to the joint of the bonnet.
local function wing(body, columns, gap)
    local s, hull, rows = body.shape.bonnet, body.hull, {}
    for _, column in ipairs(columns) do
        if column.edge <= s.rear + 1e-6 and column.sink == 0 then
            local _, rim = hull:rim(column.edge)
            local _, first = hull:rim(hull:across(-1, s.front))
            local t = math.max(0, (rim[3]-first[3]) / (s.rear-first[3]))
            local inner = first[1] + (s.side-first[1])*t + gap
            rows[#rows+1] = {{math.min(rim[1], inner), rim[3]}, {rim[1], rim[3]}}
            if body.near then table.insert(rows[#rows], 2, {(rim[1]+inner)/2, rim[3]}) end
        end
    end
    body:skin("deck", rows, body.paint, true)
end

-- The cowl fills the way from the bonnet to the foot of the windscreen. One in its own colour shares the corners of this
-- foot and covers the far side of the joint at the bonnet.
local function cowl(body, gap)
    local s, hull, rows = body.shape.bonnet, body.hull, {}
    local _, rim = hull:rim(s.rear)
    local own, places = body.shape.cowl, Ends.spread(0, 2, body:steps(8, 2))
    if body.brim then
        places = Ends.spread(0, 1, 5)
        for i = 1, body.bends do places[#places+1] = 1 + (hull:locate(body.shape.doors[1].pane[1], body.shape.belt)-1)*i/body.bends end
    end
    for i, v in ipairs(places) do
        local foot = hull:foot(v)
        local x = rim[1] * foot[1]/hull:foot(2)[1]
        local start = hull:deck(x, s.rear + gap)
        rows[i] = {start, foot}
        if own and body.near then rows[i] = {{x, start[2] - 0.012, s.rear}, {x, start[2] + 0.002, s.rear}, foot} end
    end
    body:grid(rows, body.shape.cowl or body.shape.canopy or body.paint)
end

-- A slim dark line along the edge of a "plain" bonnet. It begins at this share of the rounded edge, such as above a
-- lamp, and runs to the cabin over the corners that the bonnet shares with the wing.
local function line(body, columns, from)
    local s, hull, half = body.shape.bonnet, body.hull, 0.0035
    local u, path, over = hull:across(-1, s.front), {}, {}
    local _, start = hull:rim(u)
    for i = 0, 3 do over[i+1] = {u, from + (1-from)*i/3} end
    for i, t in ipairs(shares(body, columns)) do
        path[i] = {start[1] + (s.side-start[1])*t, start[3] + (s.rear-start[3])*t}
    end
    Joint.ribbon(body, "crown", over, {half, 0})
    Joint.ribbon(body, "deck", path, {-half, 0})
end

function Deck.build(body, flank)
    local front = middle(body, -1, body.shape.bonnet.front, body.shape.bonnet.plain and body:steps(10, body.shape.bonnet.fold and 4 or 3) or body:steps(6, 2))
    edge(body, front, true, body.stencil and 2)
    edge(body, flank, false, body.shape.dense and 2)
    local rear, s = tail(body), body.shape.bonnet
    edge(body, rear)
    lid(body, front, s.front, s.side, s.rear, body.brim and shares(body, flank))
    if body.shape.bed then Bed.build(body, flank, rear)
    elseif body.shape.boot then boot(body, flank, rear) end
    wing(body, flank, s.plain and 0 or body:steps(Joint.edge, 0))
    cowl(body, body:steps(Joint.edge, 0))
    if s.line and body.near then line(body, flank, s.line) end
end

return Deck
