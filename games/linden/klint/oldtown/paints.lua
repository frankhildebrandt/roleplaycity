local M = require("games.linden.scenery.materials")
local brick,stone,render = M.exterior(M.brick),M.exterior(M.concrete),M.exterior(M.plaster)
local salt,iron,boards = M.salt,M.iron,M.exterior(M.planks)
local brownstone,limestone,bluestone = stone+0x5d4437,stone+0xb3a892,stone+0x666a69
local black,white,cream = iron+0x23282a,iron+0xd2ccbc,iron+0xbcae90
local green,navy,oxblood = iron+0x2c4238,iron+0x2b3a4b,iron+0x5a2c28

local Paints = {}

-- Every finish names a family of houses. Wall, trim, window frames, ground floor and woodwork belong together, as one
-- owner had them painted. Party walls towards the alley stay in the brick they were built with.
Paints.finishes = {
    clay={
        {wall=brick+0x785146, trim=brownstone, frame=black, base=brownstone, paint=black},
        {wall=brick+0x826c60, trim=limestone, frame=white, base=brick+0x826c60, paint=navy},
        {wall=brick+0x785a4f, trim=brick+0x5b382f, frame=green, base=brick+0x6b4035, paint=green},
        {wall=brick+0x61403a, trim=stone+0xa19580, frame=cream, base=stone+0x8a7f6d, paint=oxblood},
    },
    ochre={
        {wall=brick+0xa98d63, trim=stone+0x7f6a4e, frame=black, base=stone+0x6d5d49, paint=oxblood},
        {wall=render+0xb29a6c, trim=stone+0xcabf9f, frame=iron+0x59452f, base=render+0x7d6a4c, paint=green},
        {wall=brick+0x8f774f, trim=limestone, frame=green, base=brick+0x6a553c, paint=black},
    },
    chalk={
        {wall=brick+0xc2bbaa, trim=stone+0x8d897f, frame=black, base=brick+0xc2bbaa, paint=black},
        {wall=stone+0xaba28f, trim=stone+0xc6bda8, frame=iron+0x4b4740, base=stone+0x817968, paint=green},
        {wall=brick+0xbcae94, trim=brick+0x8a6a58, frame=oxblood, base=brick+0x70564a, paint=oxblood},
        {wall=render+0xb9b8ae, trim=stone+0x77786f, frame=navy, base=bluestone, paint=navy},
    },
    smoke={
        {wall=brick+0x77777a, trim=stone+0x9a988f, frame=white, base=stone+0x54575a, paint=oxblood},
        {wall=brick+0x5f7080, trim=stone+0xb3afa3, frame=white, base=brick+0x5f7080, paint=navy},
        {wall=stone+0x6d6d6a, trim=stone+0x8d8a80, frame=black, base=bluestone, paint=iron+0x7a6332},
    },
    port={
        {wall=brownstone, trim=stone+0x705344, frame=black, base=stone+0x523b30, paint=black},
        {wall=brick+0x573a33, trim=stone+0x8c7c68, frame=cream, base=brick+0x45312c, paint=green},
        {wall=stone+0x6b4a3e, trim=stone+0x543a30, frame=iron+0x6d5f4c, base=stone+0x6b4a3e, paint=oxblood},
    },
    moss={
        {wall=brick+0x7d8a74, trim=stone+0xc0b9a3, frame=white, base=brick+0x66735f, paint=green},
        {wall=render+0x6f745e, trim=stone+0x9c957d, frame=black, base=stone+0x56584a, paint=oxblood},
        {wall=brick+0x6b7d80, trim=stone+0xb9b5a8, frame=cream, base=stone+0x565d5d, paint=iron+0x28444a},
    },
    oxide={
        {wall=salt+0x785146, trim=salt+0x54352d, frame=black, base=salt+0x5b3a30, paint=iron+0x6a3f2d},
        {wall=salt+0x786055, trim=stone+0x8e8472, frame=green, base=stone+0x716757, paint=green},
        {wall=salt+0x614740, trim=limestone, frame=cream, base=salt+0x614740, paint=navy},
    },
    charcoal={
        {wall=brick+0x3f3f40, trim=stone+0x56564f, frame=white, base=brick+0x35373a, paint=iron+0x7b6a45},
        {wall=brick+0x4e3e38, trim=limestone, frame=black, base=stone+0x453b35, paint=oxblood},
        {wall=brick+0x55504a, trim=brick+0x785346, frame=cream, base=brick+0x45413d, paint=green},
    },
    zinc={
        {wall=iron+0xa8a492, trim=iron+0xbdb8a4, frame=black, base=iron+0x77776a, paint=black, party=brick+0x6c4c40},
        {wall=iron+0x59686c, trim=iron+0x46545a, frame=white, base=iron+0x38444a, paint=navy, party=brick+0x5b443c},
        {wall=boards+0x6a6f66, trim=white, frame=cream, base=boards+0x4f554f, paint=oxblood, party=boards+0x6a6f66},
        {wall=iron+0x4c5e50, trim=iron+0x6d7a66, frame=cream, base=green, paint=green, party=brick+0x66483c},
    },
}

-- Alley walls were never meant to be seen: common brick of many kilns, sometimes whitewashed or tarred.
Paints.party = {
    brick+0x6b4f45, brick+0x7c6a60, brick+0x4f403b, salt+0x705648, brick+0x93806a, brick+0xa9a290, brick+0x6a6a68,
    salt+0x5c4038, render+0x8f8672,
}

return Paints
