local Body = require("games.linden.vehicles.coachwork.body")
local Bumper = require("games.linden.vehicles.coachwork.bumper")
local Ends = require("games.linden.vehicles.coachwork.ends")
local Open = require("games.linden.vehicles.coachwork.open")
local coachwork = require("games.linden.vehicles.coachwork")

local function middle(field)
    local x, y = 0, 0
    for _, p in ipairs(Ends.corners(field)) do x, y = x + p[1]/4, y + p[2]/4 end
    return x, y
end

-- Where a field lies on the nose (-1) or the tail (1), on the wing or on the bumper there, as x, y, z, width and height.
local function place(hull, sign, field, bumper, surface)
    local corners = Ends.corners(field)
    local x, y = middle(corners)
    local u = hull:across(sign, x)
    local p = bumper and Bumper.at(hull, u, y, -0.01) or hull:at(surface or "wall", u, y, -0.004)
    return {p[1], surface and p[2] or y, p[3], corners[2][1]-corners[1][1], corners[3][2]-corners[2][2]}
end

-- Complete a car whose "coach" names its curves: the mounts of lights, plates and door lettering follow the metal, and
-- "build" draws it. A second colour goes to the roof, which folds on a car with a "soft" top.
return function(s)
    local c, hull = s.coach, Body.hull(s)
    local lamp, first, last = c.headlamp, c.doors[1], c.doors[#c.doors]
    local unit = lamp.units and lamp.units[1] or {lamp.x, lamp.y}
    local surface = lamp.wing and "wing"
    local p = hull:at(surface or "wall", hull:across(-1, unit[1]), unit[2], 0.002)
    s.lightX, s.lightY, s.lightZ = surface and p[1] or unit[1], surface and p[2] or unit[2], p[3]
    s.tailX, s.tailY, s.tailZ = unpack(place(hull, 1, c.taillamp.red))
    s.indicators = {place(hull, -1, lamp.amber or c.bumper.indicator, not lamp.amber, surface), place(hull, 1, c.taillamp.amber)}
    s.frontZ = Bumper.at(hull, hull:across(-1, 0), s.plateY, 0)[3] - 0.006
    s.rearZ = hull:wall(hull:across(1, 0), s.plateRear)[3] + 0.004
    if c.soft then s.roof = Open.roof(s)
    else
        s.roofZ = s.roofZ or 0.3
        s.roofY = hull:roof(0, s.roofZ)[2]
    end
    s.arch = s.radius + 0.086
    s.stripeX, s.stripeY, s.stripeZ = c.width, s.radius + 0.206, s.stripeZ or 0
    s.stripeLength = s.stripeLength or 2*math.min(-first.front[1], last.rear[1]) - 0.06
    function s.build(g, level, paint, accent)
        paint = paint or s.paint
        coachwork(g, s, level, paint, accent or s.accent or paint)
    end
    return s
end
