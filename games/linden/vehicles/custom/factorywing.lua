local Loft = require("games.linden.vehicles.custom.loft")
local Wing = require("games.linden.vehicles.custom.wing")
local carbon = 0x3d171e24
-- The places along half the span that each level draws.
local shares = {[0] = {0,0.25,0.42,0.62,0.85,1}, {0,0.42,1}, {0,1}}

-- A plate that closes the blade at its end, pointed in front and cut upright behind.
local function ending(g, s, tint)
    local x, y, z, c = s.half, s.y, s.z, s.chord
    Loft.plate(g, x, 0.014, {
        {{y+0.02,z-0.75*c}, {y-0.02,z-0.72*c}}, {{y+0.045,z-0.35*c}, {y-0.075,z-0.35*c}},
        {{y+0.07,z+0.1*c}, {y-0.12,z+0.15*c}}, {{y+0.1,z+0.6*c}, {y-0.15,z+0.72*c}},
    }, tint)
end

-- A stilt that leans back from the tail and holds the blade from above, which keeps the air below it clean.
local function stilt(g, s, level)
    local x, y, z = unpack(s.foot)
    local top, lead = s.y + 0.07, s.z - 0.5*s.chord
    local outline = {
        {{y-0.05,z-0.13}, {y-0.05,z+0.07}}, {{y,z-0.12}, {y,z+0.05}},
        {{y+0.55*(top-y),lead-0.13}, {y+0.5*(top-y),lead-0.04}},
        {{top-0.03,lead-0.075}, {s.y+0.015,lead-0.02}}, {{top-0.004,lead-0.02}, {top-0.035,lead+0.01}},
        {{top,lead+0.25*s.chord}, {s.y+0.015,lead+0.25*s.chord}}, {{top-0.03,lead+0.6*s.chord}, {s.y+0.015,lead+0.62*s.chord}},
    }
    Loft.plate(g, x, 0.03, Loft.thin(outline, level, {1,3,7}), carbon)
end

-- The wing a model leaves the factory with, as its "wing" says: height and place of the blade, half its span, its chord
-- and the foot of the stilts. The blade dips in the middle. A spoiler of the workshop takes its place.
return function(g, spec, level, fit, tint)
    local s = spec.coach and spec.coach.wing
    if not s or fit.spoiler ~= 0 then return end
    local first, rings = g:triangles(), {}
    for _, share in ipairs(shares[level]) do
        rings[#rings+1] = Wing.ring(share*s.half, s.y - s.dip*(1 - share*share*(3 - 2*share)), s.z, s.chord, 0, carbon,
            level == 0 and Wing.raced or Wing.plain)
    end
    if level == 0 then
        for _, ring in ipairs(rings) do
            for i = 7, 8 do ring[i].colour = s.edge end
        end
    end
    Wing.span(g, rings)
    ending(g, s, tint)
    stilt(g, s, level)
    g:smooth(36, first)
end
