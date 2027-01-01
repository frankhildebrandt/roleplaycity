-- The rule for what somebody holds while cuffs close around their hands. It stands here alone, so it is easy to change:
-- the things move into the pockets, the bag on the back or the one at the hip, never into a bag in the other hand.
-- Whatever finds no room there stays in its hand, where nobody can use, move or lay it down until the cuffs are off.
-- Nothing ever falls to the ground.
local Carried = require("games.linden.economy.carried")
local Luggage = require("games.linden.economy.luggage")
local hands = {Luggage.places.left, Luggage.places.right}

return function(e)
    local slots, held, rest = e.worn.slots, {}, {}
    for i, hand in ipairs(hands) do held[i], slots[hand] = slots[hand], nil end
    for i = 1, #hands do
        if held[i] and not Carried.store(e, held[i]) then rest[i] = held[i] end
    end
    for i, hand in ipairs(hands) do slots[hand] = rest[i] end
end
