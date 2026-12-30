-- Where the hands hold a weapon, in metres to the right, upwards and to the front of the neck for an arm of 0.53 m.
--
-- "club" is the direction from the hands to the tip and "lead" the way the knuckles point. "tilt" lays the weapon over
-- from the thumb towards the knuckles. "chest" bends the trunk forward and turns it to the left in radians, "sink" bends
-- the knees in metres. The first key is also the pose of a raised weapon. "off" is the distance of the left hand along
-- the handle, "guard" its place if it does not hold the weapon.
--
-- The timing follows public footage: about 0.2 s from the shoulder to the impact for a bat, 0.4 s from the highest point
-- for a two-handed hammer, 0.2 s for a thrust and 0.3 s to raise a pistol from the hip to the eye.
local Stances = {}

Stances.bat = {
    hang = 1.05, off = 0.105,
    keys = {
        {0.20, {0.17, -0.07, 0.17}, club = {0.25, 0.85, -0.45}, lead = {0.55, 0.10, 0.80}, tilt = 0.10, chest = {0.03, -0.42}, sink = 0.05},
        {0.30, {0.17, -0.19, 0.33}, club = {0.90, 0.32, 0.10}, lead = {0.00, -0.20, 1.00}, tilt = 0.25, chest = {0.12, -0.10}, sink = 0.07},
        {0.38, {0.03, -0.25, 0.44}, club = {0.35, -0.04, 0.94}, lead = {-0.80, -0.45, 0.25}, tilt = 0.70, chest = {0.22, 0.22}, sink = 0.08},
        {0.46, {-0.10, -0.24, 0.38}, club = {-0.62, 0.02, 0.78}, lead = {-0.75, -0.10, -0.55}, tilt = 0.55, chest = {0.20, 0.46}, sink = 0.07},
        {0.58, {-0.17, -0.17, 0.27}, club = {-0.95, 0.30, 0.10}, lead = {-0.10, 0.10, -1.00}, tilt = 0.35, chest = {0.12, 0.55}, sink = 0.05},
    },
}
Stances.crowbar = {
    hang = 1.05, off = 0.110,
    keys = {
        {0.26, {0.13, 0.09, 0.20}, club = {0.12, 0.72, -0.68}, lead = {0.00, 0.70, 0.72}, tilt = 0.15, chest = {-0.08, -0.22}, sink = 0.02},
        {0.36, {0.09, 0.10, 0.36}, club = {0.05, 0.92, 0.38}, lead = {0.00, -0.38, 0.92}, tilt = 0.35, chest = {0.06, -0.06}, sink = 0.04},
        {0.46, {0.02, -0.18, 0.46}, club = {-0.02, 0.10, 1.00}, lead = {0.00, -1.00, 0.10}, tilt = 0.75, chest = {0.30, 0.10}, sink = 0.09},
        {0.58, {-0.02, -0.38, 0.38}, club = {-0.08, -0.55, 0.83}, lead = {0.00, -0.83, -0.55}, tilt = 0.70, chest = {0.40, 0.14}, sink = 0.11},
    },
}
Stances.knife = {
    hang = 0.95,
    keys = {
        {0.12, {0.17, -0.33, 0.22}, club = {-0.22, 0.12, 0.97}, lead = {0.00, -1.00, 0.10}, tilt = 1.22, chest = {0.05, -0.24}, sink = 0.05,
         guard = {0.06, -0.20, 0.30}},
        {0.26, {0.04, -0.17, 0.54}, club = {-0.05, 0.04, 1.00}, lead = {0.00, -1.00, 0.05}, tilt = 1.22, chest = {0.16, 0.42}, sink = 0.09,
         guard = {0.20, -0.26, 0.16}},
        {0.36, {0.08, -0.22, 0.42}, club = {-0.10, 0.06, 0.99}, lead = {0.00, -1.00, 0.05}, tilt = 1.22, chest = {0.10, 0.18}, sink = 0.07,
         guard = {0.14, -0.24, 0.22}},
    },
}
Stances.pistol = {hang = 0, reach = 0.49, height = 0.00, side = 0.025}

return Stances
