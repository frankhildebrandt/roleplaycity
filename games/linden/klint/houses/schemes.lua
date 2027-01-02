-- The materials and the order of a street wall by style.
-- The street wall, upper storeys and exposed structure age differently. A field is the panel between the windows of two
-- storeys, which joins them to tall slots between piers in the colour of the wall. A belt is the number of storeys from one course to the next.
-- Optional: walls replaces the palette of the style and runs up to the top storey. Axes counts the bays between two piers from
-- both corners, stripe colours the wall between the slots of such a group. Heads names the lintels, courses joins them and the
-- sills to bands. Metal paints the cornice, painted gives closed houses pale sashes. Mends lets some bricks differ.
local M = require("games.linden.scenery.materials")
local iron, bronze = M.iron+0x353c3e, M.iron+0x806444
local stone, render, brick = M.exterior(M.concrete), M.exterior(M.plaster), M.exterior(M.brick)
local limestone, ash, buff = stone+0xb5a991, stone+0x595850, render+0xc1ac89

local schemes = {
    estate = require("games.linden.klint.houses.residential.estate_schemes"),
    tenement = require("games.linden.klint.houses.residential.tenement_schemes"),
    mill = {
        {base=ash, trim=M.iron+0x854531, frame=iron, piers=1},
        {base=M.salt+0x4a3531, trim=stone+0x938872, frame=stone+0x827766, ribbon=true},
    },
    loft = {
        {base=M.iron+0x30403e, trim=buff, frame=brick+0x63372a, piers=1},
        {base=ash, trim=stone+0xa39477, frame=iron, piers=2},
        {base=M.salt+0x583533, trim=limestone, frame=render+0xaa9b80, piers=1},
    },
    luxury = {
        {base=stone+0x837362, trim=limestone, frame=stone+0xb8ab93, piers=1, field=0x4f4a42},
        {base=stone+0xb6a789, trim=stone+0xd3c5a9, frame=stone+0xa59a86, piers=1, field=0x5d4a3e},
        {base=stone+0x58534a, trim=buff, frame=bronze, belt=3},
    },
    quay = {
        {base=ash, trim=stone+0x988b72, frame=brick+0x572e21, piers=1, field=stone+0x6d6658},
        {base=M.salt+0x673c2e, trim=stone+0xb3a081, frame=iron, piers=1},
    },
    finance = {
        {base=stone+0x474a48, trim=bronze, frame=iron},
        {base=stone+0x978c77, trim=limestone, frame=bronze},
    },
}

return schemes
