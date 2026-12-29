local street = require("games.linden.character.accessories.mask_street")
local work = require("games.linden.character.accessories.mask_work")
local scene = require("games.linden.character.accessories.mask_scene")
local shops = require("games.linden.character.accessories.mask_shops")
local kai = require("games.linden.character.accessories.kaizeug.panels")

-- Keep the published cut numbers independent of the order in the shop.
return {
    [5] = street.scarf, [6] = street.jersey, [7] = street.courier, [8] = street.crew,
    [9] = work.cup, [10] = work.filters, [11] = work.fold, [12] = work.grid,
    [13] = scene.studs, [14] = scene.zip, [15] = scene.pulse, [16] = scene.chains,
    [17] = shops.wash, [18] = shops.denim,
    [21] = require("games.linden.character.accessories.mask_spray"),
    [23] = kai.jaw, [26] = kai.wind,
}
