-- Every place in Klint with a resident DJ and a bartender of its own: the three halls behind a facade and the beach club.
local Venues = {}
for i,site in ipairs(require("games.linden.klint.clubs.sites")) do Venues[i] = site end
Venues[#Venues+1] = require("games.linden.klint.saltlight.site")
return Venues
