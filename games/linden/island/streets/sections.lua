local Plan = require("games.linden.island.streets.plan")
local Refuges = require("games.linden.island.streets.refuges")
local abs, min, max = math.abs, math.min, math.max
local Sections = {width = 2.38, full = 0.115, low = 0.015}
local width = Sections.width

-- End a kerb at each street mouth. The opposite side of a T remains continuous.
local function mouths(r, side)
    local gaps = {}
    for _, q in ipairs(Plan.roads) do
        if q.horizontal ~= r.horizontal and q.axis >= r.a and q.axis <= r.b
            and r.axis >= q.a and r.axis <= q.b
            and (side < 0 and r.axis > q.a or side > 0 and r.axis < q.b) then
            local reach = q.radius + width
            gaps[#gaps + 1] = {q.axis - reach, q.axis + reach}
        end
    end
    table.sort(gaps, function(a, b) return a[1] < b[1] end)
    return gaps
end

-- Convex corners meet a full-height kerb on both streets.
local function bend(r, t)
    for _, q in ipairs(Plan.roads) do
        if q.horizontal ~= r.horizontal and q.axis == t and (r.axis == q.a or r.axis == q.b)
            and q.radius == r.radius then return true end
    end
end

-- Tile centres are multiples of 48 m. Keep long pavers and kerbs in their owning cell.
function Sections.seams(a, b, split)
    for t = math.floor((a + 24) / 48) * 48 + 24, b - 0.0001, 48 do split(t) end
end

-- Cut at ramp crests and toes, terrain grid lines on hills and 48 m streaming boundaries.
local function straight(r, side, a, b, emit, pinch)
    if a >= b then return end
    local points, dips = {a, b}, {}
    local function split(t)
        if t > a and t < b then points[#points + 1] = t end
    end
    local function dip(t, half)
        if t + half + 1 < a or t - half - 1 > b then return end
        dips[#dips + 1] = {t, half}
        split(t - half - 1)
        split(t - half)
        split(t + half)
        split(t + half + 1)
    end
    local function endRamp(t, direction)
        if t == r.a or t == r.b then
            if not bend(r, t) then dip(t, 0) end
        elseif pinch and (t == pinch.a or t == pinch.b) then
            dip(t, 0)
        else
            dip(t + direction * 2.25, 1.25)
        end
    end
    endRamp(a, 1)
    endRamp(b, -1)
    for _, t in ipairs(r.cross) do dip(t, 1.9) end
    for _, drive in ipairs(r.drives or {}) do
        if drive[1] == side then dip(drive[2], drive[3]) end
    end
    if r.refuge then
        dip(r.refuge, Refuges.gap)
        for _, point in ipairs(Refuges.profile) do
            split(r.refuge - point[1])
            split(r.refuge + point[1])
        end
    end
    Sections.seams(a, b, split)
    if r.slope then
        for t = math.ceil(a / 2) * 2, b, 2 do split(t) end
    end
    table.sort(points)
    local narrow = pinch and a >= pinch.a and b <= pinch.b
    local depth = narrow and pinch.width or width
    local function profile(t)
        local amount = 1
        for _, d in ipairs(dips) do amount = min(amount, max(0, abs(t - d[1]) - d[2])) end
        local edge = narrow and pinch.edge or r.radius
        if depth < 0.5 then return edge, Sections.low end
        if r.refuge and side == 1 then edge = edge + Refuges.flare(t - r.refuge) end
        return edge, Sections.low + amount * (Sections.full - Sections.low)
    end
    local edge, h = profile(a)
    for k = 2, #points do
        local t = points[k]
        if t - a > 0.0001 then
            local nextEdge, nextH = profile(t)
            emit({kind = "walk", run = r, side = side, a = a, b = t, width = depth,
                  edge = edge, endEdge = nextEdge, h = h, endH = nextH})
            a, edge, h = t, nextEdge, nextH
        end
    end
end

-- The quay fits between shop steps and the canal. Only a stone sill fits beside the tailor.
local function block(r, side, a, b, emit)
    if a >= b then return end
    local pinch
    if r.quay then
        pinch = {a = -72, b = 72, width = side == -1 and 0.87 or 1.60, edge = side == -1 and 3.1}
    elseif r.road.name == "Marktgasse" and r.axis == -49 and side == 1 then
        pinch = {a = -99.5, b = -78.5, width = 0.47}
    elseif r.road.name == "Marktgasse" and r.axis == 32 and side == -1 then
        pinch = {a = -69, b = -50, width = 1.42}
    end
    if not pinch or b <= pinch.a or a >= pinch.b then return straight(r, side, a, b, emit) end
    straight(r, side, a, pinch.a, emit, pinch)
    straight(r, side, max(a, pinch.a), min(b, pinch.b), emit, pinch)
    straight(r, side, pinch.b, b, emit, pinch)
end

-- Emit each quarter-turn once, including the four convex outer corners of the town.
local function corners(r, emit)
    for _, q in ipairs(Plan.roads) do
        if not q.horizontal and q.axis >= r.a and q.axis <= r.b and r.axis >= q.a and r.axis <= q.b then
            for sx = -1, 1, 2 do
                for sz = -1, 1, 2 do
                    local x = sx < 0 and q.axis > r.a or sx > 0 and q.axis < r.b
                    local z = sz < 0 and r.axis > q.a or sz > 0 and r.axis < q.b
                    if x and z then
                        emit({kind = "corner", x = q.axis + sx * (q.radius + width),
                              z = r.axis + sz * (r.radius + width), sx = -sx, sz = -sz, radius = width, side = -1})
                    elseif not x and not z and r.radius == q.radius then
                        emit({kind = "corner", x = q.axis, z = r.axis, sx = sx, sz = sz, radius = r.radius, side = 1})
                    end
                end
            end
        end
    end
end

function Sections.build(r, emit)
    for side = -1, 1, 2 do
        local start = r.a
        for _, gap in ipairs(mouths(r, side)) do
            block(r, side, start, gap[1], emit)
            start = max(start, gap[2])
        end
        block(r, side, start, r.b, emit)
    end
    if r.horizontal then corners(r, emit) end
end

return Sections
