local Look = require("games.linden.character.look")
local Outfit = require("games.linden.character.outfit")
local Postures = require("games.linden.postures")
local Ranks = require("games.linden.duty.ranks")
-- What the own figure can change to. The server only knows the furniture, so the client also minds the skirt.
local Choice = {}

-- The garment that rules some poses out, if any. Uniforms have trousers.
function Choice.skirt(me)
    if Ranks.uniform(me.state.duty) then return end
    local cut = Outfit.skirt(Look.decode(me.state.look))
    return cut or nil
end

-- Ask the server for the next pose on the furniture below, or for the one before with a direction of -1.
function Choice.step(world, me, direction)
    local id = Postures.next(me.state, Postures.support(world, me), Choice.skirt(me), direction)
    return "pose:" .. (id or 0)
end

return Choice
