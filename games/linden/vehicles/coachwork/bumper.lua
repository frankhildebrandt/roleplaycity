local Ends = require("games.linden.vehicles.coachwork.ends")
local rubber, chrome, steel, amber, clear = 0x1d2427, 0x3dd9dedd, 0x8f9a9d, 0xe58420, 0x3dd6e0e2
-- Bumpers follow the plan around the corners and taper off towards the wheels.
local Bumper = {}

-- The colour that most of a bumper shows, for its loose pieces and from far away.
function Bumper.color(shape, paint)
    local face = shape.bumper.face
    return face and face[1][3] == "paint" and paint or shape.plastic or rubber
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
    return list, body:steps(2, 1)
end

-- A model may shape its bumper with a "face" of its own. Rows marked "far" remain in the middle distance, "skid"
-- names another colour for the middle of the car.
local function shaped(body, face)
    local rows, colors = {}, {paint = body.paint, rubber = body.shape.plastic or rubber, steel = steel}
    for _, p in ipairs(face) do
        if body.near or p.far then rows[#rows+1] = {p[1], p[2], colors[p[3]], skid = colors[p.skid]} end
    end
    return rows
end

-- The cross section from the lower to the upper edge: height, distance behind the face and the colour up to the next.
local function section(body)
    local s = body.shape.bumper
    if s.face then return shaped(body, s.face) end
    local low, high, middle = s.low, s.high, (s.low+s.high)/2
    if not body.near then return {{low,0.12,rubber}, {low,0.01,rubber}, {high,0.01,rubber}, {high,0.12}} end
    return {{low,0.12,rubber}, {low,0.022,rubber}, {low+0.006,0.007,rubber}, {low+0.02,0,rubber}, {middle-0.012,0,chrome},
            {middle-0.01,-0.004,chrome}, {middle+0.01,-0.004,chrome}, {middle+0.012,0,rubber}, {high-0.02,0,rubber},
            {high-0.006,0.007,rubber}, {high,0.022,rubber}, {high,0.12}}
end

function Bumper.build(body)
    local profile, hull = section(body), body.hull
    for sign = -1, 1, 2 do
        local rows, list, skid = {}, stations(body, sign)
        for i, u in ipairs(list) do
            rows[i] = {}
            for k, p in ipairs(profile) do
                rows[i][k] = Bumper.at(hull, u, p[1], i == #list and math.max(p[2], 0.012) or p[2])
            end
        end
        body:grid(rows, function(i, k) return i <= skid and profile[k].skid or profile[k][3] end, sign > 0)
        body:fill(rows[#rows], profile[1][3], sign < 0)
    end
    if not body.near then return end
    local s = body.shape.bumper
    Bumper.lamp(body, s.indicator, amber)
    if s.fog then Bumper.lamp(body, s.fog, clear) end
end

-- The front indicators and fog lamps lie in the face of the bumper.
function Bumper.lamp(body, b, lens)
    local hull = body.hull
    local function frame(margin, behind, color, inner, depth)
        local outer, face = Ends.box(b[1]-margin, b[2]-margin, b[3]+margin, b[4]+margin), {}
        local rows = {}
        for i = 1, 5 do
            local p = outer[(i-1) % 4 + 1]
            local mx, my = (b[1]+b[3])/2, (b[2]+b[4])/2
            local x, y = p[1] + (mx-p[1])*inner, p[2] + (my-p[2])*inner*2
            rows[i] = {Bumper.at(hull, hull:across(-1, p[1]), p[2], behind), Bumper.at(hull, hull:across(-1, x), y, depth)}
            face[i] = rows[i][2]
        end
        body:grid(rows, color)
        body:fill(face, color)
    end
    frame(0.007, 0, rubber, 0.02, -0.006)
    frame(0, -0.005, lens, 0.04, -0.01)
end

return Bumper
