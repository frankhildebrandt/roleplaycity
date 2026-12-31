local Walks = require("games.linden.character.animation.walks")
local Tempo = {}
local min, max, exp = math.min, math.max, math.exp

-- Shape of a stride from standing to sprinting, for a leg of 0.88 m. Lengths are in metres, angles in radians.
-- Phases are shares of a full cycle, which starts as the left heel lands. The walking and jogging columns were
-- fitted to averaged human hip, knee and sole angles, the faster ones continue their trend.
local speeds = {0, 1.55, 3.25, 5.80, 7.60}
local neutral = {
    stride  = {0.7, 1.56, 2.36, 3.62, 4.25},       -- length of one full cycle
    contact = {0.64, 0.6, 0.315, 0.246, 0.22},     -- share of the cycle with a foot on the ground
    lead    = {0.36, 0.412, 0.33, 0.36, 0.365},    -- share of the contact ahead of the hip
    lift    = {0.035, 0.096, 0.352, 0.494, 0.526}, -- height of the returning foot
    crest   = {0.5, 0.41, 0.499, 0.485, 0.488},    -- share of the swing at which it is highest
    arch    = {1.3, 2.5, 2.3, 2.2, 2.1},           -- narrowness of the arc
    leave   = {0, 0.73, 0.18, 0.315, 0.4},         -- forward speed of the foot as it leaves and as it lands
    impact  = {0, 0.176, 1.028, 0.891, 0.825},
    droop   = {-0.1, -0.47, -0.59, -0.6, -0.6},    -- ankle angle of the airborne foot
    heel    = {0, 0.38, 0.24, 0.14, 0.04},         -- angle of the sole as it lands and leaves
    toe     = {0, 1.12, 1.08, 1.20, 1.18},
    rise    = {0.5, 0.366, 0.297, 0.45, 0.44},     -- moment of the contact at which the heel leaves
    snap    = {2.4, 3.84, 2.4, 2.4, 2.4},          -- how late the heel rises fastest
    loose   = {0.16, 0.36, 0.16, 0.16, 0.16},      -- share of the swing until the ankle hangs freely
    sink    = {-0.002, 0.030, 0.044, 0.068, 0.082}, -- how far the hips settle below a straight leg, and their rise
    bounce  = {0, 0.015, 0.043, 0.036, 0.03},
    apex    = {0.28, 0.272, 0.38, 0.375, 0.37},    -- phase of the highest hips
    track   = {0.130, 0.053, 0.036, 0.026, 0.020}, -- half the distance between both lines of footprints
    splay   = {0.13, 0.09, 0.06, 0.04, 0.03},
    side    = {0, 0.018, 0, 0, 0},                 -- hips carried over the standing foot
    turn    = {0, 0.105, 0.095, 0.10, 0.11},       -- pelvis yaw and its drop on the free side
    list    = {0, 0.092, 0.068, 0.095, 0.085},
    lean    = {0, -0.045, -0.24, -0.27, -0.31},
    pulse   = {0, 0.004, 0.038, 0.034, 0.030},     -- extra bend of the trunk over the standing leg
    slouch  = {0, 0, 0, 0, 0},                     -- roundness of the upper back
    twist   = {0, 0.055, 0.170, 0.165, 0.18},      -- yaw and roll of the shoulders, side bend of the waist
    sway    = {0, 0.034, 0.030, 0.042, 0.036},
    waist   = {0, 0.072, 0.097, 0.108, 0.095},
    nod     = {0, 0.006, 0.010, 0.010, 0.010},
    swing   = {0, 0.33, 0.30, 0.52, 0.76},         -- upper arm, with its mean carried further back when running
    back    = {0, 0.06, -0.10, -0.14, -0.10},
    elbow   = {0, -0.10, 1.28, 1.24, 1.12},
    pump    = {0, 0.48, 0.34, 0.42, 0.55},
    flare   = {0, -0.02, -0.02, 0.02, 0.04},
    cross   = {0, 0.05, 0.10, 0.12, 0.10},
    fist    = {0, 0.2, 0.42, 0.52, 0.30},
    -- Phases at which the right side is furthest ahead or highest, the waist bends to the right, the trunk bends
    -- deepest, and the left arm and its elbow reach the front.
    turned  = {0.50, 0.50, 1.02, 1.08, 1.08},
    listed  = {0.87, 0.87, 0.79, 0.80, 0.80},
    twisted = {0.96, 0.96, 0.95, 0.92, 0.92},
    swayed  = {0.09, 0.09, 0.13, 0.11, 0.11},
    bent    = {0.91, 0.91, 0.81, 0.79, 0.79},
    pulsed  = {0.28, 0.28, 0.16, 0.17, 0.17},
    swung   = {0.47, 0.47, 0.35, 0.32, 0.34},
    pumped  = {0.53, 0.53, 0.31, 0.30, 0.32},
}
local influence = {0.55, 1, 0.85, 0.55, 0.35}

