-- Averages of our own evaluation, made with scripts/characters/gait_reference.py. Sources: docs/gangreferenzen.md
-- Thigh and knee of the walk are laboratory angles, as the skeletons of the recordings never stretch their knees.
-- "size" and "peak" belong to the first harmonic of the left side over one cycle, or to the second one for movements
-- that repeat with each step. Angles are in degrees, ways in centimetres, "within" and "around" the accepted distance.
return {
    {name = "walk", speed = 1.55, curves = {
        pelvisYaw = {wave = 1, size = 6.0, peak = 0.51, within = 2},
        pelvisRoll = {wave = 1, size = 5.5, peak = 0.87, within = 1.5},
        shoulderYaw = {wave = 1, size = 3.8, peak = 0.95, within = 3},
        hipUp = {wave = 2, size = 1.6, peak = 0.26, within = 0.8},
        hipSide = {wave = 1, size = 1.6, peak = 0.75, within = 0.6},
        trunk = {wave = 2, size = 0.2, peak = 0.28, within = 0.5, mean = 2.0, around = 4},
        thigh = {wave = 1, size = 21.6, peak = 0.98, within = 4},
        knee = {wave = 1, size = 21.9, peak = 0.74, within = 5},
        arm = {wave = 1, size = 19.2, peak = 0.47, within = 4, mean = -6.4, around = 5},
        elbow = {wave = 1, size = 16.9, peak = 0.52, within = 6, mean = 28.0, around = 7},
    }},
    {name = "jog", speed = 3.25, curves = {
        pelvisYaw = {wave = 1, size = 5.3, peak = 0.02, within = 2},
        pelvisRoll = {wave = 1, size = 3.9, peak = 0.79, within = 1.5},
        shoulderYaw = {wave = 1, size = 11.8, peak = 0.95, within = 3},
        hipUp = {wave = 2, size = 4.4, peak = 0.38, within = 0.9},
        trunk = {wave = 2, size = 2.2, peak = 0.16, within = 1, mean = 13.9, around = 6},
        thigh = {wave = 1, size = 29.1, peak = 0.86, within = 5},
        knee = {wave = 1, size = 28.8, peak = 0.65, within = 6},
        arm = {wave = 1, size = 17.5, peak = 0.35, within = 4, mean = -26.6, around = 5},
        elbow = {wave = 1, size = 8.4, peak = 0.26, within = 4, mean = 111.0, around = 14},
    }},
}
