local Loft = require("games.linden.vehicles.custom.loft")
local Wing = require("games.linden.vehicles.custom.wing")
local quad = require("games.linden.vehicles.surfaces").quad
local carbon = 0x3d171e24

-- A flat panel that shows both sides, which is enough from some distance.
local function panel(g, a, b, c, d)
    Loft.face(g, a, b, c, d, carbon)
    Loft.face(g, d, c, b, a, carbon)
end

-- A dark plate that closes the blade at its end, cut clean and no longer than the blade. A narrow rim on top of it and
-- behind it wears the colour of the edge.
local function ending(g, s, level)
    local x, y, z, c = s.half, s.y, s.z, s.chord
    local front, back, high, low = z - 0.6*c, z + 0.62*c, y + 0.055, y - 0.11
    if level > 0 then return panel(g, {x,y-0.03,front}, {x,y+0.02,front}, {x,high,back}, {x,low,back}) end
    Loft.plate(g, x, 0.014, {{{y+0.02,front}, {y-0.03,front+0.03}}, {{high,z}, {low,z}}, {{high,back}, {low,back}}}, carbon)
    Loft.plate(g, x, 0.018, {{{y+0.028,front}, {y+0.02,front}}, {{high+0.008,z}, {high,z}}, {{high+0.008,back+0.008}, {high,back+0.008}}}, s.edge)
    Loft.plate(g, x, 0.018, {{{high,back}, {low,back}}, {{high,back+0.008}, {low,back+0.008}}}, s.edge)
end

-- A stilt that leans back from the tail and holds the blade from above, which keeps the air below it clean.
local function stilt(g, s, level)
    local x, y, z = unpack(s.foot)
    local top, lead = s.y + 0.07, s.z - 0.5*s.chord
    if level > 0 then return panel(g, {x,y,z-0.12}, {x,s.y,lead-0.03}, {x,s.y,lead+0.15}, {x,y,z+0.05}) end
    Loft.plate(g, x, 0.03, {
        {{y-0.05,z-0.13}, {y-0.05,z+0.07}}, {{y,z-0.12}, {y,z+0.05}},
        {{y+0.55*(top-y),lead-0.13}, {y+0.5*(top-y),lead-0.04}},
        {{top-0.03,lead-0.075}, {s.y+0.015,lead-0.02}}, {{top-0.004,lead-0.02}, {top-0.035,lead+0.01}},
        {{top,lead+0.25*s.chord}, {s.y+0.015,lead+0.25*s.chord}}, {{top-0.03,lead+0.6*s.chord}, {s.y+0.015,lead+0.62*s.chord}},
    }, carbon)
end

-- From far away the blade is flat as well.
local function flat(g, s)
    local y, z, c = s.y, s.z, s.chord
    local a, b = {s.half,y,z-0.5*c}, {s.half,y+0.16*c,z+0.5*c}
    local p, q = {-a[1],a[2],a[3]}, {-b[1],b[2],b[3]}
    quad(g, a, p, q, b, carbon)
    quad(g, b, q, p, a, carbon)
end

-- The blade runs straight across the car. Its rear edge wears the colour of the edge.
local function blade(g, s, level)
    local rings = {}
    for i, x in ipairs({0, s.half}) do
        rings[i] = Wing.ring(x, s.y, s.z, s.chord, 0, carbon, level == 0 and Wing.raced or Wing.plain)
        if level == 0 then rings[i][7].colour, rings[i][8].colour = s.edge, s.edge end
    end
    Wing.span(g, rings)
end

-- The wing a model leaves the factory with, as its "wing" says: height and place of the blade, half its span, its chord,
-- the colour of its edges and the foot of the stilts. A spoiler of the workshop takes its place.
return function(g, spec, level, fit)
    local s = spec.coach and spec.coach.wing
    if not s or fit.spoiler ~= 0 then return end
    local first = g:triangles()
    if level == 2 then flat(g, s) else blade(g, s, level) end
    ending(g, s, level)
    stilt(g, s, level)
    g:smooth(36, first)
end
