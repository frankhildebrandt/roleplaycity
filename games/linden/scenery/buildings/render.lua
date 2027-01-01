local Materials = require("games.linden.scenery.materials")

-- The house colours shared by cottages and blocks of flats: five coats of plaster and one brick.
local walls = Materials.palette(Materials.plaster, {0xdba77e, 0xdec89e, 0xe9d9c0, 0xd0985c, 0xa2b4a1})
table.insert(walls, 3, Materials.brick + 0xbc7360)
return walls
