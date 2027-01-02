local rubber, lining = 0x171d20, 0x70706a
-- The roof with its rounded edge, the gutter below it and the lining inside.
local Top = {}

-- The corners that the cabin has left at the edge of the roof, in rising order.
local function shared(brim)
    local list = {}
    table.sort(brim)
    for _, v in ipairs(brim) do
        if #list == 0 or v - list[#list] > 1e-6 then list[#list+1] = v end
    end
    return list
end

local function places(body)
    if body.brim then return shared(body.brim) end
    local list = {}
    local function add(from, pieces)
        for i = 0, pieces-1 do list[#list+1] = from + i/pieces end
    end
    add(0, body:steps(5, 1))
    add(1, body:steps(3, 1))
    add(2, body:steps(9, 3))
    add(3, body:steps(3, 1))
    add(4, body:steps(5, 1))
    list[#list+1] = 5
    return list
end

local function brow(body, list)
    local rows, pieces = {}, body:steps(3, 1)
    for i, v in ipairs(list) do
        rows[i] = {}
        for k = 0, pieces do rows[i][k+1] = {v, k/pieces} end
    end
    body:skin("brow", rows, body.top)
end

-- The level part has square corners, so plain rows across the car meet the rounded edge everywhere.
local function lid(body)
    local across, along, hull = body:steps(4, 1), body:steps(8, 3), body.hull
    local rows, inner = {}, {}
    for i = 0, across do
        rows[i+1], inner[i+1] = {}, {}
        for k = 0, along do
            local edge = hull:lid(2 + k/along)
            local p = hull:roof(edge[1]*i/across, edge[3])
            rows[i+1][k+1], inner[i+1][k+1] = p, {p[1], p[2]-0.045, p[3]}
        end
    end
    body:grid(rows, body.top)
    body:grid(inner, lining, true)
end

-- The level part of a "sealed" body takes its corners from the rounded edge. Its front and its rear may have another
-- number of them, then the last ones meet in the corner.
local function fitted(body, list)
    local hull = body.hull
    local front, side, rear = {}, {hull:lid(2)}, {}
    for _, v in ipairs(list) do
        if v < 1 then front[#front+1] = hull:lid(v)
        elseif v > 2 and v < 3 then side[#side+1] = hull:lid(v)
        elseif v > 4 then table.insert(rear, 1, hull:lid(v)) end
    end
    side[#side+1] = hull:lid(3)
    front[#front+1], rear[#rear+1] = side[1], side[#side]
    local rows, inner, first, last = {}, {}, side[1][3], side[#side][3]
    for i = 1, math.max(#front, #rear) do
        local a, b = front[math.min(i, #front)], rear[math.min(i, #rear)]
        rows[i], inner[i] = {}, {}
        for k, edge in ipairs(side) do
            local p = hull:roof(a[1] + (b[1]-a[1]) * (edge[3]-first) / (last-first), edge[3])
            rows[i][k], inner[i][k] = p, {p[1], p[2]-0.045, p[3]}
        end
    end
    body:grid(rows, body.top)
    body:grid(inner, lining, true)
end

local function headliner(body, list)
    local rows = {}
    for i, v in ipairs(list) do
        local edge, _, nx, nz = body.hull:lid(v), body.hull:head(v)
        rows[i] = {body.hull:at("house", v, 0.96, 0.036), {edge[1], edge[2]-0.045, edge[3]},
                   {edge[1]-0.03*nx, edge[2]-0.044, edge[3]-0.03*nz}}
    end
    body:grid(rows, lining, true)
end

-- A narrow gutter hides the line between both colours on the side.
local function gutter(body)
    local rows, count = {}, 14
    for i = 0, count do
        local v = 1.35 + 2.4*i/count
        local p, nx, nz = body.hull:head(v)
        local out = 0.011 * math.min(1, 6*math.min(i, count-i)/count)
        local function at(reach, rise) return {p[1] + nx*reach, p[2] + rise, p[3] + nz*reach} end
        rows[i+1] = {at(-0.002,-0.006), at(out,-0.005), at(out+0.001,0.003), at(out*0.6,0.006), at(-0.006,0.004)}
    end
    body:grid(rows, function(_, k) return k == 1 and rubber or body.top end)
end

function Top.build(body)
    local list = places(body)
    brow(body, list)
    if body.brim then fitted(body, list) else lid(body) end
    headliner(body, list)
    if body.near and not body.shape.roof.flush then gutter(body) end
end

return Top
