local Bed = require("games.linden.vehicles.coachwork.bed")
local Body = require("games.linden.vehicles.coachwork.body")
local Bumper = require("games.linden.vehicles.coachwork.bumper")
local Visor = require("games.linden.vehicles.coachwork.visor")
local Tailpipe = require("games.linden.vehicles.custom.tailpipe")
-- The sheet metal height at which the skin of a kit closes, above the lower edge of the body.
local close = 0.045
-- How far tailpipes look out behind the bumper.
local beyond = 0.02

-- The rear edge of the boot, the bed or the roof from the middle to the right corner, on the crest of its curve or where a
-- visor starts.
local function edge(hull)
    local points = {}
    if hull.shape.boot then
        local share, lift = 0.6, 0
        if hull.shape.bed then share, lift = 1, Bed.lift end
        for i, way in ipairs({0, 0.6*hull.flat, hull.flat, hull.flat + 0.27*hull.bend, hull.flat + 0.54*hull.bend}) do
            points[i] = hull:at("crown", hull:across(1, way), share, -lift)
        end
        return points
    end
    for i, v in ipairs({5, 4.4, 4, 3.75, 3.5}) do points[i] = hull:brow(v, hull.shape.visor and Visor.root or 0.5) end
    return points
end

-- The lower edge of the body from the middle of the nose to the middle of the tail. It keeps the width of the metal
-- just above, so nothing shows between a kit and the body. Deep bumpers and cladding stand in front of it.
local function skirt(hull)
    local s, points = hull.shape, {}
    local function add(u, gap)
        local b, y = s.bumper, s.low + close
        local deep = b.face and b.low <= y and y <= b.high and (u < b.front or u > b.rear)
        local plastic = s.cladding and math.abs(u) < hull.axle - s.arch.radius + 1e-6 and -s.cladding.out
        local p = deep and Bumper.at(hull, u, y, b.tuck) or hull:at("wall", u, y, plastic)
        points[#points+1] = {p[1], s.low, p[3], gap = gap}
    end
    local function corner(sign, t) return (sign < 0 and hull.fore or hull.aft) + sign*hull.bend*t end
    local front, rear = s.arch.radius - hull.axle, hull.axle - s.arch.radius
    for _, x in ipairs({0, 0.4, 0.6}) do add(hull:across(-1, x)) end
    for _, t in ipairs({1, 0.67, 0.33, 0}) do add(corner(-1, t)) end
    add(-hull.axle - s.arch.radius, true)
    for _, z in ipairs({front, s.doors[1].front[1], 0, s.doors[#s.doors].rear[1]}) do add(z) end
    add(rear, true)
    add(hull.axle + s.arch.radius)
    for _, t in ipairs({0, 0.33, 0.67, 1}) do add(corner(1, t)) end
    for _, x in ipairs({0.6, 0.4, 0}) do add(hull:across(1, x)) end
    return points
end

-- Where the parts of the workshop meet a body with "coach" curves, in the form of custom/mounts.lua.
return function(spec)
    local hull, s = Body.hull(spec), spec.coach
    local bumper = (s.bumper.low + s.bumper.high) / 2
    local face = s.stern and hull:wall(hull:across(1, s.pipe[1]), s.pipe[2])[3] or Bumper.at(hull, hull:across(1, 0), bumper, 0)[3]
    local function arch(sign) return hull:wall(sign*hull.axle, hull.hub + s.arch.radius)[1] end
    return {
        edge = edge(hull), skirt = skirt(hull), arch = {arch(-1), arch(1)},
        bed = s.bed and hull:deck(0, s.bed.rear)[2] - s.bed.floor, ends = face + beyond - Tailpipe.reach, pipe = s.pipe,
        diffuser = s.stern and hull:wall(hull:across(1, s.stern.diffuser.half), s.low)[1],
    }
end
