local M = require("games.linden.scenery.materials")
local brick,stone,render = M.exterior(M.brick),M.exterior(M.concrete),M.exterior(M.plaster)
local iron = M.iron
local cream,sand = stone+0xcdbf9f,stone+0xb5a88c

-- Colours and masonry of the quarters. Houses of the old town take any field of oldtown/design.lua, the houses of the
-- grid the fields of houses/schemes.lua. Bands and piers match the building, so windows keep their places.
return {
    -- Glazed brick, green fire escapes and two tiled eaves along Pier Road.
    ["33 Pier Road"]={wall=brick+0xa88c56, trim=cream, base=stone+0x7d7460, frame=iron+0x26574b, paint=iron+0x2a5f51,
        metal=iron+0x2f6a59, lintel="keystone", ground="timber", cornice="tiled"},
    ["35 Pier Road"]={wall=brick+0x795146, trim=iron+0xb3ab92, base=iron+0x8d866f, frame=iron+0x3a3f3c, paint=iron+0x56473a},
    ["37 Pier Road"]={wall=brick+0x89604f, trim=sand, base=stone+0x6f5d4f, frame=iron+0xc3b898, paint=iron+0x632f28,
        metal=iron+0x3a4643, lintel="hood", ground="timber"},
    ["38 Pier Road"]={wall=render+0xbcae88, trim=iron+0x87907e, base=iron+0x5a6659, frame=iron+0x3d3029, paint=iron+0x4a5f57},
    ["40 Pier Road"]={wall=brick+0xaaa48f, trim=stone+0x8a8674, base=brick+0x777263, frame=iron+0x26574b, paint=iron+0x2a5f51,
        lintel="flat", ground="timber", crown="cornice"},
    ["45 Pier Road"]={wall=brick+0x93a08a, trim=cream, base=stone+0x6b7365, frame=iron+0x3d3029, paint=iron+0x6b3129,
        metal=iron+0x33564c, lintel="arch", ground="timber", cornice="tiled"},
    ["49 Pier Road"]={wall=brick+0x6e4b40, trim=cream, base=stone+0x80735f, frame=iron+0xc3b898, paint=iron+0x8a5a2a,
        lintel="pediment", ground="timber", crown="pediment"},

    -- Painted brick and joiners' shopfronts on Anchor Street.
    ["129 Anchor Street"]={wall=brick+0x7b5647, trim=stone+0x9c937f, lintel="arch", paint=iron+0x1e4a3a},
    ["131 Anchor Street"]={wall=brick+0x5b3b33, trim=iron+0xbdb291, base=iron+0x24405a, frame=iron+0x24405a, paint=iron+0x24405a,
        ground="strip"},
    ["133 Anchor Street"]={wall=brick+0xc4bba3, trim=stone+0x8b8474, base=brick+0xc4bba3, frame=iron+0x7a2f28, paint=iron+0x7a2f28,
        lintel="keystone", ground="strip", fixture="bay", crown="cornice"},

    -- Lime render in earth colours with pale stone along East Cut Avenue.
    ["12 East Cut Avenue"]={wall=render+0xb98a5a, trim=cream, base=stone+0x86745c, frame=render+0xcbb58c, piers=1},
    ["14 East Cut Avenue"]={wall=brick+0x875e4e, trim=cream, base=stone+0x77695a, frame=stone+0xa8977a, piers=1},
    ["16 East Cut Avenue"]={wall=render+0xa9695a, trim=cream, base=stone+0x7c6455, frame=render+0xb97c69, piers=1},
    ["18 East Cut Avenue"]={wall=render+0xc2b083, trim=stone+0x9a8768, base=stone+0x85765c, frame=stone+0x9a8768, piers=2},
    ["23 East Cut Avenue"]={wall=render+0xbf9a55, trim=cream, base=stone+0x7f7058, frame=render+0xcdb078, piers=1},
    ["25 East Cut Avenue"]={wall=brick+0xa9865c, trim=sand, base=brick+0x715142, frame=brick+0x715142, piers=1},
    ["29 East Cut Avenue"]={wall=render+0xb0786a, trim=cream, base=stone+0x80695c, frame=stone+0xbcae92, piers=2},

    -- Limewash on Chain Street.
    ["3 Chain Street"]={wall=render+0xb58d63, trim=stone+0xd8cba8, base=render+0x74503f, frame=iron+0x353c3e, belt=2,
        metal=iron+0x5a3a2f},
    ["5 Chain Street"]={wall=render+0x9f6a5b, trim=stone+0xd8cba8, base=render+0xa98a5a, frame=iron+0x353c3e, belt=2,
        metal=iron+0x3f4f4a},
    ["6 Chain Street"]={wall=render+0x6f9088, trim=stone+0xd8cba8, base=render+0x3c5f5a, frame=iron+0x353c3e, belt=2,
        metal=iron+0x8a6a3c},

    -- Dark timber tones and pale tile around Ravenmere Drive and Pilot Avenue.
    ["32 Ravenmere Drive"]={wall=brick+0x4b4543, trim=iron+0x4a3d36, base=iron+0x38302c, frame=iron+0x57483e, piers=1},
    ["34 Ravenmere Drive"]={wall=brick+0xb3b0a5, trim=stone+0x7e7d77, base=stone+0x56595a, frame=stone+0x8b8a83, piers=1},
    ["31 Pilot Avenue"]={wall=brick+0x8d9f9b, trim=stone+0xc2c0b4, base=iron+0x38504f, frame=stone+0xaeb2aa, piers=1},
    ["33 Pilot Avenue"]={wall=render+0xb7aa9a, trim=stone+0x6c6761, base=stone+0x595653, frame=render+0x8c7f74, piers=1},

    -- Pale facing brick with coloured fields between the storeys, as on the estates along the eastern shore.
    ["34 Chain Street"]={wall=brick+0xb9ab8b, trim=stone+0xd0c7b0, base=stone+0x716a5c, frame=stone+0xa59a80, piers=1,
        field=iron+0x3f6a6c},
    ["36 Chain Street"]={wall=brick+0xb3a78d, trim=stone+0xcfc6b0, base=brick+0x6a4a40, frame=brick+0x9a8b70, piers=1,
        field=render+0x93664f},
    ["47 East Cut Avenue"]={wall=stone+0xa9a594, trim=stone+0xd0c7b0, base=stone+0x5f6462, frame=stone+0x8a877a, piers=1,
        field=iron+0xb08a42},
    ["49 East Cut Avenue"]={wall=brick+0x9a6d59, trim=stone+0xd0c7b0, base=brick+0x583c34, frame=brick+0x7c5748, piers=1,
        field=iron+0x547c76},
}
