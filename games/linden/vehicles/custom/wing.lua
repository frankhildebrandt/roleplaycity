local Loft = require("games.linden.vehicles.custom.loft")
local carbon = 0x3d171e24
local Wing = {}

-- An aerofoil that pushes down: a hollow top and a curved underside, in shares of the chord. It runs from the leading
-- edge over the top to the trailing edge and back.
local foil = {{0,0}, {0.05,0.03}, {0.2,0.035}, {0.5,0.045}, {0.8,0.09}, {1,0.16}, {1.005,0.145}, {0.8,0.03}, {0.5,-0.05},
              {0.25,-0.075}, {0.07,-0.045}, {0,0}}
-- The same with an upright strip along its trailing edge.
local raced = {{0,0}, {0.05,0.03}, {0.2,0.035}, {0.5,0.045}, {0.8,0.09}, {0.98,0.155}, {0.985,0.225}, {1.01,0.225},
               {1.005,0.145}, {0.8,0.03}, {0.5,-0.05}, {0.25,-0.075}, {0.07,-0.045}, {0,0}}
local plain = {{0,0.01}, {0.5,0.045}, {1,0.16}, {0.4,-0.07}, {0,0.01}}

-- The section at a place, raised by "lean" from the horizontal towards the side, so a bow can turn down into a leg.
local function ring(x, y, z, chord, lean, colour, profile)
    local rows, c, s = {}, math.cos(lean), math.sin(lean)
    for i, p in ipairs(profile) do
        local out, up = (p[1]-0.5)*chord, p[2]*chord
        rows[i] = {x + up*s, y + up*c, z + out, colour = colour}
    end
    return rows
end

local function span(g, rings)
    for i = 2, #rings do Loft.skin(g, rings[i-1], rings[i], true) end
end

-- A bow whose ends turn down and stand on the boot lid.
function Wing.bow(g, mount, level, tint)
    local edge = mount.edge
    local foot, half = edge[#edge], edge[#edge][1] - 0.03
    local y, z, high = edge[1][2], edge[1][3]-0.07, 0.185
    local rings = {}
    for _, p in ipairs({{0,1,0.19,0}, {0.45,0.99,0.19,0}, {0.78,0.95,0.195,0.12}, {0.91,0.86,0.205,0.5}, {0.975,0.66,0.22,1},
                        {1,0.38,0.235,1.3}, {1.01,-0.25,0.25,1.45}}) do
        local drop = (edge[1][2]-foot[2])*p[1]^4
        rings[#rings+1] = ring(p[1]*half, y + p[2]*high - drop, z - (edge[1][3]-foot[3])*p[1]^4, p[3], p[4], tint, level == 0 and foil or plain)
    end
    if level == 2 then rings = {rings[1], rings[3], rings[7]} end
    span(g, rings)
end

-- From a distance a straight strut is enough.
local function strut(g, x, y, z, high, back, deep)
    Loft.plate(g, x, 0.03, {{{y-deep,z-0.11}, {y-deep,z+0.01}}, {{y+high,z-0.06+back}, {y+high,z+0.05+back}}}, carbon)
end

-- An upright that widens towards its foot. It meets the blade from below, "back" behind its foot. "deep" is the part
-- below the edge, which ends under the boot lid or on the load bed of a pickup.
local function stand(g, x, y, z, high, back, deep)
    Loft.plate(g, x, 0.014, {
        {{y-deep,z-0.12}, {y-deep,z+0.02}}, {{y-0.02,z-0.12}, {y-0.02,z+0.02}},
        {{y+0.3*high,z-0.10+0.2*back}, {y+0.3*high,z+0.015+0.3*back}},
        {{y+0.75*high,z-0.055+0.8*back}, {y+0.75*high,z+0.035+0.8*back}},
        {{y+high-0.01,z-0.06+back}, {y+high+0.005,z+0.055+back}},
    }, carbon)
end

-- A neck that rises in front of the blade and holds it from above, which leaves its underside clean.
local function neck(g, x, y, z, high, back, deep, chord)
    local top, lead = y + high + 0.075, z + back - 0.5*chord
    local foot = lead - 0.3*back
    Loft.plate(g, x, 0.014, {
        {{y-deep,foot-0.12}, {y-deep,foot+0.05}}, {{y-0.02,foot-0.11}, {y-0.02,foot+0.05}},
        {{y+0.25*high,foot-0.12}, {y+0.25*high,foot-0.01}},
        {{y+0.65*high,lead-0.13}, {y+0.65*high,lead-0.055}}, {{top-0.03,lead-0.115}, {y+high+0.015,lead-0.05}},
        {{top,lead-0.055}, {top-0.035,lead-0.015}}, {{top+0.002,lead+0.4*chord}, {y+high+0.01,lead+0.4*chord}},
        {{top-0.02,lead+0.72*chord}, {y+high+0.014,lead+0.72*chord}},
    }, carbon)
end

-- A plate at the end of the blade with a cut corner in front and a step behind.
local function plate(g, x, y, z, chord, tint)
    Loft.plate(g, x, 0.012, {
        {{y+0.035,z-0.56*chord}, {y-0.045,z-0.52*chord}}, {{y+0.062,z-0.40*chord}, {y-0.085,z-0.36*chord}},
        {{y+0.078,z+0.20*chord}, {y-0.085,z+0.25*chord}}, {{y+0.088,z+0.58*chord}, {y-0.035,z+0.53*chord}},
    }, tint)
end

-- A plate that hangs below the blade and sweeps back, so the flow under it stays clean up to the end.
local function fin(g, x, y, z, chord, tint)
    Loft.plate(g, x, 0.012, {
        {{y+0.018,z-0.56*chord}, {y-0.03,z-0.50*chord}}, {{y+0.03,z-0.20*chord}, {y-0.11,z-0.06*chord}},
        {{y+0.045,z+0.25*chord}, {y-0.135,z+0.42*chord}}, {{y+0.062,z+0.56*chord}, {y-0.105,z+0.72*chord}},
    }, tint)
end

-- The racing blade sags in the middle between its ends.
local function sag(share)
    return 0.045*share*share*(3 - 2*share)
end

-- Over a boot the racing wing stands free. On a hatchback it sits lower and reaches back over the edge of the roof.
function Wing.race(g, mount, level, tint, hatch, swan)
    local edge = mount.edge
    local y, z, half = edge[1][2], edge[1][3] - 0.05, edge[#edge][1] + (hatch and -0.02 or 0.02)
    local high, chord, back = hatch and 0.10 or 0.25, hatch and 0.22 or swan and 0.27 or 0.25, hatch and 0.11 or 0
    local top, rear, rings = y + high, z + back, {}
    for _, share in ipairs(level == 0 and {0,0.2,0.42,0.6,0.8,1} or {0,0.42,1}) do
        rings[#rings+1] = ring(share*half, top + sag(share), rear, chord, 0, carbon, level == 0 and raced or plain)
    end
    span(g, rings)
    local ending = swan and fin or plate
    ending(g, half, top + sag(1) + 0.005, rear, chord, tint)
    local hold = level == 2 and strut or swan and neck or stand
    hold(g, 0.42*half, y, z, high + sag(0.42), back, mount.bed or 0.05, chord)
end

-- The factory wing of a model is made of the same pieces, see factorywing.lua.
Wing.ring, Wing.span, Wing.raced, Wing.plain = ring, span, raced, plain

return Wing
