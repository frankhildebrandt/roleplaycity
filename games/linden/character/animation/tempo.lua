local Walks = require("games.linden.character.animation.walks")
local Tempo = {}
local min, max, exp = math.min, math.max, math.exp

-- Shape of a stride from standing to sprinting, for a leg of 0.88 m. Lengths are in metres, angles in radians.
-- Phases are shares of a full cycle, which starts as the left heel lands. The walking and jogging columns were
-- fitted to averaged human hip, knee and sole angles, the faster ones continue their trend.
local speeds = {0, 1.55, 3.25, 5.80, 7.60}
local neutral = {
    stride  = {0.70, 1.52, 2.32, 3.62, 4.25},      -- length of one full cycle
    contact = {0.64, 0.60, 0.345, 0.265, 0.228},   -- share of the cycle with a foot on the ground
    lead    = {0.36, 0.34, 0.365, 0.355, 0.355},   -- share of the contact ahead of the hip
    lift    = {0.035, 0.105, 0.373, 0.505, 0.54},  -- height of the returning foot
    crest   = {0.50, 0.195, 0.425, 0.437, 0.45},   -- share of the swing at which it is highest
    arch    = {1.3, 1.6, 2.3, 2.2, 2.1},           -- narrowness of the arc
    leave   = {0, 0.62, 0.17, 0.38, 0.47},         -- forward speed of the foot as it leaves and as it lands
    impact  = {0, 0, 0.83, 0.80, 0.83},
    droop   = {-0.10, -0.30, -0.43, -0.50, -0.57}, -- ankle angle of the airborne foot
    heel    = {0, 0.42, 0.24, 0.14, 0.04},         -- angle of the sole as it lands and leaves
    toe     = {0, 1.16, 1.02, 1.15, 1.20},
    rise    = {0.50, 0.52, 0.25, 0.265, 0.27},     -- moment of the contact at which the heel leaves
    sink    = {-0.002, 0.030, 0.036, 0.055, 0.063},
    bounce  = {0, 0.020, 0.021, 0.024, 0.022},
    apex    = {0.28, 0.25, 0.345, 0.345, 0.33},    -- phase of the highest hips
    track   = {0.130, 0.048, 0.036, 0.026, 0.020}, -- half the distance between both lines of footprints
    splay   = {0.13, 0.09, 0.06, 0.04, 0.03},
    turn    = {0, 0.115, 0.12, 0.14, 0.15},        -- pelvis yaw and its drop on the free side
    list    = {0, 0.080, 0.070, 0.065, 0.060},
    lean    = {0, -0.055, -0.10, -0.15, -0.19},
    slouch  = {0, 0, 0, 0, 0},                     -- roundness of the upper back
    twist   = {0, 0.075, 0.15, 0.20, 0.23},        -- shoulders against the hips
    sway    = {0, 0.022, 0.018, 0.015, 0.012},
    nod     = {0, 0.006, 0.010, 0.010, 0.010},
    swing   = {0, 0.32, 0.44, 0.62, 0.82},         -- upper arm, with its mean carried further back when running
    back    = {0, -0.02, -0.20, -0.24, -0.20},
    elbow   = {0, 0.12, 1.08, 1.18, 1.22},
    pump    = {0, 0.10, 0.16, 0.24, 0.34},
    flare   = {0, 0.02, 0.13, 0.15, 0.13},
    cross   = {0, 0.04, 0.16, 0.18, 0.12},
    lag     = {0.30, 0.30, 0.20, 0.14, 0.10},
    fist    = {0, 0.05, 0.42, 0.52, 0.30},
}
local influence = {0.55, 1, 0.85, 0.55, 0.35}

-- Fold each style into its own table once, so blending a stride costs the same for all of them.
local names, styles = {}, {}
for name in pairs(neutral) do names[#names + 1] = name end
table.sort(names)
for i, walk in ipairs(Walks) do
    styles[i] = {}
    for _, name in ipairs(names) do
        local row = {}
        for k, value in ipairs(neutral[name]) do
            local weight = influence[k]
            row[k] = value * (1 + ((walk.times[name] or 1) - 1) * weight) + (walk.plus[name] or 0) * weight
        end
        styles[i][name] = row
    end
end

-- Follow speed and style without steps. A long gap adopts them at once.
function Tempo.update(now, speed, style, dt)
    local shape = styles[style] or styles[1]
    local k = 1
    while k < #speeds - 1 and speed > speeds[k + 1] do k = k + 1 end
    local t = max(0, min(1.15, (speed - speeds[k]) / (speeds[k + 1] - speeds[k])))
    local follow = (dt >= 0.25 or not now.stride) and 1 or 1 - exp(-9 * dt)
    for i = 1, #names do
        local name = names[i]
        local row = shape[name]
        local goal = row[k] + (row[k + 1] - row[k]) * t
        now[name] = follow == 1 and goal or now[name] + (goal - now[name]) * follow
    end
    return now
end

return Tempo
