-- Right arm goals for Arm:reach, mirrored on the left. The hand passes through a different arc on the
-- way up and down. Wide gives the out, up, front and elbow direction at maximum abdominal depth.
local loose = {-0.96, 0.06, 0.12}
local level = {0.14, 0.28, 0.95}
local spread = {0.85, -0.78, -0.5}
local tucked = {0.45, -1, -0.2}

-- A bent forearm clears the belt before reaching across the torso. It unfolds further out on the return.
local gather = {"upperarm_r", 0.04, -0.25, 0.275, fingers = {-0.36, 0.17, 0.92}, palm = loose, elbow = spread,
                wide = {0.15, -0.18, 0.32}}
local unfold = {"upperarm_r", 0.095, -0.225, 0.29, fingers = {-0.16, 0.04, 0.97}, palm = loose, elbow = spread,
                wide = {0.19, -0.19, 0.31}}
local raise = {"upperarm_r", 0.16, -0.065, 0.29, fingers = {-0.05, 0.74, 0.67}, palm = loose, elbow = spread, raise = 0.06}
local lower = {"upperarm_r", 0.23, -0.10, 0.24, fingers = {0.26, 0.55, 0.8}, palm = loose, elbow = spread, raise = 0.04}
local across = {-0.95, 0.18, 0.22}
local inward = {0.05, 0.05, -1}
local flat = {-0.74, 0.60, 0.26}
local salute = {-0.42, -0.84, 0.34}
local clap = {-0.37, 0.64, 0.67}
local strike = {-0.87, -0.50, 0}
local catch = {0.09, 0.15, 0.98}
local meet = {-0.87, 0.50, 0}
local visor = {-0.96, 0.14, 0.20}
local shade = {0.10, -1, 0.28}
local heart = {-0.285, 0.698, 0.685}
local curve = {-0.886, -0.456, 0.096}

