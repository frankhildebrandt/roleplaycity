local rubber, lining = 0x171d20, 0x70706a
-- The roof with its rounded edge, the gutter below it and the lining inside.
local Top = {}

local function places(body)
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
    lid(body)
    headliner(body, list)
    if body.near then gutter(body) end
end

return Top