-- Hands at a door or below a load ask for a quieter body. This style is chosen by the figure, not by the player.
local steady = {times = {bounce = 0.55, pulse = 0.4, twist = 0.7, waist = 0.7}, plus = {}}

-- Fold each style into its own table once, so blending a stride costs the same for all of them.
local names = {}
for name in pairs(neutral) do names[#names + 1] = name end
table.sort(names)

-- Apply the factors and offsets of a habit by their weight.
local function bend(goal, name, habit, weight)
    return goal * (1 + ((habit.times[name] or 1) - 1) * weight) + (habit.plus[name] or 0) * weight
end

local function fold(walk, share)
    local style = {}
    for _, name in ipairs(names) do
        local row = {}
        for k, value in ipairs(neutral[name]) do
            local weight = share or influence[k]
            row[k] = bend(value, name, walk, weight)
        end
        style[name] = row
    end
    return style
end

local styles = {steady = fold(steady, 1)}
for i, walk in ipairs(Walks) do styles[i] = fold(walk) end

-- What each radian of a pitched foot changes, so a kitten heel shows little of it and a platform nothing. Steps get
-- shorter, narrower and quicker. The knee stays bent, the sole lands almost flat and rolls less, the hips turn more
-- below an upright trunk.
local heels = {
    times = {stride = 0.80, heel = 0.10, toe = 0.40, lift = 0.75, contact = 1.03, turn = 1.60, list = 1.45,
             swing = 0.75, pump = 0.80},
    plus = {sink = 0.014, track = -0.022, splay = -0.03, side = 0.004, lean = 0.025},
}

-- Blend changes in speed and style. An intoxication bends the chosen style by its weight. With a loose hem, lower
-- only the returning heel at running speed. The pitch of the shoes counts as soon as the figure moves.
function Tempo.update(now, speed, style, dt, clearance, skirt, pitch, altered, weight)
    local shape = styles[style] or styles[1]
    local k = 1
    while k < #speeds - 1 and speed > speeds[k + 1] do k = k + 1 end
    local t = max(0, min(1.15, (speed - speeds[k]) / (speeds[k + 1] - speeds[k])))
    local walking = min(1, speed / 0.8)
    local follow = (dt >= 0.25 or not now.stride) and 1 or 1 - exp(-9 * dt)
    for i = 1, #names do
        local name = names[i]
        local row = shape[name]
        local goal = row[k] + (row[k + 1] - row[k]) * t
        if altered then goal = bend(goal, name, altered, weight) end
        if pitch then goal = bend(goal, name, heels, pitch * walking) end
        if name == "track" then goal = goal + (clearance or 0) end
        if skirt and name == "lift" then goal = goal - 0.54 * max(0, goal - 0.20) end
        now[name] = follow == 1 and goal or now[name] + (goal - now[name]) * follow
    end
    return now
end

return Tempo
