local Ends = require("games.linden.vehicles.coachwork.ends")
local Outline = require("games.linden.vehicles.coachwork.outline")
local grey, dark, slat, lip = 0x8c979a, 0x0d1215, 0x3d2c373d, 0x3d14191d
-- The vaulted roof with a gutter, hatches and the housing of the air conditioning.
local Roof = {}

-- The stations around the plan from the middle of the nose to the middle of the tail. Each has its way around the wall
-- and the place where the rounded edge arrives on the roof. That inner line turns in a tighter corner of its own, so it
-- never crosses itself. "pieces" counts the parts of each end, corner and side.
local function stations(body, pieces)
    local hull, edge, list = body.hull, body.shape.edge, {}
    local across, along = edge.half - edge.round, {[-1] = edge.front + edge.round, [1] = edge.rear - edge.round}
    local function add(u, x, z) list[#list+1] = {u, hull:deck(x, z)} end
    local function corner(sign, i)
        local a = math.pi/2*i/pieces[2]
        add(hull:across(sign, hull.flat + hull.bend*i/pieces[2]),
            across + edge.round*math.sin(a), along[sign] + sign*edge.round*math.cos(a))
    end
    for i = 0, pieces[1] - 1 do add(hull:across(-1, hull.flat*i/pieces[1]), across*i/pieces[1], edge.front) end
    for i = 0, pieces[2] do corner(-1, i) end
    for i = 1, pieces[3] - 1 do
        local t = i/pieces[3]
        add(hull.fore + (hull.aft-hull.fore)*t, edge.half, along[-1] + (along[1]-along[-1])*t)
    end
    for i = pieces[2], 0, -1 do corner(1, i) end
    for i = pieces[1] - 1, 0, -1 do add(hull:across(1, hull.flat*i/pieces[1]), across*i/pieces[1], edge.rear) end
    return list
end

-- The edge of the roof leaves the wall upright and arrives level.
local function shell(body, pieces, rings)
    local hull, edge, top, gutter = body.hull, {}, {}, {}
    local high = body.shape.band[2]
    for i, station in ipairs(stations(body, pieces)) do
        local u, rim = unpack(station)
        local foot = hull:at("wall", u, high, 0)
        edge[i] = {}
        for k = 0, rings do
            local a = math.pi/2*k/rings
            local out, up = 1 - math.cos(a), math.sin(a)
            edge[i][k+1] = {foot[1] + (rim[1]-foot[1])*out, high + (rim[2]-high)*up, foot[3] + (rim[3]-foot[3])*out}
        end
        top[i] = {rim, hull:deck(0, rim[3])}
        if rings > 2 then table.insert(top[i], 2, hull:deck(rim[1]/2, rim[3])) end
        gutter[i] = {{u, high - 0.012, sink = -0.001}, {u, high + 0.004, sink = -0.011}, {u, high + 0.016, sink = 0.002}}
    end
    body:grid(edge, body.accent)
    body:grid(top, body.accent)
    if body.near then body:skin("wall", gutter, lip) end
end

-- A rounded plate that narrows upwards. "levels" list the height and the margin around the field on the roof.
local function plate(body, field, radius, levels, color)
    local loops, count = {}, body:steps(4, 1)
    for k, level in ipairs(levels) do
        local loop = Outline.round(Ends.box(unpack(field)), {level[3] or level[2], level[2], level[3] or level[2], level[2]},
            math.max(0.005, radius - level[2]), count, {1, 1, 1, 1})
        for i, p in ipairs(loop) do
            loops[i] = loops[i] or {}
            loops[i][k] = {p[1], level[1], p[2]}
        end
    end
    body:grid(loops, color, false, true)
    local cap = {}
    for i, row in ipairs(loops) do cap[i] = row[#row] end
    body:fill(cap, color, false, true)
end

local function fan(body, z)
    local g = body.g
    g:tube(0,3.012,z, 0,3.029,z, 0.27,0.262,body:steps(24, 8),dark)
    if not body.near then return end
    for i = -3, 3 do
        local w = math.sqrt(0.0605 - (i*0.072)^2)
        g:box(0,3.031,z + i*0.072, 2*w,0.006,0.018,slat)
    end
end

-- The front of the housing rises slowly, so the wind runs over it.
local function housing(body, levels)
    plate(body, {-0.8,-0.95,0.8,2.75}, 0.16, levels, body.accent)
end

local function cooler(body)
    housing(body, body.near and {{2.79,0}, {2.9,0.02,0.1}, {2.985,0.055,0.24}, {3.015,0.12,0.36}}
        or {{2.79,0}, {2.985,0.055,0.24}, {3.015,0.12,0.36}})
    for _, z in ipairs({0.25, 0.95, 1.65}) do fan(body, z) end
    if not body.near then return end
    for side = -1, 1, 2 do
        for i = 0, 8 do body.g:box(side*0.764,2.942,-0.3 + i*0.3, 0.012,0.055,0.22,slat, 0,0,side*0.39) end
    end
end

-- The roof from far away keeps only its outline and the housing.
function Roof.far(body)
    shell(body, {1, 2, 1}, 2)
    housing(body, {{2.79,0}, {3.0,0.08,0.28}})
end

function Roof.build(body)
    shell(body, {body:steps(5, 2), body:steps(7, 3), body:steps(10, 4)}, body:steps(6, 3))
    cooler(body)
    for _, z in ipairs(body.near and {-1.5, 3.3} or {}) do
        plate(body, {-0.36,z-0.3,0.36,z+0.3}, 0.06, {{2.81,0}, {2.852,0.006}, {2.862,0.03}}, grey)
    end
end

return Roof
