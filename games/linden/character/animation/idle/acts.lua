local sin, cos, pi = math.sin, math.cos, math.pi
local min, max = math.min, math.max

-- Fade a repeated movement in and out within its own time.
local function during(t, from, to)
    local a, b = min(1, max(0, (t - from) / 0.3)), min(1, max(0, (to - t) / 0.3))
    return a * a * (3 - 2 * a) * b * b * (3 - 2 * b)
end

local hip = {
    {"pelvis", 0.165, 0.085, 0.015, along = 0.55, fingers = {-0.28, -0.34, 0.90}, palm = {-0.92, -0.10, -0.32}, elbow = {1, 0.15, -0.55}},
    {"pelvis", 0.265, 0.085, 0.015, along = 0.55, fingers = {-0.28, -0.34, 0.90}, palm = {-0.92, -0.10, -0.32}, elbow = {1, 0.15, -0.55}},
}

-- Small things people do while they wait. "length" is the usual duration in seconds. Arm goals are read by Arm:reach
-- for the right arm and mirror to the left. Each comes twice, for a waist that is 0.14 m and 0.24 m from its middle.
-- "arm" belongs to one hand, "left" gives the other one goals of its own and "both" repeats them. "move" returns the
-- extra rise of the shoulders, their way forwards, the angle of both heels or of the free toes, and a nod.
return {
    hip = {length = 7, shape = "soft", arm = hip},
    akimbo = {length = 7, shape = "soft", arm = hip, both = true},
    clasp = {
        length = 8, shape = "soft", both = true,
        arm = {
            {"pelvis", 0.030, -0.045, 0.225, along = 0.40, fingers = {-0.80, -0.55, 0.12}, palm = {0.10, -0.12, -1}, elbow = {0.9, -0.5, -0.5}},
            {"pelvis", 0.030, -0.045, 0.285, along = 0.40, fingers = {-0.80, -0.55, 0.12}, palm = {0.10, -0.12, -1}, elbow = {0.9, -0.5, -0.5}},
        },
        left = {
            {"pelvis", 0.045, -0.045, 0.190, along = 0.40, fingers = {-0.72, -0.66, 0.10}, palm = {0.10, -0.12, -1}, elbow = {0.9, -0.5, -0.5}},
            {"pelvis", 0.045, -0.045, 0.250, along = 0.40, fingers = {-0.72, -0.66, 0.10}, palm = {0.10, -0.12, -1}, elbow = {0.9, -0.5, -0.5}},
        },
    },
    neck = {
        length = 3.6, shape = "soft",
        arm = {
            {"neck_01", 0.050, 0.030, -0.085, along = 0.80, fingers = {-0.78, 0.18, -0.60}, palm = {-0.50, -0.10, 0.86}, elbow = {1, 0.25, 0.45}, raise = 0.16},
        },
        move = function(t) return 0, 0, 0, 0, -0.16 * during(t, 0.6, 3.2) + 0.025 * sin(2 * pi * 1.3 * t) * during(t, 0.9, 2.8) end,
    },
    forearm = {
        length = 8, shape = "soft",
        arm = {
            {"spine_01", 0.050, 0.030, 0.195, along = 0.50, fingers = {-0.92, 0.06, 0.30}, palm = {-0.12, -0.55, -0.85}, elbow = {0.55, -1, -0.40}},
            {"spine_01", 0.060, 0.030, 0.285, along = 0.50, fingers = {-0.92, 0.06, 0.30}, palm = {-0.12, -0.55, -0.85}, elbow = {0.60, -1, -0.40}},
        },
    },
    shoulders = {
        length = 2.8,
        move = function(t)
            local turn, size = 2 * pi * t / 1.4, during(t, 0, 2.8)
            return 0.075 * (1 - cos(turn)) * size, -0.10 * sin(turn) * size, 0, 0, 0.05 * size
        end,
    },
    rock = {
        length = 3.4,
        move = function(t) return 0, 0, 0.10 * (1 - cos(2 * pi * t / 1.1)) * during(t, 0, 3.3), 0, 0 end,
    },
    tap = {
        length = 3.2,
        move = function(t) return 0, 0, 0, 0.11 * (1 - cos(2 * pi * t / 0.52)) * during(t, 0.2, 2.85), 0 end,
    },
}
