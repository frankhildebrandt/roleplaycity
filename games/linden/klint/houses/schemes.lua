-- The materials and the order of a street wall by style.
-- The street wall, upper storeys and exposed structure age differently. A field is the panel between the windows of two
-- storeys, which joins them to tall slots between piers in the colour of the wall. A belt is the number of storeys from one course to the next.
-- Optional: walls replaces the palette of the style and runs up to the top storey. Axes counts the bays between two piers from
-- both corners, stripe colours the wall between the slots of such a group. Heads names the lintels, courses joins them and the
-- sills to bands. Metal paints the cornice, painted gives closed houses pale sashes. Mends lets some bricks differ.
-- Works builds the walls of a factory instead, crown names their end at the sky.
local M = require("games.linden.scenery.materials")
local Looks = require("games.linden.klint.houses.industrial.looks")
local iron, bronze = M.iron+0x353c3e, M.iron+0x806444
local stone, render, brick = M.exterior(M.concrete), M.exterior(M.plaster), M.exterior(M.brick)
local limestone, ash, buff = stone+0xb5a991, stone+0x595850, render+0xc1ac89

local schemes = {
    residents = Looks.residents, mill = Looks.mill, loft = Looks.loft, quay = Looks.quay,
    estate = require("games.linden.klint.houses.residential.estate_schemes"),
    tenement = require("games.linden.klint.houses.residential.tenement_schemes"),
    luxury = {
        {base=stone+0x837362, trim=limestone, frame=stone+0xb8ab93, piers=1, field=0x4f4a42},
        {base=stone+0xb6a789, trim=stone+0xd3c5a9, frame=stone+0xa59a86, piers=1, field=0x5d4a3e},
        {base=stone+0x58534a, trim=buff, frame=bronze, belt=3},
    },
    finance = {
        {base=stone+0x474a48, trim=bronze, frame=iron},
        {base=stone+0x978c77, trim=limestone, frame=bronze},
    },
}

return schemes
