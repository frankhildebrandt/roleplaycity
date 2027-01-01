local Ends = require("games.linden.vehicles.coachwork.ends")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Outline = require("games.linden.vehicles.coachwork.outline")
local black, chrome, mirror, steel = 0x1a2023, 0xc9ced0, 0x93a9ae, 0x6f7679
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
        local loop = Outline.round(Ends.box(x-w, y-h, x+w, y+h), 0, math.min(w,h)*0.55, 3, {1,1,1,1})
        for i, p in ipairs(loop) do
            rows[i] = rows[i] or {}
            rows[i][k] = {p[1], p[2], z - step[1]}
            if k == 1 then face[i] = rows[i][1] end
        end
    end
    body:grid(rows, black, true)
    body:fill(face, black)
    local glass = {}
    for i, row in ipairs(rows) do glass[i] = row[#row] end
    body:fill(glass, mirror, true)
    for side = -1, 1, 2 do
        g:tube(side*(x-0.13),y-0.055,z-0.06, side*(x-0.04),y-0.02,z-0.05, 0.016,0.013,8,black)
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

-- A strip below the crease in the colour of the roof. It stops at every joint.
local function stripe(body, flank)
    local rows, hull = {}, body.hull
    local function flush()
        if #rows > 1 then body:grid(rows, body.top) end
        rows = {}
    end
    for _, column in ipairs(flank) do
        if column.sink > 0 then flush()
        else
            local u = column.low[1] + (column.edge-column.low[1])*0.72
            local y = hull.crease(select(2, hull:plan(u))) - 0.032
            local function at(h, depth) return hull:at("wall", u, y+h, depth) end
            rows[#rows+1] = {at(-0.0085,0.001), at(-0.0065,-0.0035), at(0.0065,-0.0035), at(0.0085,0.001)}
        end
    end
    flush()
end

-- The rubber that wipes the windows at the belt.
local function belt(body)
    local s, hull, rows, count = body.shape, body.hull, {}, body:steps(16, 4)
    local from, to = s.doors[1].front[2] + 0.004, s.quarter[4] - s.rearlight.margins[2]
    for i = 0, count do
        local z = from + (to-from)*i/count
        local v = hull:locate(z, s.belt)
        rows[i+1] = {hull:at("crown", z, 0.62, 0.001), hull:at("crown", z, 0.72, -0.004),
                     hull:at("house", v, 0.014, -0.004), hull:at("house", v, 0.02, 0.001)}
    end
    body:grid(rows, black)
end

-- A round flap on the right rear wing.
local function flap(body)
    local z, y, r = unpack(body.shape.flap)
    local function disc(radius, depth, color)
        local points = {}
        for i, p in ipairs(Outline.circle(z, y, radius, 18)) do points[i] = body.hull:at("wall", p[1], p[2], depth) end
        body:fill(points, color, false, true)
    end
    disc(r, -0.0008, Joint.color)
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

-- Plates hang on brackets, so they stay in place when a lamp or a letter is too far away to be drawn.
local function plates(body)
    local s, g = body.spec, body.g
    g:box(0, s.plateY, s.frontZ+0.012, 0.53, 0.122, 0.02, black)
    g:box(0, s.plateRear, s.rearZ-0.008, 0.53, 0.122, 0.014, black)
    g:box(0, s.plateRear+0.08, s.rearZ+0.006, 0.3, 0.02, 0.03, chrome)
    if body.near then return end
    g:box(0, s.plateY, s.frontZ+0.002, 0.52, 0.116, 0.004, 0xfff8de)
    g:box(0, s.plateRear, s.rearZ-0.001, 0.52, 0.116, 0.004, 0xfff8de)
end

function Fittings.build(body, flank)
    stripe(body, flank)
    plates(body)
    belt(body)
    if not body.near then
        local m = body.shape.mirror
        for side = -1, 1, 2 do body.g:box(side*m[1], m[2], m[3]-0.05, m.width, m.height, 0.09, black) end
        return
    end
    looking(body)
    handles(body)
    flap(body)
    vents(body)
    body.g:tube(0.52,0.205,1.3, 0.52,0.205,1.9, 0.023,0.023,10,steel)
    body.g:tube(0.52,0.205,1.899, 0.52,0.205,1.901, 0.019,0.019,10,0x0c1013)
end

return Fittings