return {
    wave = {
        up = raise, down = lower,
        {"upperarm_r", 0.13, 0.16, 0.20, fingers = {-0.12, 1, 0.10}, palm = {-0.10, 0, 1}, elbow = {0.45, -1, 0.05}, raise = 0.08},
        {"upperarm_r", 0.32, 0.14, 0.17, fingers = {0.52, 1, 0.05}, palm = {0.06, 0, 1}, elbow = {0.45, -1, 0.05}, raise = 0.10},
    },
    thumb = {
        up = gather, down = unfold,
        {"upperarm_r", -0.03, -0.20, 0.32, fingers = {-0.55, 0.05, 0.85}, palm = {-0.85, 0, -0.55}, elbow = tucked,
         wide = {0.02, -0.13, 0.36, 1.15}},
        {"upperarm_r", -0.02, -0.13, 0.37, fingers = {-0.50, 0.12, 0.85}, palm = {-0.85, 0, -0.50}, elbow = tucked,
         wide = {0.02, -0.064, 0.40, 1.15}},
    },
    point = {
        up = {"upperarm_r", 0.055, -0.20, 0.31, fingers = level, palm = {-0.86, -0.48, 0}, elbow = spread,
              wide = {0.14, -0.125, 0.34}},
        down = gather,
        {"upperarm_r", 0.02, -0.08, 0.42, fingers = {0.02, 0.10, 1}, palm = {-0.75, -0.65, 0}, elbow = {0.6, -1, 0}},
        {"upperarm_r", 0.01, -0.01, 0.51, fingers = {0, 0.05, 1}, palm = {-0.65, -0.75, 0}, elbow = {0.7, -1, 0}, forward = 0.12},
    },
    shrug = {
        up = {"upperarm_r", 0.106, -0.375, 0.18, fingers = {0.25, -0.40, 0.80}, palm = {-0.81, 0.53, 0}, elbow = tucked,
              wide = {0.187, -0.33, 0.22, 0.68}},
        down = {"upperarm_r", 0.17, -0.37, 0.13, fingers = {0.49, -0.47, 0.74}, palm = {-0.79, 0.59, 0}, elbow = tucked,
                wide = {0.24, -0.35, 0.17, 0.68}},
        {"upperarm_r", 0.15, -0.30, 0.23, fingers = {0.42, 0, 0.90}, palm = {-0.45, 0.90, 0}, elbow = {0.2, -1, -0.4}, raise = 0.14,
         wide = {0.22, -0.29, 0.235, 0.62}},
        {"upperarm_r", 0.27, -0.08, 0.17, fingers = {0.86, -0.05, 0.50}, palm = {-0.25, 0.90, 0.35}, elbow = {0.2, -1, -0.2}, raise = 0.24},
    },
    bow = {
        up = gather, down = unfold,
        {"spine_03", 0.024, 0.055, 0.246, along = 0.55, fingers = across, palm = inward, elbow = {0.62, -1, -0.3},
         wide = {0.04, 0.152, 0.355, 1.5}},
        {"spine_03", 0.016, 0.026, 0.236, along = 0.55, fingers = across, palm = inward, elbow = {0.54, -1, -0.3},
         wide = {0.036, 0.14, 0.348, 1.5}},
    },
    salute = {
        up = {"upperarm_r", 0.135, -0.035, 0.292, fingers = {-0.28, 0.70, 0.64}, palm = {-0.84, -0.43, 0}, elbow = {1, -0.55, -0.3}},
        down = lower,
        {"eye_r", 0.036, 0.036, -0.008, along = 1, fingers = flat, palm = salute, elbow = {1, -0.25, 0.15}, raise = 0.10},
        {"eye_r", 0.034, 0.039, -0.009, along = 1, fingers = flat, palm = salute, elbow = {1, -0.19, 0.11}, raise = 0.13},
    },
    clap = {
        up = unfold, down = gather,
        {"spine_03", 0.126, 0.173, 0.35, along = 0.42, fingers = clap, palm = strike, elbow = {0.4, -1, -0.3},
         wide = {0.126, 0.215, 0.421, 1.15}},
        {"spine_03", 0.031, 0.118, 0.35, along = 0.42, fingers = clap, palm = strike, elbow = {0.4, -1, -0.3},
         wide = {0.031, 0.160, 0.421, 1.15}},
    },
    catch = {
        up = gather, down = unfold,
        {"spine_03", 0.044, 0.075, 0.35, along = 0.42, fingers = catch, palm = meet, elbow = {0.4, -1, -0.3},
         wide = {0.044, 0.117, 0.421, 1.15}},
        {"spine_03", 0.031, 0.082, 0.35, along = 0.42, fingers = catch, palm = meet, elbow = {0.4, -1, -0.3},
         wide = {0.031, 0.124, 0.421, 1.15}},
    },
    high = {
        up = {"upperarm_r", 0.245, -0.014, 0.228, fingers = {0.3, 0.90, 0.24}, palm = {-0.44, 0, 0.9}, elbow = {1, -0.45, 0.1}},
        down = lower,
        {"upperarm_r", 0.166, 0.389, 0.10, fingers = {0.10, 1, 0.02}, palm = {-0.12, 0, 1}, elbow = {1, 0, 0.15}, raise = 0.24},
        {"upperarm_r", 0.143, 0.433, 0.07, fingers = {0.04, 1, -0.02}, palm = {-0.07, 0, 1}, elbow = {1, 0, 0.11}, raise = 0.30},
    },
    shade = {
        up = raise,
        down = {"upperarm_r", 0.136, -0.06, 0.34, fingers = {-0.08, 0.47, 0.9}, palm = {-0.85, -0.42, 0}, elbow = spread},
        {"eye_r", -0.020, 0.052, 0.040, along = 0.72, fingers = visor, palm = shade, elbow = {1, -0.35, 0.30}, raise = 0.10},
        {"eye_r", -0.017, 0.057, 0.046, along = 0.72, fingers = visor, palm = shade, elbow = {1, -0.27, 0.26}, raise = 0.13},
    },
    heart = {
        up = gather, down = unfold,
        {"spine_03", 0.52, 0.11, 0.30, paired = true, fingers = heart, palm = curve, elbow = {0.5, -1, -0.2},
         wide = {0.52, 0.171, 0.389, 1.2}},
        {"spine_03", 0.52, 0.154, 0.343, paired = true, fingers = heart, palm = curve, elbow = {0.56, -1, -0.2},
         wide = {0.52, 0.208, 0.43, 1.2}},
    },
    dance = {
        up = {"upperarm_r", 0.15, -0.29, 0.21, fingers = {-0.06, 0.04, 1}, palm = loose, elbow = spread,
              wide = {0.22, -0.23, 0.26}},
        down = {"upperarm_r", 0.17, -0.34, 0.16, fingers = {0.18, -0.30, 0.94}, palm = loose, elbow = tucked,
                wide = {0.25, -0.31, 0.21, 0.78}},
        {"upperarm_r", 0.14, -0.29, 0.225, fingers = {0.04, -0.14, 0.99}, palm = {-0.83, -0.54, 0},
         elbow = {0.41, -1, -0.55}, wide = {0.20, -0.245, 0.26, 0.79}},
        {"upperarm_r", 0.005, 0.01, 0.31, fingers = {-0.52, 0.74, 0.44}, palm = {-0.87, -0.34, -0.38},
         elbow = {0.61, -1, -0.31}, forward = 0.12, raise = 0.14, wide = {0.035, 0.03, 0.35, 0.99}},
    },
}
