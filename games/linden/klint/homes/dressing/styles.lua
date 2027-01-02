local M = require("games.linden.scenery.materials")
-- How each price level and the hotel at the airport dress their rooms. A flat picks once from every list, so neighbours differ.
return {
    reich={curtains={"drapes"},walls={"panels","rail"},cornice=2,
        cloth={M.velvet+0x3f5a55,M.velvet+0x6e4038,M.wool+0xd8cdb8,M.velvet+0x3c4a63}},
    gehoben={curtains={"drapes","drapes","roller"},walls={"panels","rail","stripes","pinstripes","panels"},cornice=2,
        cloth={M.wool+0xc9bfa9,M.wool+0x55706b,M.wool+0x8f5a46,M.wool+0x4c6178,M.wool+0xb58f4e}},
    mittel={curtains={"drapes","short","roller","slats"},walls={"stripes","rail","tone","plain","pinstripes"},cornice=1,
        cloth={M.wool+0xb7674c,M.wool+0x5f7f77,M.wool+0xd3c29c,M.wool+0x6b7c98,M.wool+0xa9884d,M.wool+0x8b6c7d}},
    arm={curtains={"short","roller","slats","short"},walls={"stripes","tone","worn","pinstripes"},cornice=0,
        cloth={M.wool+0x8d8a6b,M.wool+0x96705a,M.wool+0x6f7f84,M.wool+0xa89a7c}},
    slum={curtains={"sheet","paper","slats"},walls={"worn"},cornice=0,
        cloth={M.wool+0x7d7762,M.wool+0x6b6a6e,M.wool+0x8a6c57}},
    hotel={curtains={"drapes"},walls={"lines"},cornice=1,cloth={M.velvet+0x1d4f56}},
}
