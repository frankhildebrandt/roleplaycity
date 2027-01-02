local Carried = require("games.linden.economy.carried")
local Weapons = require("games.linden.combat.weapons")

-- Whether everybody would see an article of this kind vanish out of this container. The index of the drawn weapon comes from
-- the state of its owner. A drawn weapon keeps its place in the bags, so nothing of its kind can go while it is in the hand.
return function(e, bag, id, drawn)
    local weapon = Weapons[drawn]
    return Carried.shown(e, bag) or weapon ~= nil and weapon.id == id
end
