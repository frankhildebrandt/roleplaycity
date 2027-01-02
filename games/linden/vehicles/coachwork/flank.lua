local Joint = require("games.linden.vehicles.coachwork.joint")
local Waist = require("games.linden.vehicles.coachwork.waist")
local liner, throat = 0x12181b, 0x0c1013
-- The side of the car from the corner of the nose to the corner of the tail. It is one skin of columns that rise from
-- the sill or the wheel arch to the belt. A column knows its lower end {u, y}, its upper end "high" and the depth of
-- the joint it lies in. One that does not run straight has a function "at" for its place at each height.
local Flank = {}

local function upright(shape, u, sink)
    return {low = {u, shape.low}, high = u, edge = u, sink = sink or 0}
end

-- A joint beside a door runs straight from the sill to the belt and may lean.
local function seam(shape, line, offset, sink)
    local lean = (line[2]-line[1]) / (shape.belt-shape.sill)
    local function at(y) return line[1] + lean*(y-shape.sill) + offset end
    return {low = {at(shape.low), shape.low}, high = at(shape.belt - 0.02), edge = at(shape.belt), sink = sink}
end

-- A column halfway between a corner and the nearest arch follows the swelling of the wing.
local function halfway(hull, sign, corner)
    local s = hull.shape
    return {low = {(corner + sign*(hull.axle + s.arch.radius)) / 2, s.low}, high = corner - sign*0.045, edge = corner - sign*0.045, sink = 0}
end

-- The rim of a wheel arch is round above the hub. Below it drops straight down, or away from the wheel where the
-- column above leans over it.
local function arch(list, hull, sign, from, to, pieces)
    local s = hull.shape
    local dip = math.asin((hull.hub - s.low) / s.arch.radius)
    for i = 0, pieces do
        local t = i/pieces
        local a = -dip + t*(math.pi + 2*dip)
        local z, share = -math.cos(math.max(0, math.min(math.pi, a))), (t + (1 - math.cos(math.pi*t))/2) / 2
        local high = from + (to-from)*share
        local foot, y = sign*hull.axle + s.arch.radius*z, hull.hub + s.arch.radius*math.sin(a)
        local side = z < 0 and -1 or 1
        local over = math.max(0, side*(foot-high)) * math.max(0, hull.hub-y)/(s.belt-y)
        list[#list+1] = {low = {foot + side*over, y},
                         high = high, edge = high, sink = 0, wheel = sign*hull.axle}
    end
end

-- Move the nearest column of a wing to a place where another panel begins.
local function snap(list, z)
    local best
    for _, column in ipairs(list) do
        if column.wheel and (not best or math.abs(column.high-z) < math.abs(best.high-z)) then best = column end
    end
    best.high, best.edge = z, z
end

