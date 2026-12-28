local Fabrics = require("games.linden.character.fabrics")
local Brims = require("games.linden.character.accessories.hat_brims")
local Caps = require("games.linden.character.accessories.hat_caps")
local Winter = require("games.linden.character.accessories.hat_winter")
local Festival = require("games.linden.character.accessories.hat_festival")
local Headwear = {names = {"Standard"}}
local cuts = {}

-- Append only. The first entry delegates to the original four hat settings.
local function add(name, build)
    local id = #Headwear.names + 1
    Headwear.names[id], cuts[id] = name, build
end

add("Südwester", Brims.oilskin)
add("Schiffermütze", Caps.skipper)
add("Fischerhut", Brims.bucket)
add("Sonnenstrohhut", Brims.sun)
add("Baskenmütze", Caps.beret)
add("Schiebermütze", Caps.flat)
add("Westernhut", Brims.western)
add("Radmütze", Caps.cycling)
add("Bommelmütze", Winter.pom)
add("Blütenkranz", Festival.flowers)
add("Leuchtturmhut", Festival.lighthouse)
add("Glockenhut", Brims.cloche)
add("Kreissäge", Brims.boater)
add("Fliegermütze", Winter.aviator)
add("Dreispitz", Festival.tricorn)
add("Papierboot", Festival.boat)

function Headwear.worn(look)
    return (look.headwear or 1) > 1 or (look.hat or 1) > 1
end

-- Mix each RGB channel with black for the lining and white for the piping.
function Headwear.build(mesh, look, far)
    local dye = Fabrics.palette[look.hatColor or 1]
    local lining = dye - bit.rshift(bit.band(dye, 0xfcfcfc), 2)
    local piping = dye + bit.rshift(bit.band(0xffffff - dye, 0xf8f8f8), 3)
    local contrast = dye == Fabrics.palette[2] and Fabrics.palette[8] or 0xffe6c1
    cuts[look.headwear](mesh, far, dye, lining, piping, contrast)
end

return Headwear
