local kinds = require("games.linden.consume.kinds")
local poured = {bottle = true, cup = true, straw = true}
local nearby = 9

-- A cap or a small grip in the bag as soon as somebody in earshot starts. Whoever comes into view later is only noted.
return function(bus, actors)
    local meals = {}
    for id, actor in pairs(actors) do
        local meal = actor.state.consume or false
        if meal and bus.meals[id] == false then
            local gain, pan = bus:locate(actor, nearby)
            bus.bank:play("action", poured[kinds(meal).kind.name] and "cap" or "take", 0.5 * gain, pan)
        end
        meals[id] = meal
    end
    bus.meals = meals
end
