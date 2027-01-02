-- How each fictional intoxicant shows. The position of an entry is sent over the network, so only append here.
--
-- "walk" alters the figure's own way of walking like an entry in animation/walks.lua. "weave" is how far the path of
-- the body strays from the straight line in metres, "stretch" the length of one bend. The other sizes of "body" swing
-- around the usual posture: "hips" in metres, "side", "lean", "twist" and "head" in radians, once per "period" seconds.
--
-- "sight" describes the picture of the affected player. "roll" tilts it in radians, "double" sets a second image
-- aside and "ripple" bends lines, both as a share of the height. These move once per "period" seconds. "fringe" splits
-- the colours towards the rim. "rim", "mist", "saturation" and "tint" stay constant, so the brightness never pulses.
--
-- "rise" and "change" replace the usual seconds for fading in and for giving way to another entry.
local Catalog = {
    {   -- Loose and cheerful: a wide, rolling walk below a warm evening light.
        id = "beer",
        walk = {times = {stride = 0.97, list = 1.25, twist = 1.35, toe = 0.92},
                plus = {contact = 0.015, track = 0.020, splay = 0.07, sway = 0.022, slouch = 0.09, flare = 0.05}},
        body = {period = 4.4, weave = 0.045, stretch = 4.5, hips = 0.018, side = 0.055, lean = 0.025, twist = 0.05, head = 0.05},
        sight = {period = 7, roll = 0.010, double = 0.0035, ripple = 0.0010, fringe = 0.0015,
                 rim = 0.16, mist = 0.02, saturation = 0.10, tint = {0.05, 0.015, -0.05}},
    },
    {   -- Heavy: short, broad steps catch a trunk that keeps tipping over. Everything shows twice.
        id = "spirit",
        walk = {times = {stride = 0.84, list = 1.35, heel = 0.62, toe = 0.76, swing = 0.70, twist = 1.4},
                plus = {contact = 0.035, track = 0.048, splay = 0.15, sink = 0.022, slouch = 0.24, sway = 0.050,
                        flare = 0.14, elbow = 0.10, nod = 0.02}},
        body = {period = 3.6, weave = 0.085, stretch = 3.4, hips = 0.045, side = 0.140, lean = 0.080, twist = 0.10, head = 0.13},
        sight = {period = 6, roll = 0.026, double = 0.0120, ripple = 0.0025, fringe = 0.0030,
                 rim = 0.38, mist = 0.03, saturation = -0.10, tint = {0.07, -0.01, -0.06}},
    },
    {   -- Drowsy: slow, flat steps with hanging arms and the head laid back, seen through pale mist.
        id = "haze",
        walk = {times = {stride = 0.92, bounce = 0.65, lift = 0.80, heel = 0.75, toe = 0.84, swing = 0.62, pump = 0.5},
                plus = {contact = 0.030, sink = 0.014, lean = 0.075, slouch = 0.20, back = 0.05, splay = 0.08, fist = -0.08}},
        body = {period = 7.5, weave = 0.035, stretch = 6.5, hips = 0.022, side = 0.045, lean = 0.050, twist = 0.03, head = 0.10},
        sight = {period = 11, roll = 0.007, double = 0.0050, ripple = 0.0040, fringe = 0.0010,
                 rim = 0.14, mist = 0.13, saturation = -0.38, tint = {-0.03, 0.03, 0}},
    },
    {   -- Wired: upright, quick and short steps with bent elbows. Colours are too bright and the rim closes in.
        id = "spark",
        walk = {times = {stride = 0.80, swing = 1.20, twist = 1.15, list = 0.75, toe = 1.05},
                plus = {contact = -0.020, bounce = 0.006, lift = 0.018, lean = -0.055, slouch = -0.09, elbow = 0.55,
                        fist = 0.34, track = -0.006, nod = 0.012}},
        body = {period = 2.3, weave = 0.012, stretch = 2.2, hips = 0.006, side = 0.015, lean = 0.015, twist = 0.07, head = 0.07},
        sight = {period = 5, roll = 0.004, double = 0, ripple = 0.0012, fringe = 0.0090,
                 rim = 0.42, mist = 0, saturation = 0.55, tint = {0.03, 0.01, 0.05}},
    },
    {   -- Weightless: long, high steps with drifting arms, as if wading through water. The picture flows along.
        id = "tide",
        walk = {times = {stride = 1.06, bounce = 1.45, list = 1.60, turn = 1.35, twist = 1.50, swing = 1.20, crest = 1.40},
                plus = {contact = 0.030, lift = 0.045, slouch = -0.06, lean = 0.030, flare = 0.17, elbow = 0.14,
                        fist = -0.12, sway = 0.040, sink = 0.008}},
        body = {period = 5.6, weave = 0.060, stretch = 5.5, hips = 0.035, side = 0.090, lean = 0.050, twist = 0.13, head = 0.08},
        sight = {period = 9, roll = 0.012, double = 0.0025, ripple = 0.0120, fringe = 0.0055,
                 rim = 0.26, mist = 0.04, saturation = 0.18, tint = {-0.08, -0.01, 0.12}},
    },
    {   -- Injured: short, uneven steps below a bent trunk. The picture loses its colour and reddens at the rim.
        id = "hurt", rise = 0.5, change = 0.3,
        walk = {times = {stride = 0.76, heel = 0.60, toe = 0.70, swing = 0.55, list = 1.45, lift = 0.75},
                plus = {contact = 0.045, sink = 0.020, lean = -0.10, slouch = 0.20, sway = 0.035, elbow = 0.22, fist = 0.20}},
        body = {period = 2.9, weave = 0.012, stretch = 2.4, hips = 0.020, side = 0.050, lean = 0.030, twist = 0.04, head = 0.05},
        sight = {period = 4, roll = 0.003, double = 0, ripple = 0, fringe = 0.0020,
                 rim = 0.40, mist = 0, saturation = -0.32, tint = {0.09, -0.02, -0.02}},
    },
    -- The strong painkillers of the pharmacies.
    {   -- Carefree: soft knees, a loose neck and a faint golden haze.
        id = "seeruh",
        walk = {times = {stride = 0.95, bounce = 0.85, list = 1.15, swing = 0.88, toe = 0.93},
                plus = {contact = 0.018, track = 0.008, slouch = 0.10, splay = 0.04, sway = 0.012, fist = -0.06}},
        body = {period = 6.4, weave = 0.028, stretch = 5.8, hips = 0.014, side = 0.035, lean = 0.030, twist = 0.03, head = 0.07},
        sight = {period = 10, roll = 0.006, double = 0.0015, ripple = 0.0020, fringe = 0.0008,
                 rim = 0.12, mist = 0.07, saturation = -0.08, tint = {0.05, 0.03, -0.02}},
    },
    {   -- Numb: dragging feet below a sunken trunk, the head nods off. The rim closes around a dull picture.
        id = "windstille",
        walk = {times = {stride = 0.86, bounce = 0.60, lift = 0.78, heel = 0.66, toe = 0.78, swing = 0.52, list = 1.15},
                plus = {contact = 0.034, track = 0.020, sink = 0.018, slouch = 0.26, lean = -0.03, splay = 0.07, sway = 0.020,
                        fist = -0.08}},
        body = {period = 8.2, weave = 0.055, stretch = 5.6, hips = 0.028, side = 0.070, lean = 0.060, twist = 0.05, head = 0.14},
        sight = {period = 12, roll = 0.010, double = 0.0080, ripple = 0.0020, fringe = 0.0015,
                 rim = 0.46, mist = 0.08, saturation = -0.28, tint = {0.02, -0.01, 0.03}},
    },
    {   -- Sunk: the body seems to walk far below its head. Everything is blue, doubled and flowing.
        id = "tiefblau",
        walk = {times = {stride = 0.82, bounce = 0.75, list = 1.45, heel = 0.64, toe = 0.76, swing = 0.60, twist = 1.30},
                plus = {contact = 0.036, track = 0.034, sink = 0.020, slouch = 0.16, back = 0.04, splay = 0.11, sway = 0.040,
                        flare = 0.12, fist = -0.10}},
        body = {period = 7.0, weave = 0.080, stretch = 4.6, hips = 0.040, side = 0.120, lean = 0.075, twist = 0.10, head = 0.14},
        sight = {period = 11, roll = 0.022, double = 0.0100, ripple = 0.0100, fringe = 0.0050,
                 rim = 0.48, mist = 0.06, saturation = -0.30, tint = {-0.10, -0.01, 0.14}},
    },
}

for index, kind in ipairs(Catalog) do
    kind.index = index
    Catalog[kind.id] = kind
end

return Catalog
