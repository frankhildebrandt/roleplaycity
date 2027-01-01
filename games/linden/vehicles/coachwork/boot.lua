local Joint = require("games.linden.vehicles.coachwork.joint")
local lid = require("games.linden.vehicles.coachwork.lid")

local function mix(a, b, t) return {a[1] + (b[1]-a[1])*t, a[2] + (b[2]-a[2])*t} end

-- The columns that reach the metal beside the lid, from the foot of the rear pillar to the joint at the tail.
local function beside(body, flank, tail, outer)
    local list = {}
    for _, column in ipairs(flank) do
        if column.wheel ~= -body.hull.axle and column.edge > body.shape.boot.heel - 1e-6 then list[#list+1] = column end
    end
    for _, column in ipairs(tail) do
        if column.sink == 0 and column.x > outer - 1e-6 then list[#list+1] = column end
    end
    return list
end

-- The inner edge of this metal: it follows the bend of the pillar, leads on to the corner of the lid and then along its
-- joint. One column keeps the corner of the rear window and one that of the lid, so all panels share them.
local function border(body, rims, side)
    local s = body.shape.boot
    local foot, corner, knee, turn = s.window, {side, s.front - body:steps(Joint.edge, 0)}, 1, 1
    for i, p in ipairs(rims) do
        if math.abs(p[3]-foot[2]) < math.abs(rims[knee][3]-foot[2]) then knee = i end
        if math.abs(p[3]-corner[2]) < math.abs(rims[turn][3]-corner[2]) then turn = i end
    end
    local function way(i, from, to) return (rims[i][3]-rims[from][3]) / (rims[to][3]-rims[from][3]) end
    local last, places = rims[#rims], {}
    for i in ipairs(rims) do
        if i <= knee then
            local p = body.hull:foot(3 + 2/math.pi * math.asin(way(i, 1, knee)))
            places[i] = {p[1], p[3]}
        elseif i <= turn then places[i] = mix(foot, corner, way(i, knee, turn))
        else places[i] = mix(corner, {last[1], last[3]}, way(i, turn, #rims)) end
    end
    return places, corner
end

-- The boot: its lid, the metal on both sides and the shelf in front of the rear window. An open car has the lid of its
-- soft top in place of the shelf, see open/cover.lua.
return function(body, flank, tail)
    local s, hull, gate = body.shape.boot, body.hull, body.shape.gate.side
    local outer, gap = gate[#gate][2], body:steps(Joint.edge, 0)
    local lids, rims, rows, shelf = {}, {}, {}, {}
    for _, column in ipairs(tail) do
        if column.x < outer + gap + 1e-6 then lids[#lids+1] = column end
    end
    lid(body, lids, outer, s.side, s.front)
    for i, column in ipairs(beside(body, flank, tail, outer)) do rims[i] = select(2, hull:rim(column.edge)) end
    local inner, corner = border(body, rims, s.side * (outer+gap)/outer)
    for i, p in ipairs(rims) do
        local a = inner[i]
        rows[i] = {a, {p[1], p[3]}}
        if body.near then table.insert(rows[i], 2, mix(a, rows[i][2], 0.5)) end
    end
    body:skin("deck", rows, body.paint, true)
    if body.shape.soft then return end
    local count = body:steps(8, 2)
    for i = 0, count do
        local share = 1 - i/count
        shelf[i+1] = {{corner[1]*share, corner[2]}, {s.window[1]*share, s.window[2]}}
    end
    body:skin("deck", shelf, body.paint)
end
