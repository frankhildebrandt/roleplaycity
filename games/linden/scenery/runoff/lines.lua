-- Pieces of kerb that share an end form one line, also around corners. Every point keeps its drain and lowered kerb.
local Lines = {}
local abs, floor, sqrt = math.abs, math.floor, math.sqrt
local flat = 0.01 -- metres by which a point may leave the line that replaces it

local function key(p)
    return floor(100 * p.x + 0.37) + 2^24 * floor(100 * p.z + 0.37)
end

-- Follow the pieces from end to end. A ring ends where it began.
local function link(pieces)
    local starts, led, used, lines = {}, {}, {}, {}
    for _, p in ipairs(pieces) do starts[key(p[1])] = p end
    for _, p in ipairs(pieces) do led[starts[key(p[#p])] or 0] = true end
    local function follow(piece)
        local line, p = {}, piece
        while p and not used[p] do
            used[p] = true
            for i = #line > 0 and 2 or 1, #p do line[#line + 1] = p[i] end
            p = starts[key(p[#p])]
        end
        line.closed = p == piece
        lines[#lines + 1] = line
    end
    for _, p in ipairs(pieces) do if not led[p] then follow(p) end end
    for _, p in ipairs(pieces) do if not used[p] then follow(p) end end
    return lines
end

-- Keep the points where the line turns, and the ends of lowered kerbs.
local function straighten(line)
    local kept, from = {line[1], closed = line.closed}, 1
    local function straight(to)
        local a, b = line[from], line[to]
        local dx, dz = b.x - a.x, b.z - a.z
        local length = sqrt(dx * dx + dz * dz)
        for i = from + 1, to - 1 do
            local p = line[i]
            if p.drain or p.low ~= a.low or abs((p.x - a.x) * dz - (p.z - a.z) * dx) > flat * length then return end
        end
        return true
    end
    for i = 3, #line do
        if not straight(i) then
            from = i - 1
            kept[#kept + 1] = line[from]
        end
    end
    kept[#kept + 1] = line[#line]
    return kept
end

-- Count the metres and point across the road beside the leg behind every point.
local function measure(line)
    local t, u, v = 0, 0, 0
    for i, p in ipairs(line) do
        local q, length = line[i + 1], 0
        if q then
            length = sqrt((q.x - p.x)^2 + (q.z - p.z)^2)
            u, v = (q.z - p.z) / length, (p.x - q.x) / length
        end
        line[i] = {x = p.x, y = p.y, z = p.z, t = t, u = u, v = v, width = p.width, drain = p.drain, low = p.low}
        t = t + length
    end
    if line.closed then line[#line].u, line[#line].v = line[1].u, line[1].v end
    line.length = t
    return line
end

-- A point on the straight between two others.
function Lines.between(a, b, t)
    local f = (t - a.t) / (b.t - a.t)
    return setmetatable({x = a.x + (b.x - a.x) * f, y = a.y + (b.y - a.y) * f, z = a.z + (b.z - a.z) * f, t = t,
                         drain = false}, {__index = a})
end

-- A ring starts at one of its drains.
function Lines.turn(line)
    local first
    for i, p in ipairs(line) do if p.drain then first = i break end end
    if not line.closed or not first then return line end
    local turned = {length = line.length}
    for i = first, #line do turned[#turned + 1] = line[i] end
    for i = first > 1 and 2 or #line + 1, first do
        local p = line[i]
        turned[#turned + 1] = setmetatable({t = p.t + line.length}, {__index = p})
    end
    return turned
end

-- Lines from pieces that are lists of points {x =, y =, z =, width =, drain =, low =}, with the road on their left. The
-- gutter lies y metres above the ground and carries a strip of water this wide. Low marks a lowered kerb.
function Lines.build(pieces)
    local lines = link(pieces)
    for i, line in ipairs(lines) do lines[i] = measure(straighten(line)) end
    return lines
end

return Lines
