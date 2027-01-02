-- The rounded edge and the crowned top of an upright body. "roof" names the height of its edge, the radius over which
-- it turns level and how far the middle stands above that.
local Roof = {}
local quarter = math.pi/2

local function places(body)
    local list = {}
    for section, pieces in ipairs({body:steps(4, 1), body:steps(5, 2), body:steps(6, 1), body:steps(4, 1), body:steps(3, 1)}) do
        for i = 0, pieces-1 do list[#list+1] = section-1 + i/pieces end
    end
    list[#list+1] = 5
    return list
end

-- From the edge of the wall over the bend to a line along the middle of the roof.
local function row(body, v, drop)
    local s, hull = body.shape.roof, body.hull
    local result, bend, rest = {}, body:steps(5, 2), body:steps(4, 2)
    for i = 0, bend do
        local a = quarter*i/bend
        local p = hull:around(v, s.top, s.radius*(1-math.cos(a)))
        result[i+1] = {p[1], s.top + (s.rise or s.radius)*math.sin(a) - drop, p[3]}
    end
    local edge = result[#result]
    local first, last = hull:around(0, s.top, s.radius)[3], hull:around(5, s.top, s.radius)[3]
    local inner = math.min(0.4, (last-first)/3)
    local z = math.max(first + inner, math.min(last - inner, edge[3]))
    for i = 1, rest do
        local t = i/rest
        result[#result+1] = {edge[1]*(1-t), edge[2] + s.crown*(1 - (1-t)^2), edge[3] + (z-edge[3])*t}
    end
    return result
end

local function cover(body, drop, color, back)
    local rows = {}
    for i, v in ipairs(places(body)) do rows[i] = row(body, v, drop) end
    body:grid(rows, color, back)
end

-- The height of the top at the middle line.
function Roof.height(shape)
    return shape.roof.top + (shape.roof.rise or shape.roof.radius) + shape.roof.crown
end

function Roof.build(body, color)
    cover(body, 0, color or body.paint)
end

-- The same shape from below, for a roof that people sit under.
function Roof.lining(body, color)
    cover(body, 0.045, color, true)
end

return Roof
