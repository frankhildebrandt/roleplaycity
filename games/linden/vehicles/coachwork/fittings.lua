local Ends = require("games.linden.vehicles.coachwork.ends")
local Outline = require("games.linden.vehicles.coachwork.outline")
local black, chrome, mirror, steel = 0x1a2023, 0x3dd9dedd, 0x93a9ae, 0x6f7679
-- Everything that is screwed on: mirrors, handles, strips, the tank flap, the vents and the exhaust.
local Fittings = {}

-- A housing with rounded corners that closes towards the front, and the glass in it.
local function looking(body)
    local m, g = body.shape.mirror, body.g
    local x, y, z = unpack(m)
    local rows, face = {}, {}
    local steps = {{0.10,0.5}, {0.095,0.72}, {0.075,0.93}, {0.045,1}, {0,1}, {0.002,0.88}}
    for k, step in ipairs(steps) do
        local w, h = m.width/2*step[2], m.height/2*step[2]
        local loop = Outline.round(Ends.box(x-w, y-h, x+w, y+h), 0, math.min(w,h)*0.55, 2, {1,1,1,1})
        for i, p in ipairs(loop) do
            rows[i] = rows[i] or {}
            rows[i][k] = {p[1], p[2], z - step[1]}
            if k == 1 then face[i] = rows[i][1] end
        end
    end
    local shell = m.painted and body.paint or black
    body:grid(rows, shell, true)
    body:fill(face, shell)
    local glass = {}
    for i, row in ipairs(rows) do glass[i] = row[#row] end
    body:fill(glass, mirror, true)
    for side = -1, 1, 2 do
        g:tube(side*(x-0.13),y-0.055,z-0.06, side*(x-0.04),y-0.02,z-0.05, 0.016,0.013,6,black)
    end
end

local function handles(body)
    local s = body.shape
    for _, h in ipairs(s.handles) do
        local y = s.grip
        body:block("wall", Ends.box(h[1], y-0.022, h[2], y+0.022), 0.012, 0.002, black)
        body:block("wall", Ends.box(h[1]+0.008, y+0.002, h[2]-0.008, y+0.018), 0.006, 0.014, chrome)
    end
end

-- A strip along the side that stops at every joint: below the crease in the colour of the roof, or bright along the sill.
local function stripe(body, flank)
    local rows, hull, s = {}, body.hull, body.shape.stripe
    local function flush()
        if #rows > 1 then body:grid(rows, s.color or body.top) end
        rows = {}
    end
    for _, column in ipairs(flank) do
        if column.sink > 0 or s.height and not column.door then flush()
        else
            local u = column.low[1] + (column.edge-column.low[1]) * (s.height and 0.1 or 0.72)
            local y = s.height or hull.crease(select(2, hull:plan(u))) - s.below
            local function at(h, depth) return hull:at("wall", u, y+h, depth) end
            rows[#rows+1] = body.near and {at(-0.0085,0.003), at(-0.0065,-0.006), at(0.0065,-0.006), at(0.0085,0.003)}
                or {at(-0.0085,-0.008), at(0.0085,-0.008)}
        end
    end
    flush()
end

-- The rubber that wipes the windows at the belt, or a bright strip.
local function belt(body)
    local s, hull, rows, count = body.shape, body.hull, {}, body:steps(12, 4)
    local from, to = s.doors[1].front[2] + 0.004, s.quarter[4] - s.rearlight.margins[2]
    for i = 0, count do
        local z = from + (to-from)*i/count
        local v = hull:locate(z, s.belt)
        local lift = body:steps(-0.004, -0.008)
        local lower, upper = hull:at("crown", z, 0.72, lift), hull:at("house", v, 0.02, lift)
        rows[i+1] = body.near and {hull:at("crown", z, 0.62, 0.001), lower, upper, hull:at("house", v, 0.028, 0.001)}
            or {lower, upper}
    end
    body:grid(rows, s.bright and chrome or black)
end

-- An air intake in the side between four places {Z, height}, with a painted blade along its rear edge.
local function gills(body)
    local a, b, c, d = unpack(body.shape.gills)
    body:block("wall", {a, b, c, d}, 0.02, 0.008, black)
    for i = 1, 3 do
        local t = i/4
        local x, y, u, v = a[1]+(d[1]-a[1])*t, a[2]+(d[2]-a[2])*t, b[1]+(c[1]-b[1])*t, b[2]+(c[2]-b[2])*t
        body:block("wall", {{x+0.02,y}, {u-0.01,v}, {u-0.01,v+0.012}, {x+0.02,y+0.012}}, 0.002, 0.013, 0x3d3a464d)
    end
    body:block("wall", {{b[1]-0.006,b[2]}, {b[1]+0.016,b[2]}, {c[1]+0.016,c[2]}, {c[1]-0.006,c[2]}}, 0.008, 0.02, body.paint)
end

-- A round flap on the right rear wing.
local function flap(body)
    local z, y, r = unpack(body.shape.flap)
    local function disc(radius, depth, color)
        local points = {}
        for i, p in ipairs(Outline.circle(z, y, radius, 18)) do points[i] = body.hull:at("wall", p[1], p[2], depth) end
        body:fill(points, color, false, true)
    end
    disc(r, -0.0008, black)
    disc(r-0.004, -0.0018, body.paint)
end

local function vents(body)
    local s = body.shape
    local z = (s.bonnet.rear + s.cabin.cowl)/2
    for i = 0, 5 do
        local x = 0.1 + i*0.075
        local y = body.hull:deck(x, s.bonnet.rear)[2] + 0.005
        for side = -1, 1, 2 do body.g:box(side*x, y, z-0.004, 0.054, 0.006, 0.02, black) end
    end
end

-- Plates hang on brackets, and stay light when the letters are too far away to be drawn.
local function plates(body)
    local s, g = body.spec, body.g
    if body.near then
        g:box(0, s.plateY, s.frontZ+0.012, 0.53, 0.122, 0.02, black)
        g:box(0, s.plateRear, s.rearZ-0.008, 0.53, 0.122, 0.014, black)
        g:box(0, s.plateRear+0.08, s.rearZ+0.006, 0.3, 0.02, 0.03, chrome)
    end
    g:box(0, s.plateY, s.frontZ+0.002, 0.52, 0.116, 0.004, 0xfff8de)
    g:box(0, s.plateRear, s.rearZ-0.001, 0.52, 0.116, 0.004, 0xfff8de)
end

-- The track of a sliding door behind its opening: the height and both ends.
local function track(body)
    local y, from, to = unpack(body.shape.track)
    local rows, count = {}, body:steps(8, 2)
    for i = 0, count do
        local function at(h, depth) return body.hull:at("wall", from + (to-from)*i/count, y+h, depth) end
        rows[i+1] = body.near and {at(-0.011,0.002), at(-0.009,-0.005), at(0.009,-0.005), at(0.011,0.002)}
            or {at(-0.011,-0.005), at(0.011,-0.005)}
    end
    body:grid(rows, black)
end

-- One tailpipe, or a second one on the other side.
local function exhaust(body)
    local s = body.shape
    local x, y = unpack(s.pipe)
    local z = s.pipe[3] or s.rear
    for side = s.twin and -1 or 1, 1, 2 do
        body.g:tube(side*x,y,z-0.6, side*x,y,z, 0.023,0.023,10,steel)
        body.g:tube(side*x,y,z-0.001, side*x,y,z+0.001, 0.019,0.019,10,0x0c1013)
    end
end

function Fittings.build(body, flank)
    if body.shape.stripe then stripe(body, flank) end
    plates(body)
    if not body.shape.soft then belt(body) end
    if body.shape.track then track(body) end
    if not body.near then
        local m = body.shape.mirror
        for side = -1, 1, 2 do body.g:box(side*m[1], m[2], m[3]-0.05, m.width, m.height, 0.09, m.painted and body.paint or black) end
        return
    end
    looking(body)
    handles(body)
    flap(body)
    if body.shape.gills then gills(body) end
    vents(body)
    if not (body.shape.electric or body.shape.stern) then exhaust(body) end
end

return Fittings
