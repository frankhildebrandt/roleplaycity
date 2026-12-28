local Torso = require("games.linden.character.torso")
local Footwear = require("games.linden.character.footwear")
local Stockings = require("games.linden.character.stockings")
local Underwear = require("games.linden.character.underwear")
local Layers = {}
local directory = "assets/characters/"
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Surface 14 uses variants 1–5 for shorts, 6–8 for socks, 9–11 for gloves and 12–14 for shoes.
local shorts = {0x233d61, 0xa5422e, 0x344c6c, 0x23252d, 0x565e68}
local socks = {0x303138, 0xe7e5df, 0x213554}
local gloves = {[2] = 0x252328, [3] = 0x71412d, [4] = 0x727978}
local shoes = {0xffffff, 0xe9e5db, 0x894527}

-- Use the same stylised torso and opaque briefs on both studio rigs.
local function studio(look)
    return {
        body = look.body, build = look.build, fitness = look.fitness,
        bra = 17, braColor = 1, braPrint = 1, briefs = 5, briefsColor = 1, briefsPrint = 1,
    }
end

-- Stockings need the exposed skin mesh, even under the default shoes.
local function footwear(look, add, mesh, wear, covered, targets, stockings)
    if covered and not stockings and look.shoes == 1 and look.socks == 1 then
        add("shoes03", "shoes03.jpg", 4)
        return
    end
    local name = "feet"
    if shoes[look.shoes] then
        local pair = add("shoes03", "shoes03.jpg", 14, shoes[look.shoes])
        pair.mesh, pair.variant = mesh("footwear"), 11 + look.shoes
        name = "ankles"
    end
    local color = not stockings and socks[look.socks]
    targets.tucked = covered and 1 or 0
    return wear(color and name .. "Sock" or name, color, 5 + look.socks, targets.tucked)
end

-- The extra library shares the main pose, skin texture and body morphs.
function Layers.fit(look, add, parts, targets, animated, lowerSkin, legs, lower, studioMask)
    local body = bodies[look.body]
    local skin = parts[1]
    local function mesh(name, shape)
        local key = Torso.key(body, name, shape, targets)
        if not meshes[key] then
            rigs[body] = rigs[body] or Rig.new(directory .. "layers-" .. body .. ".glb")
            meshes[key] = rigs[body]:part(name, targets, animated)
        end
        return meshes[key]
    end
    local function wear(name, color, variant, cut)
        local shape = look.build .. look.fitness .. (cut or "")
        parts[#parts + 1] = {
            mesh = mesh(name, shape), texture = color and skin.texture or lowerSkin(), kind = color and 14 or 1,
            color = color or skin.color, variant = color and variant or 0, transparent = false,
        }
        return parts[#parts]
    end

    if look.studio then
        Underwear.fit(studio(look), add, parts, targets, animated, lowerSkin, true, true, studioMask)
        targets.tucked = 0
        wear("feet", nil, 0, targets.tucked)
        return
    end
    if not look.duty and not lower and (look.trousers or look.outfit) == 8 then
        local cut = shorts[look.lower] and look.lower or 5
        targets.short = (cut == 3 or cut == 4) and 1 or 0
        wear("shorts", shorts[cut], cut, targets.short)
        legs = wear("legs")
    end
    local stockings = not look.duty and look.stockings ~= 1 and Stockings.names[look.stockings] ~= nil
    local feet
    if not look.duty and look.shoeCut ~= 1 and Footwear.names[look.shoeCut] then
        feet = Footwear.fit(look, add, parts, targets, animated, lowerSkin, not legs, stockings)
    else
        feet = footwear(look, add, mesh, wear, not legs, targets, stockings)
    end
    if stockings then Stockings.fit(look, legs, feet) end
    if gloves[look.gloves] then wear("gloves", gloves[look.gloves], 7 + look.gloves) end
end

return Layers
