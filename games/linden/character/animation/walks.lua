-- Six ways to walk. "times" scales the neutral stride and "plus" shifts it. Both fade out towards a sprint.
return {
    {label = "Natürlich", times = {}, plus = {}},
    {
        label = "Lässig",
        times = {stride = 1.02, bounce = 0.8, list = 1.35, twist = 1.5, swing = 0.92, toe = 0.88, pump = 0.6},
        plus = {contact = 0.02, sink = 0.018, track = 0.020, splay = 0.12, lean = 0.085, slouch = 0.27, sway = 0.042,
                flare = 0.05, back = -0.05, lag = 0.38, fist = -0.08},
    },
    {
        label = "Zielstrebig",
        times = {stride = 0.90, bounce = 0.85, list = 0.7, swing = 1.25, toe = 1.05},
        plus = {contact = -0.015, lean = -0.105, slouch = -0.03, elbow = 0.62, pump = 0.08, fist = 0.42, splay = -0.05,
                sway = -0.010, heel = 0.04},
    },
    {
        label = "Elegant",
        times = {stride = 1.05, bounce = 0.8, list = 1.7, turn = 1.8, twist = 0.7, swing = 0.72, track = 0.20, sway = 0.4,
                 heel = 0.75, toe = 1.09},
        plus = {sink = 0.008, lean = 0.035, slouch = -0.10, splay = -0.03, flare = -0.03, elbow = -0.05, fist = -0.16},
    },
    {
        label = "Federnd",
        times = {stride = 0.97, bounce = 2.0, swing = 1.12, toe = 1.12, twist = 1.1},
        plus = {contact = -0.03, lift = 0.030, rise = -0.12, sink = 0.008, elbow = 0.38, pump = 0.16, slouch = -0.03,
                nod = 0.040, flare = 0.03, fist = -0.08},
    },
    {
        label = "Wuchtig",
        times = {stride = 0.93, bounce = 1.1, list = 0.6, twist = 1.5, swing = 0.8, heel = 0.55, toe = 0.72},
        plus = {contact = 0.03, sink = 0.018, track = 0.055, splay = 0.13, lean = -0.01, slouch = -0.04, sway = 0.075,
                flare = 0.23, elbow = 0.22, fist = 0.40, lag = 0.1},
    },
}
