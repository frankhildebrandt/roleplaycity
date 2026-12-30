local cloth = require("games.linden.placements.cloth")

return function(objects)
    for id, loose in pairs(cloth) do objects:define(id, {cloth = loose}) end
    -- An imported manifest with the same ID replaces a draft.
    objects:define("seehaus", {
        draft = {
            {x = -7, w = 0.3, h = 4, d = 10}, {x = 7, w = 0.3, h = 4, d = 10},
            {z = -5, w = 14, h = 4, d = 0.3},
            {x = -4.25, z = 5, w = 5.5, h = 4, d = 0.3}, {x = 4.25, z = 5, w = 5.5, h = 4, d = 0.3},
            {y = 4.25, w = 15, h = 0.5, d = 11, color = 0x33746c},
        },
    })
    objects:define("bugholzstuhl", {seats = {{}}})
    -- Keep the terminal cushions visible with the frames across the full width of the hall.
    objects:define("ironhook_seat_teal", {range = 90})
    for _, id in ipairs({"ironhook_armchair_blue", "ironhook_armchair_chestnut"}) do
        objects:define(id, {seats = {{yaw = 0}}})
    end
    for _, id in ipairs({"cappuccino", "dessertteller", "beerentarte", "croissant", "kaffeedose",
                         "kaffeepaket", "blumenvase", "tulpen"}) do
        objects:define(id, {range = 32})
    end
    local seats = {{x = -0.46, z = 0.0725}, {x = 0.46, z = 0.0725}}
    objects:define("inselgut_bank", {seats = seats})
    objects:define("inselgut_bank_weiss", {seats = seats})
    objects:define("bank", {
        draft = {{w = 2.45, d = 0.65, h = 0.48, color = 0xae8057}},
        seats = {{x = -0.56, z = 0.0725}, {x = 0.56, z = 0.0725}},
    })
    objects:define("stuhl", {
        draft = {{w = 0.54, d = 0.54, h = 0.48, color = 0x875b37}},
        seats = {{z = 0.0725}},
    })
    objects:define("kiefer", {
        draft = {{w = 0.4, h = 7, d = 0.4, color = 0x734931}, {w = 3, d = 3, h = 5, y = 6, color = 0x496d46}},
    })
    objects:define("pavillon", {
        draft = {
            {x = -2.4, z = -1.9, w = 0.2, d = 0.2, h = 3}, {x = 2.4, z = -1.9, w = 0.2, d = 0.2, h = 3},
            {x = -2.4, z = 1.9, w = 0.2, d = 0.2, h = 3}, {x = 2.4, z = 1.9, w = 0.2, d = 0.2, h = 3},
            {y = 3.1, w = 5.6, h = 0.2, d = 4.6, color = 0xeb9f51},
        },
    })
end
