local coachwork = require("games.linden.vehicles.coachwork.mounts")
-- Where the parts of the workshop meet each body, in garage order without the cycles. All sizes are in metres, +X is
-- the right side and -Z the nose.
--
-- edge   the rear edge that carries a spoiler, on the metal, from the middle to the right corner. It ends the boot,
--        or the roof of a hatchback
-- skirt  the lower edge of the body from the middle of the nose round the right side to the middle of the tail. A gap
--        marks the last point before a wheel opening
-- bed    depth of an open load bed below the edge, where a wing stands instead of on a lid
-- arch   distance of the wings from the middle above the front and rear wheels
-- ends   distance of the rear bumper from the middle, or a little less where the tailpipes stay short
-- pipe   distance of the tailpipes from the middle and their height
--
-- A body from the coachwork works all of this out from its own curves.
return {
    [1] = coachwork(require("games.linden.vehicles.chassis")),
    [2] = coachwork(require("games.linden.vehicles.luv")),
    [3] = coachwork(require("games.linden.vehicles.sielwerk").vesper),
    [4] = {
        edge = {{0, 1.588, 2.03}, {0.4, 1.586, 2.03}, {0.64, 1.579, 2.025}, {0.74, 1.566, 2.01}},
        skirt = {{0, 0.226, -2.469}, {0.55, 0.218, -2.464}, {0.7, 0.224, -2.463}, {0.807, 0.23, -2.46},
            {0.88, 0.236, -2.41}, {0.919, 0.24, -2.344}, {0.938, 0.222, -2.166}, {0.926, 0.217, -1.92, gap = true},
            {0.959, 0.214, -1.02}, {0.959, 0.214, 0}, {0.959, 0.214, 1.02, gap = true}, {0.926, 0.217, 1.92},
            {0.938, 0.222, 2.166}, {0.919, 0.24, 2.344}, {0.88, 0.236, 2.41}, {0.807, 0.23, 2.46},
            {0.7, 0.224, 2.463}, {0.55, 0.218, 2.464}, {0, 0.226, 2.469}},
        arch = {0.955, 0.955}, ends = 2.463, pipe = {0.62, 0.29},
    },
    [5] = coachwork(require("games.linden.vehicles.utility").suv),
    [6] = {
        edge = {{0, 1.2, 2.555}, {0.5, 1.2, 2.555}, {0.8, 1.196, 2.552}, {0.92, 1.19, 2.53}},
        skirt = {{0, 0.338, -2.653}, {0.5, 0.336, -2.65}, {0.64, 0.32, -2.61}, {0.78, 0.316, -2.594},
            {0.88, 0.316, -2.58}, {0.95, 0.318, -2.54}, {1.007, 0.328, -2.406}, {1.03, 0.328, -2.18, gap = true},
            {1.03, 0.328, -1.14}, {1.03, 0.326, 0}, {1.03, 0.328, 1.14, gap = true}, {1.03, 0.328, 2.18},
            {1.007, 0.328, 2.406}, {0.95, 0.318, 2.54}, {0.88, 0.316, 2.58}, {0.78, 0.316, 2.594},
            {0.64, 0.322, 2.625}, {0.5, 0.34, 2.67}, {0, 0.344, 2.678}},
        bed = 0.48, arch = {1.062, 1.062}, ends = 2.67, pipe = {0.7, 0.38},
    },
    [7] = coachwork(require("games.linden.vehicles.utility").minivan),
    [10] = {
        edge = {{0, 0.806, 2.015}, {0.5, 0.804, 2.015}, {0.7, 0.802, 2.012}, {0.78, 0.806, 2}, {0.84, 0.812, 1.96}},
        skirt = {{0, 0.106, -2.048}, {0.55, 0.106, -2.046}, {0.7, 0.106, -2.035}, {0.789, 0.11, -2.005},
            {0.83, 0.14, -1.92}, {0.845, 0.156, -1.845}, {0.882, 0.152, -1.66, gap = true}, {0.917, 0.11, -0.82},
            {0.917, 0.11, 0}, {0.917, 0.11, 0.82, gap = true}, {0.886, 0.152, 1.66}, {0.848, 0.156, 1.848},
            {0.83, 0.14, 1.92}, {0.779, 0.11, 1.995}, {0.7, 0.106, 2.022}, {0.55, 0.106, 2.03}, {0, 0.106, 2.03}},
        arch = {0.94, 0.955}, ends = 2.031, pipe = {0.574, 0.217},
    },
    [11] = {
        edge = {{0, 0.845, 2.165}, {0.5, 0.845, 2.165}, {0.68, 0.842, 2.16}, {0.76, 0.845, 2.125},
            {0.82, 0.86, 2.03}},
        skirt = {{0, 0.246, -2.23}, {0.55, 0.246, -2.23}, {0.7, 0.246, -2.222}, {0.797, 0.246, -2.19},
            {0.845, 0.246, -2.12}, {0.861, 0.24, -2.045}, {0.858, 0.212, -1.866}, {0.866, 0.204, -1.745, gap = true},
            {0.894, 0.222, -0.935}, {0.894, 0.222, 0}, {0.894, 0.222, 0.935, gap = true}, {0.862, 0.206, 1.745},
            {0.855, 0.212, 1.866}, {0.861, 0.24, 2.045}, {0.845, 0.246, 2.12}, {0.797, 0.246, 2.19},
            {0.7, 0.246, 2.222}, {0.55, 0.246, 2.23}, {0, 0.246, 2.23}},
        arch = {0.907, 0.913}, ends = 2.232, pipe = {0.54, 0.22},
    },
    [16] = {
        edge = {{0, 0.889, 2.255}, {0.5, 0.889, 2.255}, {0.72, 0.889, 2.255}, {0.79, 0.886, 2.24},
            {0.86, 0.874, 2.19}},
        skirt = {{0, 0.068, -2.29}, {0.55, 0.068, -2.29}, {0.75, 0.07, -2.288}, {0.846, 0.08, -2.27},
            {0.885, 0.11, -2.17}, {0.9, 0.124, -2.09}, {0.935, 0.104, -1.943}, {0.968, 0.1, -1.745, gap = true},
            {1.015, 0.088, -0.865}, {1.015, 0.086, 0}, {1.015, 0.088, 0.865, gap = true}, {1, 0.102, 1.745},
            {0.97, 0.116, 1.963}, {0.935, 0.12, 2.11}, {0.88, 0.11, 2.18}, {0.787, 0.09, 2.215},
            {0.65, 0.088, 2.219}, {0, 0.088, 2.219}},
        arch = {1.027, 1.057}, ends = 2.232, pipe = {0.34, 0.365},
    },
}
