local Site = require("games.linden.klint.tides.site")
local Bar = {id="klinttidesbar",name=Site.name,label="Theke auf dem Festdeck",
    stock={"water","coffee","cola","beer","spirit","pastry"}}

-- The till lies in the middle of the guest edge of the counter.
Bar.x,Bar.z = Site.point(6.46,Site.feast.v)

return Bar
