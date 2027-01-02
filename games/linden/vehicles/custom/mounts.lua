local sielwerk = require("games.linden.vehicles.sielwerk")
local softtops = require("games.linden.vehicles.convertibles")
local tordalk = require("games.linden.vehicles.tordalk")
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
    [6] = coachwork(require("games.linden.vehicles.utility").pickup),
    [7] = coachwork(require("games.linden.vehicles.utility").minivan),
    [10] = coachwork(softtops.roadster),
    [11] = coachwork(softtops.cabrio),
    [16] = coachwork(require("games.linden.vehicles.supersport")),
    [18] = coachwork(tordalk.saebler),
    [19] = coachwork(tordalk.sterntaucher),
    [20] = coachwork(tordalk.skua),
}
