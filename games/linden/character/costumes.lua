local Fabrics = require("games.linden.character.fabrics")
local Torso = require("games.linden.character.torso")
local Costumes = {}
local bodies = {"male", "female"}
local rigs = {}
local meshes = setmetatable({}, {__mode = "v"})

-- Keep these saved indices in the same order as the two costume libraries.
Costumes.names = {
    "Kein Kostüm", "Matrosenanzug", "Freibeuter", "Harlekin", "Kürbisfest", "Uhrwerk",
    "Fjordfest", "Rabenfrack", "Waldgeist", "Korallenriff", "Sternwarte", "Eulenball",
    "Blütentanz", "Nordlicht", "Nachtfalter", "Drachenflug", "Bär", "Giraffe", "Pailletten-Einhorn",
}

-- Each cut has a preferred lining and an alternative for similar dyes.
local accents = {
    false, {2, 1}, {5, 6}, {3, 2}, {16, 7}, {7, 6}, {2, 6}, {9, 3}, {15, 16}, {10, 14},
    {7, 1}, {7, 6}, {10, 16}, {13, 14}, {7, 3}, {8, 3}, {2, 6}, {6, 7}, {13, 14},
}

-- Keep at least one colour channel a quarter of its range apart.
local function lining(cut, dye)
    local first, second = unpack(accents[cut])
    local color = Fabrics.palette[first]
    for shift = 0, 16, 8 do
        local a = bit.band(bit.rshift(color, shift), 255)
        local b = bit.band(bit.rshift(dye, shift), 255)
        if math.abs(a - b) >= 64 then return color end
    end
    return Fabrics.palette[second]
end

-- A mascot replaces the entire avatar, including hands, shoes and facial features.
function Costumes.mascot(look)
    local cut = look.costume
    return (cut == 17 or cut == 18 or cut == 19) and not look.duty and not look.studio
end

-- Keep the saved glasses and face covering for when the mask comes off.
function Costumes.masked(look)
    return Costumes.mascot(look) or (look.costume == 12 and not look.duty and not look.studio)
end

-- Keep the face free of prints. Embroidery, glints and mane colours stay legible on every dye.
local function animal(add, cut, dye, shape, rig)
    local function plush(tag, color)
        add("costume" .. tag .. cut, Fabrics.texture, 15, color, shape, rig).variant = 1
    end
    plush("Plush", dye)
    plush("Ink", 0x221626)
    plush("Milk", 0xfff8e9)
    plush("Rose", cut == 19 and 0xff7dbc or 0xda4f54)
    plush("Gold", 0xffbf43)
    if cut == 19 then
        plush("Sea", 0x35e6dc)
        plush("Iris", 0x9560ee)
    end
end

-- Only outfits with open cuffs leave legs for the stocking and footwear layers.
function Costumes.fit(look, add, parts, targets, animated, lowerSkin)
    local cut = look.costume
    if not accents[cut] or look.duty or look.studio then return end
    local body = bodies[look.body]
    rigs[body] = rigs[body] or Rig.new("assets/characters/costumes-" .. body .. ".glb")
    local rig, shape = rigs[body], look.build .. look.fitness
    local dye = Fabrics.palette[look.costumeColor] or Fabrics.palette[1]
    local pattern = Fabrics.prints[look.costumePrint] and look.costumePrint or 1
    add("costume" .. cut, Fabrics.texture, 15, dye, shape, rig).variant = pattern
    add("costumeAccent" .. cut, Fabrics.texture, 15, lining(cut, dye), shape, rig).variant = 1

    if Costumes.mascot(look) then return animal(add, cut, dye, shape, rig) end

    local texture = lowerSkin()
    local function skin(name)
        local key = Torso.key(body, name, shape, targets)
        local mesh = meshes[key] or rig:part(name, targets, animated)
        meshes[key] = mesh
        local part = {mesh = mesh, texture = texture, color = parts[1].color,
                      kind = 1, variant = 0, transparent = false}
        parts[#parts + 1] = part
        return part
    end
    skin("costumeTrim" .. cut)
    return skin("costumeLegs" .. cut)
end

return Costumes
