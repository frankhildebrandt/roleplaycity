local Joint = require("games.linden.vehicles.coachwork.joint")
-- Everything that lies on top: the rounded edge all around, the bonnet with both wings and the cowl.
local Deck = {}

-- Columns of the nose or the tail from the middle out to a joint, like those of the flank.
local function middle(body, sign, x, pieces)
    local list, columns = {}, {}
    for i = 0, pieces-1 do list[i+1] = {(x - Joint.edge)*i/pieces, sink = 0} end
    Joint.insert(list, x, body.near, function(at, sink) return {at, sink = sink} end)
    for i, p in ipairs(list) do
        local u = body.hull:across(sign, p[1])
        columns[i] = {high = u, edge = u, sink = p.sink, x = p[1]}
    end
    return columns
end

local function edge(body, columns, front)
    local rows, pieces, near = {}, body:steps(3, 1), body.near
    for i, column in ipairs(columns) do
        if front and near and i > #columns - #Joint.full + 1 then break end
        rows[i] = {}
        for k = 0, pieces do
            local t = k/pieces
            rows[i][k+1] = {column.high + (column.edge-column.high)*t, t, sink = column.sink}
        end
        if front and near then
            for k, step in ipairs({{0,Joint.floor}, {0.05,Joint.floor}, {0.07,0.001}}) do
                table.insert(rows[i], k+1, {column.high, step[1], sink = step[2]})
            end
        end
    end
    body:skin("crown", rows, body.paint)
end

-- The tailgate goes on over the edge, so its joint does too.
local function tail(body)
    local gate = body.shape.gate
    local columns = middle(body, 1, gate.side[#gate.side][2], body:steps(5, 2))
    local from = columns[#columns].x
    for i = 1, 2 do
        local u = body.hull:across(1, from + (body.hull.flat-from)*i/2)
        columns[#columns+1] = {high = u, edge = u, sink = 0, x = 1}
    end
    local result = {}
    for i = #columns, 1, -1 do result[#result+1] = columns[i] end
    return result
end

local function bonnet(body, columns)
    local s, hull, rows = body.shape.bonnet, body.hull, {}
    for i, column in ipairs(columns) do
        local _, start = hull:rim(column.edge)
        local finish = {column.x * s.side/s.front, s.rear}
        local row, pieces = {}, body:steps(6, 2)
        for k = 0, pieces do
            local t = k/pieces
            row[k+1] = {start[1] + (finish[1]-start[1])*t, start[3] + (finish[2]-start[3])*t, sink = column.sink}
        end
        if body.near then
            local x = finish[1]
            row[#row] = {x, s.rear - Joint.edge, sink = column.sink}
            for _, step in ipairs(Joint.full) do
                row[#row+1] = {x, s.rear + step[1], sink = math.max(step[2], column.sink)}
            end
        end
        rows[i] = row
    end
    body:skin("deck", rows, body.paint)
end

-- The wing keeps the columns of the flank up to the joint of the bonnet.
local function wing(body, columns, gap)
    local s, hull, rows = body.shape.bonnet, body.hull, {}
    for _, column in ipairs(columns) do
        if column.edge <= s.rear + 1e-6 and column.sink == 0 then
            local _, rim = hull:rim(column.edge)
            local _, first = hull:rim(hull:across(-1, s.front))
            local t = math.max(0, (rim[3]-first[3]) / (s.rear-first[3]))
            local inner = s.front + (s.side-s.front)*t + gap
            rows[#rows+1] = {{math.min(rim[1], inner), rim[3]}, {(rim[1]+inner)/2, rim[3]}, {rim[1], rim[3]}}
        end
    end
    body:skin("deck", rows, body.paint, true)
end

-- The cowl fills the way from the bonnet to the foot of the windscreen.
local function cowl(body, gap)
    local s, hull, rows = body.shape.bonnet, body.hull, {}
    local _, rim = hull:rim(s.rear)
    local count = body:steps(8, 2)
    for i = 0, count do
        local foot = hull:foot(2*i/count)
        local x = rim[1] * foot[1]/hull:foot(2)[1]
        local start = hull:deck(x, s.rear + gap)
        rows[i+1] = {start, {(start[1]+foot[1])/2, (start[2]+foot[2])/2, (start[3]+foot[3])/2}, foot}
    end
    body:grid(rows, body.paint)
end

function Deck.build(body, flank)
    local front = middle(body, -1, body.shape.bonnet.front, body:steps(6, 2))
    edge(body, front, true)
    edge(body, flank)
    edge(body, tail(body))
    bonnet(body, front)
    wing(body, flank, body:steps(Joint.edge, 0))
    cowl(body, body:steps(Joint.edge, 0))
end

return Deck
