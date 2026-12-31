local tug = require("games.linden.klint.airport.airfield.tug")
local Cart = require("games.linden.klint.airport.airfield.cart")
local Luggage = require("games.linden.klint.airport.airfield.luggage")

local function train(k)
    if k.detail==3 then return end
    tug(k:at(-3.33,0,0))
    Cart.draw(k)
    Cart.draw(k:at(3.33,0,0))
    Luggage.draw(k,Cart.deck)
end

return function(site)
    site.part(train,110,13120,-9)
    site.solid(110,13120,9.3,1.59,1.97,0,-9)
end
