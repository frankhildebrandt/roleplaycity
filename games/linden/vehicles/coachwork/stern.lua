local Ends = require("games.linden.vehicles.coachwork.ends")
local Loft = require("games.linden.vehicles.custom.loft")
local dark, carbon, rubber, rib, satin, soot = 0x0d1215, 0x3d1b2227, 0x171d20, 0x3d2c373d, 0x3d8f989c, 0x0c1013
local red, amber, white = 0xa81f19, 0xe58420, 0xdcdad2
-- The open tail of a sports car from top to bottom: a dark recess with lamps like blades in front of it, a painted bar,
-- a dark panel for the plate and the tailpipes, and a diffuser between both corners. The fields share ten steps across
-- the tail, of which eight belong to the diffuser. A "lid" of the lamps joins both sides in one red
-- band, "panel" is the dark ground of its outer ends. A "skirt" leads the dark sill around the corner to the diffuser.
local Stern = {}

-- A dark field with a rubber edge below the metal. "lower" and "upper" bound the field around it, "side" ends it after
-- so many steps.
local function recess(body, m, lower, upper, side, steps)
    local at = Ends.opening(body, 1, Ends.box(0, lower, side, upper),
        {corners = m.corners, radius = m.round, pieces = {steps,2,steps,2}, far = {2,1,2,1}}, true)
    Ends.ring(body, 1, {at(0, 0), at(0.004, 0.004), at(0.008, m.depth)}, rubber)
    Ends.patch(body, 1, m.corners, m.depth, dark)
    if not body.near then return end
    for _, y in ipairs(m.ribs or {}) do Ends.rib(body, 1, m.reach, y, 0.0035, m.depth, rib) end
end

local function lamps(body, depth)
    local s = body.shape.taillamp
    if s.panel then Ends.lens(body, 1, s.panel, 0.002, rubber) end
    for _, lens in ipairs({{s.red, red}, {s.amber, amber}, {s.white, white}}) do
        Ends.lens(body, 1, lens[1], 0.006, lens[2], depth)
    end
    if s.lid then Ends.lens(body, 1, s.lid, 0.006, red, depth) end
end

-- The roof of the diffuser at a part of its length, as Y and Z.
local function slope(body, t)
    local s, d = body.shape, body.shape.stern.diffuser
    local rear = body.hull:wall(body.hull:across(1, 0), s.stern.low)[3] - 0.004
    return s.low + (s.stern.low - s.low) * t*(0.35 + 0.65*t), d.from + (rear-d.from)*t
end

-- The ramp rises behind the rear wheels between two walls. Upright fins hang below it and end before the corners do.
local function diffuser(body)
    local s, hull, d = body.shape, body.hull, body.shape.stern.diffuser
    local side, count = hull:wall(hull:across(1, d.half), s.low), body:steps(6, 1)
    local ramp, wall = {}, {}
    for i = 0, count do
        local y, z = slope(body, i/count)
        local back = z + (side[3] - z) * math.max(0, i/count - 0.5) * 2
        ramp[i+1] = {{0,y,z}, {side[1],y,back}}
        wall[i+1] = {{side[1],s.low,back}, {side[1],y,back}}
    end
    body:grid(ramp, carbon)
    body:grid(wall, carbon, true)
    for _, x in ipairs(body.near and d.fins or {}) do
        local pairs = {}
        for i, t in ipairs({0.3, 0.55, 0.8, 0.96}) do
            local y, z = slope(body, t)
            pairs[i] = {{y + 0.004, z}, {s.low - d.deep*t, z + 0.03*(t-0.3)}}
        end
        Loft.plate(body.g, x, 0.012, pairs, carbon)
    end
end

local function pipes(body)
    local x, y = unpack(body.shape.pipe)
    local z = body.hull:wall(body.hull:across(1, x), y)[3]
    for side = -1, 1, 2 do
        body.g:tube(side*x,y,z-0.14, side*x,y,z+0.022, 0.05,0.053,18,satin)
        body.g:tube(side*x,y,z+0.0215, side*x,y,z+0.0235, 0.046,0.046,18,soot)
    end
end

function Stern.build(body)
    local s, hull = body.shape.stern, body.hull
    recess(body, s.recess, s.bar, hull.top(body.shape.rear), hull.reach, 10)
    recess(body, s.panel, s.low, s.bar, s.diffuser.half, 8)
    local low, sill = body.shape.low, s.skirt and body.shape.sill
    local rows = Ends.spread(sill or low, s.bar, body:steps(5, 1))
    if sill then table.insert(rows, 1, low) end
    Ends.plate(body, 1, Ends.spread(s.diffuser.half, hull.reach, body:steps(2, 1)), rows, sill and function(_, k) return k == 1 and body.plastic or body.paint end)
    lamps(body, s.recess.depth)
    diffuser(body)
    if body.near then pipes(body) end
end

return Stern
