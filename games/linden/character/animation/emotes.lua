local sin, cos, pi = math.sin, math.cos, math.pi
local min, max = math.min, math.max

local function ease(t, from, to)
    t = min(1, max(0, (t - from) / (to - from)))
    return t * t * (3 - 2 * t)
end

local function pulse(t, a, b, c, d)
    return ease(t, a, b) * (1 - ease(t, c, d))
end

-- Every entry lasts two seconds and takes "span" seconds to rise and to end, 0.36 by default. Arm goals are read by
-- Arm:reach for the right arm and mirror to the left, unless "left" gives it other goals written the same way. With two
-- goals, "beat" gives the share of the second one. "trail" delays the wrist behind the forearm. "head" returns pitch,
-- yaw and roll, "body" the forward lean and the turn of the chest. "loop" lets a repeated choice continue, and "solo"
-- needs both hands free of any device.
return {
    {
        label = "Winken", side = "left", loop = true, shape = "open", trail = 0.11, mood = {smile = 0.73, brow = 0.42},
        arm = {
            {"upperarm_r", 0.13, 0.16, 0.20, fingers = {-0.12, 1, 0.10}, palm = {-0.10, 0, 1}, elbow = {0.45, -1, 0.05}, raise = 0.08},
            {"upperarm_r", 0.32, 0.14, 0.17, fingers = {0.52, 1, 0.05}, palm = {0.06, 0, 1}, elbow = {0.45, -1, 0.05}, raise = 0.10},
        },
        beat = function(t) return 0.5 - 0.5 * cos(2 * pi * 1.55 * t) end,
        head = function() return 0.02, 0, 0.06 end,
    },
    {
        label = "Nicken", mood = {smile = 0.30, brow = 0.15},
        head = function(t)
            return 0.06 - (0.42 - 0.15 * t) * (0.5 - 0.5 * cos(2 * pi * max(0, t - 0.16) / 0.58)), 0, 0
        end,
    },
    {
        label = "Kopf schütteln", mood = {smile = -0.14, brow = -0.05},
        head = function(t) return -0.05, 0.29 * sin(2 * pi * t / 0.60) * (1 - ease(t, 1.1, 1.9)), 0 end,
    },
    {
        label = "Daumen hoch", side = "right", shape = "thumb", mood = {smile = 0.62, brow = 0.30},
        arm = {
            {"upperarm_r", -0.03, -0.20, 0.30, fingers = {-0.55, 0.05, 0.85}, palm = {-0.85, 0, -0.55}, elbow = {0.45, -1, -0.2}},
            {"upperarm_r", -0.02, -0.14, 0.36, fingers = {-0.50, 0.12, 0.85}, palm = {-0.85, 0, -0.50}, elbow = {0.45, -1, -0.2}},
        },
        beat = function(t) return pulse(t, 0.22, 0.48, 1.35, 1.75) - 0.22 * pulse(t, 0.45, 0.62, 0.62, 0.86) end,
        head = function(t) return -0.10 * pulse(t, 0.30, 0.55, 0.60, 0.95), 0, 0.11 end,
    },
    {
        label = "Zeigen", side = "right", shape = "point", mood = {smile = 0.10, brow = 0.28},
        arm = {
            {"upperarm_r", 0.02, -0.08, 0.42, fingers = {0.02, 0.10, 1}, palm = {-0.75, -0.65, 0}, elbow = {0.6, -1, 0}},
            {"upperarm_r", 0.01, -0.01, 0.51, fingers = {0, 0.05, 1}, palm = {-0.65, -0.75, 0}, elbow = {0.7, -1, 0}, forward = 0.12},
        },
        beat = function(t) return ease(t, 0.12, 0.42) - 0.20 * pulse(t, 0.70, 0.84, 0.86, 1.02) end,
        body = function(t) return 0.03, 0.13 * ease(t, 0.05, 0.40) end,
        head = function() return 0, -0.08, 0 end,
    },
    {
        label = "Schulterzucken", side = "both", solo = true, shape = "soft", mood = {smile = -0.10, brow = 0.75},
        arm = {
            {"upperarm_r", 0.13, -0.30, 0.23, fingers = {0.42, 0, 0.90}, palm = {-0.45, 0.90, 0}, elbow = {0.2, -1, -0.4}, raise = 0.14},
            {"upperarm_r", 0.27, -0.08, 0.17, fingers = {0.86, -0.05, 0.50}, palm = {-0.25, 0.90, 0.35}, elbow = {0.2, -1, -0.2}, raise = 0.24},
        },
        beat = function(t) return pulse(t, 0.10, 0.52, 1.15, 1.65) end,
        head = function(t) return 0.05, 0, 0.17 * pulse(t, 0.15, 0.50, 1.10, 1.65) end,
    },
    {
        label = "Verbeugen", side = "right", shape = "flat", mood = {smile = 0.22, brow = 0.05}, still = true,
        arm = {
            {"spine_03", 0.02, 0.03, 0.225, along = 0.55, fingers = {-0.95, 0.18, 0.22}, palm = {0.05, 0.05, -1}, elbow = {0.5, -1, -0.3}},
        },
        body = function(t) return 0.82 * pulse(t, 0.12, 0.72, 1.02, 1.72), 0 end,
        head = function(t) return -0.22 * pulse(t, 0.05, 0.60, 1.05, 1.60), 0, 0 end,
    },
    {
        label = "Salutieren", side = "right", shape = "flat", still = true, mood = {smile = -0.10, brow = 0},
        arm = {
            {"eye_r", 0.036, 0.036, -0.008, along = 1, fingers = {-0.74, 0.60, 0.26}, palm = {-0.42, -0.84, 0.34}, elbow = {1, -0.25, 0.15}, raise = 0.10},
        },
        body = function() return -0.035, 0 end,
        head = function() return 0.02, 0, 0 end,
    },
    {
        label = "Klatschen", side = "both", loop = true, shape = "flat", mood = {smile = 0.70, brow = 0.35},
        arm = {
            {"spine_03", 0.126, 0.173, 0.35, along = 0.42, fingers = {-0.37, 0.64, 0.67}, palm = {-0.87, -0.50, 0}, elbow = {0.4, -1, -0.3}},
            {"spine_03", 0.031, 0.118, 0.35, along = 0.42, fingers = {-0.37, 0.64, 0.67}, palm = {-0.87, -0.50, 0}, elbow = {0.4, -1, -0.3}},
        },
        left = {
            {"spine_03", 0.044, 0.075, 0.35, along = 0.42, fingers = {0.09, 0.15, 0.98}, palm = {-0.87, 0.50, 0}, elbow = {0.4, -1, -0.3}},
            {"spine_03", 0.031, 0.082, 0.35, along = 0.42, fingers = {0.09, 0.15, 0.98}, palm = {-0.87, 0.50, 0}, elbow = {0.4, -1, -0.3}},
        },
        beat = function(t) return min(1, 0.68 - 0.68 * cos(2 * pi * 3.6 * t)) end,
        head = function(t) return -0.03 + 0.02 * sin(2 * pi * 1.8 * t), 0, 0.03 end,
    },
    {
        label = "Hände hoch", side = "both", solo = true, shape = "open", span = 0.48, mood = {smile = -0.12, brow = 0.85},
        arm = {
            {"upperarm_r", 0.155, 0.40, 0.09, fingers = {0.10, 1, 0.02}, palm = {-0.12, 0, 1}, elbow = {1, 0, 0.15}, raise = 0.26},
        },
        body = function() return -0.05, 0 end,
        head = function() return 0.03, 0, 0 end,
    },
    {
        label = "Augen abschirmen", side = "right", shape = "flat", span = 0.44, still = true, mood = {smile = 0.02, brow = -0.05, squint = 0.34},
        arm = {
            {"eye_r", -0.020, 0.052, 0.040, along = 0.72, fingers = {-0.96, 0.14, 0.20}, palm = {0.10, -1, 0.28}, elbow = {1, -0.35, 0.30}, raise = 0.10},
        },
        body = function(t) return 0.07, 0.24 * sin(2 * pi * (t - 0.35) / 2.1) * ease(t, 0.25, 0.75) end,
    },
    {
        label = "Herz", side = "both", shape = "heart", mood = {smile = 0.85, brow = 0.35},
        arm = {
            {"spine_03", 0.114, 0.11, 0.30, fingers = {-0.407, 0.697, 0.621}, palm = {-0.914, -0.352, -0.204}, elbow = {0.5, -1, -0.2}},
        },
        head = function(t) return 0, 0, 0.17 * ease(t, 0.15, 0.6) end,
    },
}
