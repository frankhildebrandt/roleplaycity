local Ends = require("games.linden.vehicles.coachwork.ends")
local patch = require("games.linden.vehicles.coachwork.patch")
local rubber, chrome, amber, dark = 0x1d2427, 0x3dd9dedd, 0xe58420, 0x0e1214
-- Bumpers follow the plan around the corners and taper off towards the wheels.
local Bumper = {}

-- A place on the face of a bumper: the way around the plan, the height and the distance behind its face.
function Bumper.at(hull, u, y, behind)
    local s = hull.shape.bumper
    local x, _, nx, nz = hull:plan(u)
    local base = hull:wall(u, (s.low+s.high)/2)
    local share = 1 - (1-math.abs(nz))^2
    local out = s.side + (s.out-s.side)*share - behind
    return {base[1] + nx*out, y, base[3] + nz*out}
end

local function stations(body, sign)
    local hull, list = body.hull, {}
    local s = hull.shape.bumper
    local function add(from, to, count)
        for i = 0, count-1 do list[#list+1] = from + (to-from)*i/count end
    end
    local flat, start = hull:across(sign, hull.flat), sign < 0 and hull.fore or hull.aft
    local finish = sign < 0 and s.front or s.rear
    add(hull:across(sign, 0), flat, body:steps(4, 1))
    add(flat, start, body:steps(5, 2))
    add(start, finish, body:steps(3, 1))
    list[#list+1] = finish
    return list
end

-- The cross section from the lower to the upper edge: height, distance behind the face and the colour up to the next.
-- "round" is the radius of its edges, "strip" the lower and the upper edge of a bright strip.
local function section(body)
    local s = body.shape.bumper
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

function Bumper.build(body)
    local profile, hull = section(body), body.hull
    for sign = -1, 1, 2 do
        local rows, list = {}, stations(body, sign)
        for i, u in ipairs(list) do
            rows[i] = {}
            for k, p in ipairs(profile) do
                rows[i][k] = Bumper.at(hull, u, p[1], i == #list and math.max(p[2], 0.012) or p[2])
            end
        end
        body:grid(rows, function(_, k) return profile[k][3] end, sign > 0)
        body:fill(rows[#rows], body.shape.bumper.painted and body.paint or rubber, sign < 0)
    end
    for _, f in ipairs(body.shape.bumper.fields or {}) do Bumper.field(body, f.sign, f, f.height or 0.002, f.color or dark) end
    local lamp = body.shape.bumper.indicator
    if lamp and body.near then
        local a, b, c, d = unpack(lamp)
        Bumper.field(body, -1, {a-0.007, b-0.007, c+0.007, d+0.007}, 0.006, rubber)
        Bumper.field(body, -1, lamp, 0.01, amber)
    end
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
