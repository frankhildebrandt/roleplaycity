-- How each way of walking waits. The order follows walks.lua. Sizes come from the recordings in
-- docs/standreferenzen.md and are toned down, because those people act out their waiting.
--
-- "pace", "look" and "rest" are the seconds between two standing legs, glances and gestures on average. "sway" is the
-- way of the hips towards the standing foot in metres for a leg of 0.88 m. "tilt" raises the hip above it, "twist"
-- brings the free knee forwards, "heel" lifts the free heel and "lie" bends the trunk back over both feet. "stance"
-- sets one foot ahead. "span" and "rise" limit the glances, "level" is the usual height of the gaze. "lean", "chin" and
-- "breath" shape the trunk, the tilt of the head and the depth of a breath. Angles are in radians.
return {
    {   -- Natural: changes the leg at leisure and holds its own hand now and then.
        pace = 9, look = 6, rest = 27, sway = 0.034, tilt = 0.055, twist = 0.07, heel = 0.10, lie = 0.040, stance = 0.035,
        span = 0.55, rise = 0.10, level = 0, lean = 0, chin = 0.03, breath = 1.0,
        acts = {"clasp", "hip", "shoulders", "clasp"},
    },
    {   -- Casual: hangs on one leg for long, looks at the ground and rubs its neck.
        pace = 13, look = 7.5, rest = 24, sway = 0.046, tilt = 0.090, twist = 0.13, heel = 0.20, lie = 0.075, stance = 0.045,
        span = 0.45, rise = 0.08, level = -0.13, lean = 0.02, chin = 0.07, breath = 1.2,
        acts = {"neck", "hip", "neck", "shoulders"},
    },
    {   -- Purposeful: stands on both legs, scans the distance, taps a foot and puts its hands on the hips.
        pace = 8, look = 3.6, rest = 23, sway = 0.016, tilt = 0.024, twist = 0.03, heel = 0, lie = 0.018, stance = 0.025,
        span = 0.75, rise = 0.06, level = 0.03, lean = -0.02, chin = 0, breath = 0.9,
        acts = {"tap", "akimbo", "tap", "hip"},
    },
    {   -- Elegant: rests on one straight leg with the other heel raised and one forearm in front of the waist.
        pace = 12, look = 7, rest = 25, sway = 0.030, tilt = 0.080, twist = 0.14, heel = 0.34, lie = 0.060, stance = 0.052,
        span = 0.50, rise = 0.10, level = 0.05, lean = 0.02, chin = 0.08, breath = 0.8,
        acts = {"forearm", "clasp", "forearm", "hip"},
    },
    {   -- Bouncy: never rests for long and rocks on the balls of its feet.
        pace = 4.5, look = 3.8, rest = 20, sway = 0.036, tilt = 0.050, twist = 0.09, heel = 0.24, lie = 0.040, stance = 0.030,
        span = 0.80, rise = 0.16, level = 0.05, lean = 0, chin = 0.06, breath = 1.1,
        acts = {"rock", "shoulders", "rock", "clasp"},
    },
    {   -- Heavy: rocks slowly between both legs, breathes deeply and loosens its shoulders.
        pace = 10, look = 8.5, rest = 25, sway = 0.050, tilt = 0.030, twist = 0.03, heel = 0, lie = 0.020, stance = 0.020,
        span = 0.60, rise = 0.05, level = -0.02, lean = 0.015, chin = 0.02, breath = 2.0,
        acts = {"shoulders", "akimbo", "shoulders", "hip"},
    },
}
