local Masonry = require("games.linden.klint.houses.masonry")

-- A share between zero and one that belongs to a house and a place on it, equal on every visit and from every distance.
return function(seed,a,b)
    return Masonry.roll(seed+a*131+(b or 0)*797)/1000
end
