-- The house colours and the words of the screens: Berth on the machines of its car parks, Hookline Recovery at the counter of its yard.
local Impound = require("games.linden.ownership.impound")
local Look = {}

local berth = {title = "Berth", ground = 0x12323b, field = 0x1f4b57, hover = 0x2d6270, rule = 0x2a5260,
               accent = 0xf3c969, soft = 0xaac8cb,
               empty = "Du hast noch keinen eigenen Wagen", pay = "Jetzt bestellen"}
local hookline = {title = "Hookline", ground = 0x182e47, field = 0x284765, hover = 0x365b80, rule = 0x2c4b69,
                  accent = 0xffbf3c, soft = 0xb4c6d8,
                  empty = "Hier steht kein Wagen von dir", pay = "Jetzt auslösen"}

function Look.of(place)
    return place == Impound and hookline or berth
end

return Look
