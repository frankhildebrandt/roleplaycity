local sielwerk = require("games.linden.vehicles.sielwerk")
local softtops = require("games.linden.vehicles.convertibles")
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
    [3] = coachwork(sielwerk.vesper),
    [4] = coachwork(sielwerk.foerde),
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
    [7] = {
        edge = {{0, 1.748, 2.175}, {0.4, 1.748, 2.175}, {0.64, 1.747, 2.173}, {0.75, 1.726, 2.16}},
        skirt = {{0, 0.226, -2.457}, {0.55, 0.228, -2.457}, {0.785, 0.236, -2.452}, {0.875, 0.232, -2.42},
            {0.924, 0.228, -2.367}, {0.938, 0.192, -2.186}, {0.945, 0.192, -1.975, gap = true},
            {0.958, 0.192, -1.095}, {0.96, 0.192, 0}, {0.958, 0.192, 1.095, gap = true}, {0.945, 0.192, 1.975},
            {0.938, 0.192, 2.186}, {0.924, 0.228, 2.367}, {0.875, 0.232, 2.42}, {0.785, 0.236, 2.452},
            {0.55, 0.226, 2.457}, {0, 0.226, 2.457}},
        arch = {0.953, 0.953}, ends = 2.478, pipe = {0.62, 0.23},
    },
    [10] = coachwork(softtops.roadster),
    [11] = coachwork(softtops.cabrio),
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
