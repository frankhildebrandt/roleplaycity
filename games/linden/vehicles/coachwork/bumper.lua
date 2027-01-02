local Ends = require("games.linden.vehicles.coachwork.ends")
local patch = require("games.linden.vehicles.coachwork.patch")
local rubber, chrome, steel, amber, clear, dark = 0x1d2427, 0x3dd9dedd, 0x8f9a9d, 0xe58420, 0x3dd6e0e2, 0x0e1214
-- Bumpers follow the plan around the corners and taper off towards the wheels.
local Bumper = {}

-- The colour that most of a bumper shows, for its loose pieces and from far away.
function Bumper.color(shape, paint)
    local b = shape.bumper
    local painted = b.painted or b.face and b.face[1][3] == "paint"
    return painted and paint or shape.plastic or rubber
end

-- A place on the face of a bumper: the way around the plan, the height and the distance behind its face.
function Bumper.at(hull, u, y, behind)
    local s = hull.shape.bumper
    local x, _, nx, nz = hull:plan(u)
    local base = hull:wall(u, (s.low+s.high)/2)
    local share = 1 - (1-math.abs(nz))^2
    local out = s.side + (s.out-s.side)*share - behind
    return {base[1] + nx*out, y, base[3] + nz*out}
end

-- Places along the bumper, and how many pieces of it belong to the "skid" in the middle of the car.
local function stations(body, sign)
    local hull, list = body.hull, {}
    local s = hull.shape.bumper
    local function add(from, to, count)
        for i = 0, count-1 do list[#list+1] = from + (to-from)*i/count end
    end
    local flat, start = hull:across(sign, hull.flat), sign < 0 and hull.fore or hull.aft
    local finish = sign < 0 and s.front or s.rear
    local middle = s.skid and hull:across(sign, s.skid)
    if middle then add(hull:across(sign, 0), middle, body:steps(2, 1)) end
    add(middle or hull:across(sign, 0), flat, body:steps(middle and 3 or 4, 1))
    add(flat, start, body:steps(5, 2))
    add(start, finish, body:steps(3, 1))
    list[#list+1] = finish
    return list, middle and body:steps(2, 1) or 0
end

-- A model may shape its bumper with a "face" of its own. Rows marked "far" remain in the middle distance, "skid"
-- names another colour for the middle of the car.
local function shaped(body, face)
    local rows, colors = {}, {paint = body.paint, rubber = body.shape.plastic or rubber, steel = steel, accent = body.accent}
    for _, p in ipairs(face) do
        if body.near or p.far then rows[#rows+1] = {p[1], p[2], colors[p[3]], skid = colors[p.skid]} end
    end
    return rows
end

-- The cross section from the lower to the upper edge: height, distance behind the face and the colour up to the next.
-- "round" is the radius of its edges, "strip" the lower and the upper edge of a bright strip.
local function section(body)
    local s = body.shape.bumper
    if s.face then return shaped(body, s.face) end
    local low, high, r, shell = s.low, s.high, s.round, s.painted and body.paint or rubber
    local strip = s.strip and chrome or shell
    local from, to = unpack(s.strip or {(low+high)/2 - 0.02, (low+high)/2 + 0.02})
    local lift = s.strip and -0.004 or 0
    if not body.near then
        return {{low,0.12,shell}, {low,0.01,shell}, {from-0.002,0.004,strip}, {to+0.002,0.004,shell}, {high,0.01,shell}, {high,0.12}}
    end
    return {{low,0.12,shell}, {low,1.1*r,shell}, {low+0.3*r,0.35*r,shell}, {low+r,0,shell}, {from,0,strip},
            {from+0.002,lift,strip}, {to-0.002,lift,strip}, {to,0,shell}, {high-r,0,shell},
            {high-0.3*r,0.35*r,shell}, {high,1.1*r,shell}, {high,0.12}}
end

-- The end of a plain bumper sinks into the wing, so no edge shows before the wheel arch. One with a "face" of its own
-- only draws in a little beside the plastic there.
local function ending(hull, u, profile)
    local row, faced = {}, hull.shape.bumper.face
    for k, p in ipairs(profile) do
        row[k] = faced and Bumper.at(hull, u, p[1], math.max(p[2], 0.012)) or hull:at("wall", u, p[1], math.max(p[2], 0.004))
    end
    return row
end

function Bumper.build(body)
    local profile, hull = section(body), body.hull
    for sign = -1, body.shape.stern and -1 or 1, 2 do
        local rows, list, skid = {}, stations(body, sign)
        for i, u in ipairs(list) do
            rows[i] = {}
            for k, p in ipairs(profile) do rows[i][k] = Bumper.at(hull, u, p[1], p[2]) end
        end
        rows[#rows] = ending(hull, list[#list], profile)
        body:grid(rows, function(i, k) return i <= skid and profile[k].skid or profile[k][3] end, sign > 0)
        body:fill(rows[#rows], profile[1][3], sign < 0)
    end
    local s = body.shape.bumper
    for _, f in ipairs(s.fields or {}) do Bumper.field(body, f.sign, f, f.height or 0.002, f.color or dark) end
    if not body.near then return end
    if s.indicator then Bumper.lamp(body, s.indicator, amber) end
    if s.fog then Bumper.lamp(body, s.fog, clear) end
end

-- The front indicators and fog lamps lie in a rubber frame.
function Bumper.lamp(body, lens, color)
    local a, b, c, d = unpack(lens)
    Bumper.field(body, -1, {a-0.007, b-0.007, c+0.007, d+0.007}, 0.006, rubber)
    Bumper.field(body, -1, lens, 0.01, color)
end

-- A field that stands out a little from the face, like a lamp or the dark mouth of an air intake.
function Bumper.field(body, sign, corners, height, color)
    corners = Ends.corners(corners)
    local function place(depth)
        return function(x, y) return Bumper.at(body.hull, body.hull:across(sign, x), y, depth) end
    end
    local wide = corners[2][1] - corners[1][1]
    local face = patch(corners, body:steps(math.ceil(wide/0.08), 1), 1, place(-height))
    body:grid(face, color, sign > 0)
    if not body.near then return end
    local rows = {}
    for i, p in ipairs({corners[1], corners[2], corners[3], corners[4], corners[1]}) do
        rows[i] = {place(0.002)(p[1], p[2]), place(-height)(p[1], p[2])}
    end
    body:grid(rows, color, sign > 0)
end

return Bumper
