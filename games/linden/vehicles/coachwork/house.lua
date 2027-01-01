local Glass = require("games.linden.vehicles.glass")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Outline = require("games.linden.vehicles.coachwork.outline")
local rubber, lining = 0x171d20, 0x3c4549
-- The cabin: every window lies in a frame that runs over into the pillars and the roof. Places on the side count Z and
-- the height, on the windscreen X and the height. At the tail X counts to the left, so that every window runs
-- counterclockwise. All end up on the same surface.
local House = {}

-- Steps of the rubber seal from the metal to the glass: the way inwards and the depth.
local seal = {{0,0}, {0.002,-0.003}, {0.012,-0.003}, {0.014,0.004}}
local pane = seal[#seal]

local function locator(body, sign)
    local hull = body.hull
    return function(points)
        local result = {}
        for i, p in ipairs(points) do
            local v, t
            if sign then v, t = hull:pane(sign, -sign*p[1], p[2]) else v, t = hull:locate(p[1], p[2]) end
            result[i] = {v, math.max(0, math.min(1, t)), corner = p.corner, edge = p.edge}
        end
        return result
    end
end

-- The glass reaches from its edge to its middle. Flat glass needs no steps between.
local function glaze(body, loop, flat)
    local a, b, n = 0, 0, #loop
    for _, p in ipairs(loop) do a, b = a + p[1]/n, b + p[2]/n end
    local middle = {}
    for i = 1, n do middle[i] = {flat or a, b} end
    local loops = {loop}
    if body.near and not flat then loops[2] = body.blend(loop, middle, 2)[1] end
    loops[#loops+1] = middle
    for i, l in ipairs(loops) do loops[i] = body.sink(l, pane[2]) end
    body:ring("house", loops, Glass.clear)
end

-- A window: its frame, the seal, the glass and the lining towards the cabin. "flat" is the middle line of a pane that
-- spans the whole width.
local function window(body, outer, glass, place, flat)
    local function at(margin) return place(glass(margin)) end
    local loops, edge = {unpack(outer)}, at(0)
    local rim = loops[#loops]
    for _, loop in ipairs(body.blend(rim, edge, flat == 0 and body:steps(6, 3) or body:steps(2, 1))) do loops[#loops+1] = loop end
    loops[#loops+1] = edge
    body:ring("house", loops, body.paint)
    local rings = {}
    for i, step in ipairs(seal) do
        if body.near or i == 1 or i == #seal then rings[#rings+1] = body.sink(at(step[1]), step[2]) end
    end
    body:ring("house", rings, rubber)
    local inner = at(pane[1])
    glaze(body, inner, flat)
    local frame = {body.sink(inner, pane[2]), body.sink(outer[1], 0.034)}
    if body.near then table.insert(frame, 2, body.sink(inner, 0.03)) end
    body:ring("house", frame, lining)
end

-- Loops of a joint around the shape of a door. Only the named edges have one.
local function jointed(body, shape, edges, pieces, place, open, outward)
    if not body.near then return {place(Outline.round(shape, 0, 0, body.bends, pieces, open))} end
    local loops = {}
    for k, step in ipairs(Joint.half) do
        local margins = {}
        for i = 1, #shape do margins[i] = edges[i] and step[1] * (outward and -1 or 1) or 0 end
        loops[k] = place(Outline.round(shape, margins, 0, body.bends, pieces, open))
        for _, p in ipairs(loops[k]) do
            local i = p.edge or p.corner
            local deep = edges[i] or p.corner and edges[(i-2) % #shape + 1]
            p.sink = deep and step[2] or 0
        end
    end
    return loops
end

-- The edge of a pane around its margins. An open way keeps both ends on the middle line of the car.
local function smaller(body, shape, margins, radius, pieces, open)
    return function(margin)
        local all = {}
        for i, m in ipairs(margins) do all[i] = open and i == #margins and 0 or m + margin end
        return Outline.round(shape, all, math.max(0.001, radius - margin), body.bends, pieces, open)
    end
end

-- The doors hang between the belt and the edge of the roof.
local function doors(body)
    local s = body.shape
    local place = locator(body)
    for _, door in ipairs(s.doors) do
        local p = door.pane
        local shape = {{p[1],s.belt}, {p[3],s.belt}, {p[4],s.lintel}, {p[2],s.lintel}}
        local pieces = body.near and {4,3,4,3} or {2,1,2,1}
        window(body, jointed(body, shape, {false,true,true,true}, pieces, place),
            smaller(body, shape, door.glass, door.round, pieces), place)
    end
end

-- The pillar beside the windscreen goes around the corner up to the joint of the door.
local function windscreen(body)
    local s, hull = body.shape, body.hull
    local line = s.doors[1].pane
    local lean = (line[2]-line[1]) / (s.lintel-s.belt)
    local pieces = body.near and {5,4,5} or {2,1,2}
    local function corner(y, offset, t)
        return {hull:locate(line[1] + lean*(y-s.belt) - offset, y), t}
    end
    local loops = {}
    for k, step in ipairs(body.near and Joint.half or {{0,0}}) do
        local low, high = corner(s.belt, step[1], 0), corner(s.lintel+0.01, step[1], 1)
        local loop = Outline.round({{0,0}, low, high, {0,1}}, 0, 0, body.bends, pieces, true)
        for _, p in ipairs(loop) do p.sink = (p.edge == 2 or p.corner) and p[1] > 1 and step[2] or 0 end
        loops[k] = loop
    end
    local foot, head = hull:foot(1), hull:head(1)
    local shape = {{0,foot[2]}, {foot[1],foot[2]}, {head[1],head[2]}, {0,head[2]}}
    local glass = smaller(body, shape, s.windscreen.margins, s.windscreen.round, pieces, true)
    window(body, loops, glass, locator(body, -1), 0)
    local low, high = glass(pane[1]+0.02)[1], glass(pane[1]+0.02)
    local function at(x, y)
        local v, t = hull:pane(-1, x, y)
        return hull:at("house", v, t, pane[2])
    end
    Glass.screen(body.g, at(foot[1]-s.windscreen.margins[2], low[2]), at(head[1]-s.windscreen.margins[2], high[#high][2]))
end

-- The small window behind the doors.
local function quarter(body)
    local s, hull = body.shape, body.hull
    local q = s.quarter
    local place, pieces = locator(body), body.near and {3,3,3,3} or {1,1,1,1}
    local shape = {{q[1],s.belt}, {q[4],s.belt}, {q[3],hull.eaves(q[3])}, {q[2]-0.005,hull.eaves(q[2])}}
    window(body, jointed(body, shape, {false,false,false,true}, pieces, place),
        smaller(body, shape, s.rearlight.margins, s.rearlight.round, pieces), place)
end

-- The rear pillar reaches around the corner to the tailgate, which carries the window.
local function tail(body)
    local s, hull = body.shape, body.hull
    local q, g = s.quarter, s.hatch
    local side, rear = locator(body), locator(body, 1)
    local pieces = body.near and {5,3,5} or {2,1,2}
    local shape = {{0,g.top}, {-g.head,g.top}, {-g.foot,s.belt-0.001}, {0,s.belt-0.001}}
    local function two(loop)
        local part = {}
        for _, p in ipairs(loop) do
            if (p.edge or p.corner) < 3 or p.corner == 3 then part[#part+1] = p end
        end
        return part
    end
    local joint = jointed(body, shape, {true,true,false}, pieces, rear, true)
    local outside = jointed(body, shape, {true,true,false}, pieces, rear, true, true)
    local outer = {}
    local height = hull.eaves(q[3])
    local top = side({{q[3],height}})[1][1]
    for i, p in ipairs(two(joint[1])) do
        if p.edge == 1 or p.corner == 1 then outer[i] = {5 + (top-5)*(i-1)/pieces[1], 1}
        elseif p.edge == 2 then
            local t = (i - pieces[1] - body.bends - 1) / pieces[2]
            outer[i] = side({{q[3] + (q[4]-q[3])*t, height + (s.belt-height)*t}})[1]
        else outer[i] = side({p.corner == 2 and {q[3],height} or {q[4],s.belt}})[1] end
    end
    local loops = {outer}
    for _, loop in ipairs(body.blend(outer, two(outside[#outside]), body:steps(5, 2))) do loops[#loops+1] = loop end
    for k = #outside, 1, -1 do loops[#loops+1] = two(outside[k]) end
    body:ring("house", loops, body.paint)
    body:ring("house", {body.sink(outer, 0.034), body.sink(loops[#loops], 0.034)}, lining, true)
    window(body, joint, smaller(body, shape, g.margins, g.round, pieces, true), rear, 5)
end

-- The metal between the doors and the gutter.
local function cantrail(body)
    local s, hull, rows, inner = body.shape, body.hull, {}, {}
    local from, to, count = s.doors[1].pane[2], s.quarter[2], body:steps(12, 3)
    for i = 0, count do
        local z = from + (to-from)*i/count
        local row = {}
        for _, step in ipairs(body.near and Joint.half or {{0,0}}) do
            local v, t = hull:locate(z, s.lintel + step[1])
            row[#row+1] = {v, t, sink = step[2]}
        end
        row[#row+1] = {hull:locate(z, hull.eaves(z)), 1}
        rows[i+1] = row
        inner[i+1] = {{row[1][1], row[1][2], sink = 0.034}, {row[#row][1], 1, sink = 0.034}}
    end
    body:skin("house", rows, body.paint)
    body:skin("house", inner, lining, true)
end

function House.build(body)
    windscreen(body)
    doors(body)
    quarter(body)
    tail(body)
    cantrail(body)
end

return House