-- The bed of a pick-up stands apart from the cab. Returns where its own wall begins.
local function gap(list, s, near, from)
    for _, z in ipairs({from, s.boot.heel}) do list[#list+1] = seam(s, {z, z}, 0, 0) end
    Joint.insert(list, s.boot.front, near, function(z, sink) return seam(s, {z, z}, 0, sink) end)
    return s.boot.front + 0.03
end

-- Two columns where a channel ends lie behind each other and follow its lip. Between them one looks into the dark.
local function cliff(list, hull)
    local low, top = hull.shape.low, hull:lip(hull.shape.belt)
    for _ = 1, 4 do top = hull:lip(hull.top(top)) end
    for _, step in ipairs({0, 1e-7}) do
        list[#list+1] = {low = {hull:lip(low) + step, low}, high = top + step, edge = top + step, sink = 0,
                         at = function(y) return hull:lip(y) + step end}
    end
    list[#list-1].cliff = true
end

-- The channel behind the door, in more pieces where it digs in.
local function mouth(body, list, from)
    local s, low, high = body.shape, body.hull:lip(body.shape.sill), body.hull:lip(body.shape.belt)
    local count = s.scoop.rise and body:steps(3, 1) or 1
    for i = 0, count-1 do
        list[#list+1] = seam(s, {from + (low-from)*i/count, from + (high-from)*i/count}, 0, 0)
    end
    for i = #list-count+1, #list do list[i].mouth = true end
    cliff(list, body.hull)
    return high + 0.02
end

function Flank.columns(body)
    local hull, s, near, list = body.hull, body.shape, body.near, {}
    Joint.insert(list, hull:across(-1, s.bonnet.front), near and not s.bonnet.plain, function(u, sink) return upright(s, u, sink) end)
    local first, pieces = list[#list].high, body:steps(5, 2)
    for i = 1, pieces do list[#list+1] = upright(s, first + (hull.fore-first)*i/pieces) end
    list[#list+1] = halfway(hull, -1, hull.fore)
    arch(list, hull, -1, hull.fore + 0.09, s.doors[1].front[2] - 0.03, body:steps(s.arch.near or 15, s.arch.far or 8))
    snap(list, s.bonnet.rear)
    snap(list, s.cabin.cowl + s.cabin.post)
    for i, door in ipairs(s.doors) do
        if i == 1 then
            Joint.insert(list, 0, near, function(x, sink) return seam(s, door.front, x, sink) end)
        end
        local count = body:fine(4, 2)
        for k = 1, count-1 do
            local t = k/count
            list[#list+1] = seam(s, {door.front[1] + (door.rear[1]-door.front[1])*t,
                                     door.front[2] + (door.rear[2]-door.front[2])*t}, 0, 0)
        end
        Joint.insert(list, 0, near, function(x, sink) return seam(s, door.rear, x, sink) end)
    end
    for _, column in ipairs(list) do
        column.door = not column.wheel and column.low[1] > s.doors[1].front[1] - 0.004
    end
    local from = s.doors[#s.doors].rear[2] + 0.03
    if s.bed then from = gap(list, s, near, from) end
    if s.scoop then from = mouth(body, list, from) end
    arch(list, hull, 1, from, hull.aft - 0.1, body:steps(s.arch.near or 15, s.arch.far or 8))
    if s.boot and not s.bed then
        snap(list, s.boot.heel)
        snap(list, s.boot.front - body:steps(Joint.edge, 0))
    end
    list[#list+1] = halfway(hull, 1, hull.aft)
    local last = hull:across(1, hull.reach)
    for i = 0, pieces do list[#list+1] = upright(s, hull.aft + (last-hull.aft)*i/pieces) end
    return list
end

-- The rows of all columns follow both edges of the channel, so those stay sharp. From afar its upper edge stands for
-- the crease as well. Where the nose is lower than the channel, one that "yields" moves its rows below the crease. A
-- "sparse" column lays some of its rows on others.
local function banks(body, z, fold, add, from, sparse)
    local hull, s = body.hull, body.shape
    local low, high = hull:banks(z)
    low, high = (low-s.low) / (fold-s.low), (high-s.low) / (fold-s.low)
    local squeeze = s.scoop.yields and math.min(1, 0.92/high) or 1
    low, high = low*squeeze, high*squeeze
    if body.near then add(sparse and low or (from+low)/2) end
    local bed, lip = s.scoop.bed, s.scoop.lip
    for _, v in ipairs(not body.near and {0, bed, 1} or sparse and {0, 0, bed, bed, 1-lip, 1-lip, 1}
        or {0, 0.3*bed, 0.6*bed, bed, 1-lip, 1-0.5*lip, 1}) do add(low + (high-low)*v, nil, v < 1) end
end

-- The heights at which a column crosses the joint below the doors, the crease and the top. Neighbours keep the same
-- heights as long as they can, those above a wheel move closer together. The last value marks the field above a height
-- as part of a channel. With "sparse" arches the rows of the joint end at the rim of a wheel, so the arch gets more pieces
-- for the same number of triangles. More rows end there where no mouth of a channel lies in front of the wheel.
function Flank.heights(body, column)
    local hull, s, near = body.hull, body.shape, body.near
    local z = select(2, hull:plan(column.high))
    local low, high, fold = column.low[2], hull.top(z), hull.crease(z)
    local rows, sparse = {{low}}, near and s.arch.sparse and column.wheel and low > s.sill
    local calm = sparse and (column.wheel < 0 or column.low[1] > column.wheel)
    local function add(share, sink, channel)
        rows[#rows+1] = {math.max(s.low + share*(fold-s.low), low + 0.5*share*(fold-low)), sink, channel}
    end
    local from = (s.sill-s.low) / (fold-s.low)
    if near then
        for _, step in ipairs(Joint.full) do
            if sparse then rows[#rows+1] = {low} else add(from + step[1]/(fold-s.low), column.door and step[2] or 0) end
        end
    end
    local last = 1 - 0.006/(fold-s.low)
    if s.scoop then banks(body, z, fold, add, from, calm)
    elseif s.waist then
        for _, below in ipairs(Waist.rows(s.waist, near, fold - s.sill - 0.03)) do add(1 - below/(fold-s.low)) end
    else
        local count = body:steps(3, 1)
        for i = 1, count-1 do add(from + (last-from)*i/count) end
    end
    if near or not s.scoop then add(last) end
    if near then rows[#rows+1] = {fold + 0.006} end
    local count = body:fine(2, 1)
    from = rows[#rows][1]
    for i = 1, count do rows[#rows+1] = {from + (high-from)*(calm and i == 1 and 0 or i/count)} end
    return rows, high
end

-- The joints of the doors as one sees them from afar, from the sill over the crease and the belt to the roof.
function Flank.lines(body)
    local s, hull, half = body.shape, body.hull, 0.008
    local function upright(z, x)
        local path = {}
        local places = {s.sill, hull.crease(z[2]), s.belt - 0.02}
        if s.scoop then
            local low, high = hull:banks(z[2])
            places = {s.sill, low, low + (high-low)*s.scoop.bed, high, unpack(places, 2)}
        end
        for i, y in ipairs(places) do
            path[i] = {z[1] + (z[2]-z[1])*(y-s.sill)/(s.belt-s.sill), y}
        end
        Joint.ribbon(body, "wall", path, {-half, 0})
        if s.soft then return end
        local foot, head = hull:locate(x[1], s.belt), hull:locate(x[2], s.lintel)
        Joint.ribbon(body, "house", {{foot, 0}, {head, 1}}, {-half/(hull.heel-s.cabin.cowl-s.cabin.post), 0})
    end
    for i, door in ipairs(s.doors) do
        local p = door.pane
        if i == 1 then upright(door.front, p) end
        upright(door.rear, p and {p[3], p[4]})
        Joint.ribbon(body, "wall", {{door.front[1], s.sill}, {door.rear[1], s.sill}}, {0, half})
    end
    if s.bed then Joint.ribbon(body, "wall", {{s.boot.front, s.low}, {s.boot.front, s.belt - 0.02}}, {-half, 0}) end
end

-- Fold the lower edge in: down below the sill, towards the hub at a wheel arch.
local function hem(body, column)
    local z, y = column.low[1], column.low[2]
    local u, v = 0, -1
    if column.wheel then
        u, v = (column.wheel-z) / body.shape.arch.radius, (body.hull.hub-y) / body.shape.arch.radius
    end
    local inner, outer = {z - 0.014*u, y - 0.014*v, sink = 0.03}, {z + 0.005*u, y + 0.005*v, sink = 0.004}
    if not body.near then return {inner, outer} end
    return {inner, {outer[1], outer[2], sink = 0.01}, outer}
end

-- Columns above a wheel leave its rim upright and lean later, so they never cross. Below cladding the folded edge is
-- dark as well. A channel with a "tone" of its own ends in a dark throat behind the door.
function Flank.build(body, columns)
    local rows, fold, scoop = {}, body.shape.cladding and body:steps(3, 2) or 0, body.shape.scoop
    for i, column in ipairs(columns) do
        local row = hem(body, column)
        local list, high = Flank.heights(body, column)
        local channel = scoop and scoop.tone and (column.mouth and throat or column.door and column.high > scoop.from and scoop.tone)
        for _, step in ipairs(list) do
            local t = (step[1]-column.low[2]) / (high-column.low[2])
            local way = column.wheel and (t + t*t)/2 or t
            row[#row+1] = {column.at and column.at(step[1]) or column.low[1] + (column.high-column.low[1])*way, step[1],
                           sink = math.max(column.sink, step[2] or 0), channel = step[3] and channel}
        end
        rows[i] = row
    end
    local foot = body.shape.rocker and 3 + body:steps(#Joint.full, 0) or fold
    local from = body.shape.rocker == "rear" and -body.hull.axle or -1/0
    body:skin("wall", rows, function(i, k)
        if columns[i].cliff then return Joint.color end
        if rows[i][k].channel then return rows[i][k].channel end
        return k < fold and liner or k < foot and columns[i].low[1] > from and body.plastic or body.paint
    end)
end

-- The wells behind the arches keep daylight and mud out. They begin at the folded rim, and one sees them from the
-- seats as well.
function Flank.wells(body, columns)
    local hull, s = body.hull, body.shape
    for sign = -1, 1, 2 do
        local depth = sign < 0 and s.arch.front or s.arch.rear
        local rows, rim = {}, {}
        for _, column in ipairs(columns) do
            if column.wheel == sign*hull.axle then
                local edge = hem(body, column)[1]
                local from = hull:at("wall", edge[1], edge[2], edge.sink)
                rim[#rim+1] = {depth, from[2], from[3]}
                rows[#rows+1] = {from, rim[#rim]}
            end
        end
        for _, back in ipairs(body.near and {true, false} or {true}) do
            body:grid(rows, liner, back)
            body:fill(rim, liner, back)
        end
    end
end

return Flank
