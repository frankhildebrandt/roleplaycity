local Programmes = require("games.linden.klint.rooftops.programmes")
local Rooftops = require("games.linden.scenery.rooftops")

-- Dress one flat roof. The style names the tone of the quarter or the use of the house.
return function(k,field,y,style,seed,look,blocked)
    local programme,roofing = Programmes.of(style,seed,field.w*field.d)
    Rooftops.draw(k,field,y,Rooftops.plan(field,blocked,programme,seed),roofing,look,seed)
end
