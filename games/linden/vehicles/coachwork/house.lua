local Glass = require("games.linden.vehicles.glass")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Outline = require("games.linden.vehicles.coachwork.outline")
local rubber, lining, chrome, gloss = 0x171d20, 0x3c4549, 0x3dd9dedd, 0x3d0d1113
-- The cabin: every window lies in a frame that runs over into the pillars and the roof. Places on the side count Z and
-- the height, on the windscreen X and the height. At the tail X counts to the left, so that every window runs
-- counterclockwise. All end up on the same surface.
local House = {rubber = rubber, lining = lining}

-- Steps of the rubber seal from the metal to the glass: the way inwards and the depth.
local seal = {{0,0.001}, {0.004,-0.004}, {0.02,0.003}}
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
    loops[#loops+1] = middle
    for i, l in ipairs(loops) do loops[i] = body.sink(l, pane[2]) end
    body:ring("house", loops, Glass.clear)
end

-- The colour of a field along a loop. The edge named "post" takes another one from corner to corner.
local function along(loop, post, color, other)
    return function(i)
        local a, b = loop[i], loop[i+1]
        local function on(p) return p.edge == post or p.corner == post or p.corner == post % 4 + 1 end
        return post and on(a) and on(b) and not (a.corner and a.corner == b.corner) and other or color
    end
end

-- A window: its frame, the seal, the glass and the lining towards the cabin. "flat" is the middle line of a pane that
-- spans the whole width; the pillars beside it bend, and so does their lining on a "sealed" body. "look" may give the
-- metal around it a colour, make its frame bright and the post at one of its edges black.
local function window(body, outer, glass, place, flat, look)
    local function at(margin) return place(glass(margin)) end
    local loops, edge = {unpack(outer)}, at(0)
    local rim = loops[#loops]
    local pillar = flat == 0 and (body.shape.sealed and body:steps(4, 1) or body:steps(6, 3))
    for _, loop in ipairs(body.blend(rim, edge, pillar or body:steps(2, 1))) do loops[#loops+1] = loop end
    loops[#loops+1] = edge
    look = look or {}
    body:ring("house", loops, along(edge, look.post, look.color or body.paint, gloss))
    local rings = {}
    for i, step in ipairs(seal) do
        local margin = look.bright and i == 2 and 0.009 or step[1]
        if body.near or i == 1 or i == #seal then rings[#rings+1] = body.sink(at(margin), step[2]) end
    end
    local frame = along(edge, look.post, look.bright and chrome or rubber, gloss)
    body:ring("house", rings, function(i, k) return k == 1 and frame(i) or rubber end)
    local inner = at(pane[1])
    glaze(body, inner, flat)
    local inside = {body.sink(inner, pane[2])}
    for _, loop in ipairs(pillar and body.brim and body.blend(inner, outer[1], 3) or {}) do inside[#inside+1] = body.sink(loop, 0.034) end
    inside[#inside+1] = body.sink(outer[1], 0.034)
    body:ring("house", inside, lining)
end

-- Loops of a joint around the shape of a door. Only the named edges have one. Without edges there is a single loop.
local function jointed(body, shape, edges, pieces, place, open, outward)
    if not (body.near and edges) then return {place(Outline.round(shape, 0, 0, body.bends, pieces, open))} end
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

-- A panel beside a door shares the corners of the door's upright edge, or daylight would show in the joint. "line"
-- gives that edge at the belt and at the lintel, "upward" whether the loop climbs along it.
local function share(body, loop, edge, line, offset, upward)
    local s, k, pieces = body.shape, 0, body:steps(3, 1)
    for _, p in ipairs(loop) do
        if p.edge == edge then
            k = k + 1
            local t = (upward and k or pieces+1-k) / pieces
            p[1], p[2] = body.hull:locate(line[1] + (line[2]-line[1])*t + offset, s.belt + (s.lintel-s.belt)*t)
        end
    end
end

-- The edge of a pane around its margins, with square corners from afar. An open way keeps both ends on the
-- middle line of the car.
local function smaller(body, shape, margins, radius, pieces, open)
    return function(margin)
        local all = {}
        for i, m in ipairs(margins) do all[i] = open and i == #margins and 0 or m + margin end
        return Outline.round(shape, all, body:steps(math.max(0.001, radius - margin), 0), body.bends, pieces, open)
    end
end

-- The doors hang between the belt and the edge of the roof. A model may give their frames a colour.
local function doors(body)
    local s = body.shape
    local place = locator(body)
    for i, door in ipairs(s.doors) do
        local p = door.pane
        local post = s.bright and (i < #s.doors and 2 or i > 1 and 4)
        local shape = {{p[1],s.belt}, {p[3],s.belt}, {p[4],s.lintel}, {p[2],s.lintel}}
        local pieces = body.near and {4,3,4,3} or {1,1,2,1}
        window(body, jointed(body, shape, {false,true,true,true}, pieces, place),
            smaller(body, shape, door.glass, door.round, pieces), place, nil, {color = s.frames, bright = s.bright, post = post})
    end
end

local function pick(loop, key, value)
    local list = {}
    for _, p in ipairs(loop) do
        if p[key] == value then list[#list+1] = p end
    end
    return list
end

-- On a "sealed" body the pillar turns around the corner of the car beside the rounded corners of the glass. The edges
-- below and above the glass stay on the flat front, so no field runs askew around the bend.
local function turn(body, loop)
    local low, high, count = pick(loop, "corner", 2), pick(loop, "corner", 3), body.bends
    for i = 1, count do
        for _, p in ipairs({low[i], high[count+2-i]}) do
            p[1], p.sink = 1 + (p[1]-1)*(i-1)/count, 0
        end
    end
    local below, above = pick(loop, "edge", 1), pick(loop, "edge", 3)
    for i, p in ipairs(below) do p[1] = i/(#below+1) end
    for i, p in ipairs(above) do p[1] = 1 - i/(#above+1) end
end

-- The pillar beside the windscreen goes around the corner up to the joint of the door.
function House.windscreen(body)
    local s, hull = body.shape, body.hull
    local line = s.doors[1].pane
    local lean = (line[2]-line[1]) / (s.lintel-s.belt)
    local pieces = body.near and {5,4,5} or {2,2,2}
    local function corner(y, offset, t)
        return {hull:locate(line[1] + lean*(y-s.belt) - offset, y), t}
    end
    local loops = {}
    for k, step in ipairs(body.near and not s.soft and Joint.half or {{0,0}}) do
        local low, high = corner(s.belt, step[1], 0), corner(s.lintel+0.01, step[1], 1)
        local loop = Outline.round({{0,0}, low, high, {0,1}}, 0, 0, body.bends, pieces, true)
        share(body, loop, 2, line, -step[1], true)
        for _, p in ipairs(loop) do p.sink = (p.edge == 2 or p.corner) and p[1] > 1 and step[2] or 0 end
        if body.brim then turn(body, loop) end
        loops[k] = loop
    end
    local foot, head = hull:foot(1), hull:head(1)
    local shape = {{0,foot[2]}, {foot[1],foot[2]}, {head[1],head[2]}, {0,head[2]}}
    local glass = smaller(body, shape, s.windscreen.margins, s.windscreen.round, pieces, true)
    window(body, loops, glass, locator(body, -1), 0, {color = s.screen or s.canopy})
    local low, high = glass(pane[1]+0.02)[1], glass(pane[1]+0.02)
    local function at(x, y)
        local v, t = hull:pane(-1, x, y)
        return hull:at("house", v, t, pane[2])
    end
    Glass.screen(body.g, at(foot[1]-s.windscreen.margins[2], low[2]), at(head[1]-s.windscreen.margins[2], high[#high][2]))
end

-- Plain metal instead of a window. Below a dark canopy it belongs to the glass.
local function blind(body, loops)
    local middle, n = {}, #loops[1]
    for i = 1, n do middle[i] = {0, 0} end
    for _, p in ipairs(loops[#loops]) do
        for i = 1, n do middle[i] = {middle[i][1] + p[1]/n, middle[i][2] + p[2]/n} end
    end
    loops[#loops+1] = middle
    body:ring("house", loops, body.shape.canopy or body.paint)
    body:ring("house", {body.sink(middle, 0.034), body.sink(loops[1], 0.034)}, lining)
end

-- The small window behind the doors.
local function quarter(body)
    local s, hull = body.shape, body.hull
    local q = s.quarter
    local place, pieces = locator(body), body.near and {3,3,3,4} or {1,1,1,2}
    local shape = {{q[1],s.belt}, {q[4],s.belt}, {q[3],hull.eaves(q[3])}, {q[2]-0.005,hull.eaves(q[2])}}
    local loops, line = jointed(body, shape, {false,false,false,true}, pieces, place), s.doors[#s.doors].pane
    for k, loop in ipairs(loops) do share(body, loop, 4, {line[3],line[4]}, Joint.half[k][1]) end
    if q.blind then return blind(body, loops) end
    window(body, loops,
        smaller(body, shape, s.rearlight.margins, s.rearlight.round, pieces), place, nil, {color = q.frame, bright = s.bright})
end

-- Loops between both edges of the rear pillar. Most of them lie on the bend between the side and the tail, evenly
-- turned, so no facet stands out.
local function around(from, to, pieces)
    local loops = {}
    for k = 0, pieces do
        loops[k+1] = {}
        for i, a in ipairs(from) do
            local b = to[i]
            local turn = math.max(a[1], math.min(b[1], 3 + k/pieces))
            local t = a.level and (k+1)/(pieces+2) or (turn-a[1]) / (b[1]-a[1])
            loops[k+1][i] = {a.level and a[1] + (b[1]-a[1])*t or turn, a[2] + (b[2]-a[2])*t}
        end
    end
    return loops
end

-- The rear pillar reaches around the corner to the rear window. The tailgate of a hatchback carries this window and has
-- a joint around it.
function House.tail(body)
    local s, hull = body.shape, body.hull
    local q, g, foot = s.quarter, s.hatch, hull:foot(4)[2]
    local edges = not s.boot and {true,true,false}
    local side, rear = locator(body), locator(body, 1)
    local pieces = body.brim and {7,3,5} or body.near and {5,3,5} or {2,1,2}
    local shape = {{0,g.top}, {-g.head,g.top}, {-g.foot,foot}, {0,foot}}
    local function two(loop)
        local part = {}
        for _, p in ipairs(loop) do
            if (p.edge or p.corner) < 3 or p.corner == 3 then part[#part+1] = p end
        end
        return part
    end
    local joint = jointed(body, shape, edges, pieces, rear, true)
    local outside = jointed(body, shape, edges, pieces, rear, true, true)
    local outer = {}
    local height = hull.eaves(q[3])
    local top = side({{q[3],height}})[1][1]
    for i, p in ipairs(two(joint[1])) do
        if p.edge == 1 or p.corner == 1 then outer[i] = {5 + (top-5)*(i-1)/pieces[1], 1, level = true}
        elseif p.edge == 2 then
            local t = (i - pieces[1] - body.bends - 1) / pieces[2]
            outer[i] = side({{q[3] + (q[4]-q[3])*t, height + (s.belt-height)*t}})[1]
        else outer[i] = side({p.corner == 2 and {q[3],height} or {q[4],s.belt}})[1] end
    end
    local loops = {outer}
    for _, loop in ipairs(around(outer, two(outside[#outside]), body:steps(6, 2))) do loops[#loops+1] = loop end
    for k = #outside, 1, -1 do loops[#loops+1] = two(outside[k]) end
    body:ring("house", loops, s.sail or body.paint)
    body:ring("house", {body.sink(outer, 0.034), body.sink(loops[#loops], 0.034)}, lining, true)
    window(body, joint, smaller(body, shape, g.margins, g.round, pieces, true), rear, 5, {color = s.sail})
end

-- The metal between the doors and the gutter. Fabric has no joint to the windows.
function House.cantrail(body)
    local s, hull, rows, inner = body.shape, body.hull, {}, {}
    local pieces = body:steps(4, 2)
    for i = 0, #s.doors*pieces do
        local pane = s.doors[math.max(1, math.ceil(i/pieces))].pane
        local z = pane[4] + (pane[2]-pane[4]) * (-i % pieces) / pieces
        if i == 0 then z = pane[2] end
        local row = {}
        for _, step in ipairs(body.near and not s.soft and Joint.half or {{0,0}}) do
            local v, t = hull:locate(z, s.lintel + step[1])
            row[#row+1] = {v, t, sink = step[2]}
        end
        row[#row+1] = {hull:locate(z, hull.eaves(z)), 1}
        rows[i+1] = row
        inner[i+1] = {{row[1][1], row[1][2], sink = 0.034}, {row[#row][1], 1, sink = 0.034}}
    end
    body:skin("house", rows, s.canopy or s.quarter.frame or body.paint)
    body:skin("house", inner, lining, true)
end

House.window, House.jointed, House.smaller = window, jointed, smaller

function House.build(body)
    House.windscreen(body)
    doors(body)
    quarter(body)
    House.tail(body)
    House.cantrail(body)
end

return House
