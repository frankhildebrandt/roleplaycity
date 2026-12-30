-- Thin tops show the colour and the edges of the bra below them. Surface 15 marks them with bit 22.
local Torso = require("games.linden.character.torso")
local Sheer = {strength = 0, bit = 2^22}
local tones = {0xe2ad90, 0xd39c7c, 0xb9805f, 0x9c6748, 0x6e432c, 0x4b2d20}
local maps = setmetatable({}, {__mode = "v"})

-- Rasterise the bare torso first, then the bra. The nearest surface wins in both views.
function Sheer.fit(look, cloth, dye, targets, animated, library, own)
    if Sheer.strength <= 0 then return end
    local shape = look.build .. look.fitness
    local key = table.concat({Torso.key(look.body, look.bra, shape, targets), look.skin, dye, Sheer.strength}, ":")
    if not maps[key] then
        local below = SheerMap.new(Sheer.strength)
        local tone = tones[look.skin]
        targets.silhouette = true
        for _, name in ipairs({"arms", "waist"}) do below:add(library:part(name, targets, animated), tone, false) end
        below:add(own:part("torso" .. look.bra, targets, animated), tone, false)
        below:add(own:part("bra" .. look.bra, targets, animated), dye, true)
        targets.silhouette = nil
        maps[key] = Surface.new(cloth.texture, below)
    end
    cloth.texture = maps[key]
    cloth.variant = cloth.variant + Sheer.bit
end

return Sheer
