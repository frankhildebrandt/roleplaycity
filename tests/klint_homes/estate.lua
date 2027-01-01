-- Live a day at 15 Net Loft Road, from the street through house, garden and lounge up to the roof.
local Game = require("games.linden")
local Site = require("games.linden.klint.breakers.estate.site")
local Stock = require("games.linden.klint.homes.stock")
local usable = require("tests.usable")

local home
for _,b in ipairs(Stock.all()) do if b.address==Site.address then home = b end end
local x,z = Site.x,Site.z
local seats,beds = usable(require("engine.world").new(Game.layout),
    {home=home,x1=x-18,x2=x+44,z1=z-38,z2=z+35,start={x=x+7,z=z-Site.d/2-4}})
assert(seats>=100 and beds>=20)
print(("15 Net Loft Road · %d seats, %d places to lie down"):format(seats,beds))
