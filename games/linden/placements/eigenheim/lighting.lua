local Lamps = require("games.linden.placements.lamps")

-- Height and forward offsets put the source just beyond the shade or the stove glass.
local fixtures = {
    eigenheim_deckenlicht = {-.24, 0, 5.2, 0xffe6bf, .55},
    eigenheim_korbleuchte = {-.88, 0, 5.35, 0xffda9b, .52},
    eigenheim_pendel = {-1.54, 0, 5.25, 0xffe1ad, .44},
    eigenheim_wegleuchte = {.84, 0, 3.65, 0xffce81, .46, true},
    eigenheim_paketstele = {1.154, .424, 2.93, 0xffdb9e, .46, true},
    eigenheim_ofen = {.72, .46, 2.67, 0xff7a3a, .38},
    eigenheim_kaminwand = {.54, .44, 3.3, 0xff8e47, .44},
    motel_tischlampe = {.364, .22, 2.3, 0xffd18a, .42},
    motel_wandleuchte = {-.098, .41, 3.74, 0xffd99b, .5, true},
    kneipe_wandlaterne = {0, .54, 4.65, 0xffcf81, .87, true},
    kneipe_windlicht = {.27, 0, 1.76, 0xffbd6f, .34, true},
    polizei_schreibtischlampe = {.24, .27, 2.35, 0xffe4be, .41},
}

fixtures.gezeiten_windlicht = fixtures.kneipe_windlicht
fixtures.klint_kamin_flint = fixtures.eigenheim_kaminwand
fixtures.klint_kamin_crown = fixtures.eigenheim_kaminwand
fixtures.klint_wohn_korbleuchte = fixtures.eigenheim_korbleuchte
fixtures.klint_wohn_tischlampe = fixtures.motel_tischlampe

return function(items, first)
    local lights = {}
    for i = first, #items do
        local item = items[i]
        local spec = fixtures[item.shape.id]
        if spec then
            local dy, dz, range, color, power, open = unpack(spec)
            lights[#lights+1] = {
                x = item.x + item.s*dz, z = item.z + item.c*dz, y = item.y + dy*item.scale,
                fire = spec == fixtures.eigenheim_ofen or spec == fixtures.eigenheim_kaminwand,
                radius = range, color = color, power = power, open = open,
            }
        end
    end
    return Lamps.all(lights)
end
