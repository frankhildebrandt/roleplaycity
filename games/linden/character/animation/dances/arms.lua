local Poses = require("games.linden.character.animation.emote_poses")

-- Goals of the right hand that several dances share, in the terms of Arm:reach. The left hand mirrors them. "wide"
-- keeps a goal close to the body clear of a large belly.
return {
    low = Poses.dance[1],
    chest = Poses.dance[2],
    fore = {"upperarm_r", 0.05, -0.28, 0.34, fingers = {-0.14, 0.10, 0.98}, palm = {-0.95, -0.15, -0.1}, elbow = {0.55, -1, -0.35},
            wide = {0.11, -0.25, 0.36, 0.7}},
    side = {"upperarm_r", 0.49, 0.01, 0.10, fingers = {0.98, 0.10, 0.10}, palm = {0.1, -1, 0.1}, elbow = {0, -0.5, -1}, raise = 0.06},
    sideLow = {"upperarm_r", 0.36, -0.33, 0.10, fingers = {0.80, -0.55, 0.15}, palm = {-0.3, -0.6, 0.6}, elbow = {0.2, 0.2, -1}},
    sideHigh = {"upperarm_r", 0.33, 0.35, 0.08, fingers = {0.66, 0.75, 0.05}, palm = {-0.3, 0.2, 0.9}, elbow = {0.6, -0.5, -0.5}, raise = 0.20},
    high = {"upperarm_r", 0.10, 0.49, 0.06, fingers = {0.04, 1, 0.08}, palm = {-0.35, 0, 0.94}, elbow = {1, -0.1, 0.25}, raise = 0.28},
    bent = {"upperarm_r", 0.17, 0.33, 0.16, fingers = {-0.05, 1, 0.12}, palm = {-0.35, 0, 0.94}, elbow = {1, -0.45, 0.1}, raise = 0.20},
    waist = {"upperarm_r", 0.10, -0.34, 0.06, fingers = {-0.25, -0.62, 0.74}, palm = {-0.94, 0.10, -0.24}, elbow = {1, 0.1, -0.45},
             wide = {0.17, -0.32, 0.08, 0.9}},
    drift = {"upperarm_r", 0.14, -0.43, 0.15, fingers = {0.22, -0.84, 0.50}, palm = {-0.80, -0.35, -0.30}, elbow = {0.5, -0.1, -0.85},
             wide = {0.22, -0.40, 0.18, 0.7}},
    open = {"upperarm_r", 0.28, -0.24, 0.22, fingers = {0.60, -0.05, 0.80}, palm = {-0.45, -0.85, 0.28}, elbow = {0.3, -1, -0.3}},
    rise = {"upperarm_r", 0.17, 0.22, 0.24, fingers = {0.10, 0.92, 0.37}, palm = {-0.55, -0.25, 0.80}, elbow = {0.8, -0.8, 0}, raise = 0.12},
    fist = {"upperarm_r", 0.06, -0.10, 0.30, fingers = {-0.22, 0.72, 0.65}, palm = {-0.90, -0.10, -0.42}, elbow = {0.6, -1, -0.2},
            wide = {0.09, -0.08, 0.34, 0.8}},
    clap = Poses.clap[2], clapOpen = Poses.clap[1], catch = Poses.catch[2],
    catchOpen = {"spine_03", 0.16, 0.06, 0.33, along = 0.42, fingers = {0.09, 0.15, 0.98}, palm = {-0.87, 0.50, 0}, elbow = {0.4, -1, -0.3},
                 wide = {0.18, 0.11, 0.40, 1.1}},
}
