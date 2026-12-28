local Torso = require("games.linden.character.torso")
local Look = require("games.linden.character.look")
local Cosmetics = require("games.linden.character.cosmetics")
local Costumes = require("games.linden.character.costumes")
local Hair = require("games.linden.character.hair_catalog")
local Outfit = require("games.linden.character.outfit")
local Layers = require("games.linden.character.layers")
local Wardrobe = {}
local directory = "assets/characters/"
local rigs = {}
local surfaces = setmetatable({}, {__mode = "v"})
local meshes = setmetatable({}, {__mode = "v"})

local bodies = {"male", "female"}
local hairstyles = {"short02", "short01", "short04", "afro01", "bob02", "ponytail01", "braid01", "long01",
                    false, "short03", "bob01"}
-- Diffuse maps range from nearly black curls to pale, straight locks.
local hairLightness = {61, 29, 36, 8, 148, 61, 48, 42, 0, 68, 51}
local clothes = {"male_casualsuit01", "male_casualsuit05", "male_elegantsuit01",
                 "male_casualsuit06", "male_casualsuit02", "male_casualsuit03", "male_worksuit01"}
local jackets = {[2] = 2, [3] = 3, [4] = 9}
local patterns = {[8] = 4, [9] = 2}
local denim = {[2] = 0xffffff, [4] = 0x798572, [5] = 0xc3a980, [6] = 0x515261}
local collarAngles = {0.36, 0.51, 0.24, 0.12, 0.12, 0.15, 0.16}
local iris = {"brown", "green", "blue", "grey", "bluegreen", "brownlight", "deepblue", "ice"}
local brows = {"brows", "arched", "fine", "heavy", "natural"}
local glasses = {"frame", "reader", "round"}
local complexion = {
    {1, 0xffffff}, {1, 0xf2ddcd}, {2, 0xe9c5af}, {2, 0xd3aa8c}, {3, 0xffffff}, {3, 0xb89c91},
}
Wardrobe.hair = {0x251e1c, 0x513425, 0x825132, 0xb3794f, 0xd2ab76, 0x956456, 0xb8b6ae,
                 0x812d27, 0x493854}
Wardrobe.dye = {0xffffff, 0x78a4aa, 0xc36d5f, 0xdfb66f, 0x7680b3, 0x504f59, 0x91ab71, 0xbc809e}
Wardrobe.pants = {0xffffff, 0x32405a, 0x675654, 0xa39a80, 0x566149, 0x48515e, 0x845060, 0x292934}

local function originalUpper(look)
    return jackets[look.jacket] or look.outfit
end

-- Match accessory clearance to the outermost garment.
function Wardrobe.upper(look)
    return Outfit.cut(look) or originalUpper(look)
end

-- Use the short tucked cut under hats and restore the chosen style on removal.
local function haircut(look)
    if look.hat > 1 and look.hair ~= 9 then return 3 end
    return look.hair
end

-- Only these cuts lie on the chest and follow a neckline. All others keep their mesh when the clothes change.
local function long(cut)
    return Hair.cuts[cut][2] == 3
end

-- Tails, braids and salon cuts follow the hair joints more closely than long01.
local function clearance(cut, angle)
    if cut == 8 then return angle end
    return angle * (cut == 7 and 0.75 or 0.40)
end

-- Preserve the original drape unless the outer garment has a raised collar.
function Wardrobe.collar(look)
    if Outfit.mascot(look) then return end
    local cut = haircut(look)
    if not long(cut) then return end
    local upper, collar = Outfit.cut(look)
    if collar then return clearance(cut, collar(look)) end
    if cut == 6 or cut == 7 then return end
    upper = upper or originalUpper(look)
    return collarAngles[patterns[upper] or upper] + 0.025 * math.max(0, look.build - 5)
end

local function shirt(look, add, upper, name, dye, shape)
    local accent = dye
    if upper == 7 then
        dye = 0xffffff
    elseif upper == 8 then
        dye = 0xc3bfb7
    elseif upper == 9 then
        if look.dye == 1 then dye = 0xf6a04e end
        accent = 0x344354
    end
    add("upper" .. upper, name .. ".jpg", 4, dye, shape).accent = accent
end

-- Preserve the original single draw call only when both halves of a set are visible.
local function dress(look, add, skin, tone, shape, newUpper, newLower)
    local lower = look.trousers or look.outfit
    local matching = lower == look.outfit and clothes[lower]
    local pants = Wardrobe.pants[look.pants]
    if not newUpper then
        local upper = originalUpper(look)
        local pattern = patterns[upper] or upper
        local name, dye = clothes[pattern], Wardrobe.dye[look.dye]
        add("trim" .. pattern, skin, 1, tone, shape)
        if look.duty then
            return require("games.linden.duty.appearance").fit(look, add, shape, bodies[look.body])
        end
        if not newLower and matching and upper == lower then
            add(name, name .. ".jpg", 4, dye, shape).accent = pants
            return
        end
        shirt(look, add, upper, name, dye, shape)
    end
    if not newLower and clothes[lower] then
        local original = matching and denim[lower]
        if not original and look.pants == 1 then pants = denim[lower] or pants end
        local mesh = (original and "denim" or "trousers") .. lower
        add(mesh, clothes[lower] .. ".jpg", 4, nil, shape).accent = pants
    end
end

local function morphs(look)
    local targets = {["profile" .. look.profile] = 1, age = (look.age - 1) / 2}
    Torso.bind(targets, look)
    targets.round, targets.square = math.max(0, 5 - look.shape) / 4, math.max(0, look.shape - 5) / 4
    for _, key in ipairs(Look.morphs) do
        local value = 2 * (look[key] - 1) / (Look.limits[key] - 1) - 1
        targets[key .. (value < 0 and "-decr" or "-incr")] = math.abs(value)
    end
    return targets
end

-- Cache ink as part of the skin only. An outfit change can keep the same painted surfaces.
local function surface(file, body, ink)
    local key = file
    if ink and ink ~= "" then key = file .. ":" .. ink end
    if not surfaces[key] then
        local path = directory .. file
        surfaces[key] = key == file and Surface.new(path) or Surface.new(path, body, ink)
    end
    return surfaces[key]
end

function Wardrobe.fit(look, ink)
    -- Lua cannot see the memory owned by the GPU when cycling through outfits.
    collectgarbage("step", 128)
    local body = bodies[look.body]
    rigs[body] = rigs[body] or Rig.new(directory .. body .. ".glb")
    local rig, targets, parts = rigs[body], morphs(look), {}
    local animated = {"blink" .. look.profile, "speech", "smile", "brow"}
    local function add(name, file, kind, color, shape, library)
        local key = Torso.key(body, name, shape, targets)
        local mesh = meshes[key] or (library or rig):part(name, targets, animated)
        meshes[key] = mesh
        local texture = surface(file, look.body, kind == 1 and ink)
        parts[#parts + 1] = {mesh = mesh, texture = texture, kind = kind, color = color or 0xffffff,
                             transparent = kind == 8 or kind == 10}
        return parts[#parts]
    end
    local tone = complexion[look.skin]
    local skin = body .. tone[1] .. look.age .. ".jpg"
    local function lowerSkin()
        return surface("layers-" .. skin, look.body, ink)
    end
    -- The stylised torso needs an ink-only mask. Never substitute a skin photograph.
    local function studioMask()
        local code = ink or ""
        local key = "canvas:" .. body .. ":" .. code
        if not surfaces[key] then surfaces[key] = Surface.new(look.body, code) end
        return surfaces[key]
    end
    if Outfit.mascot(look) then
        Costumes.fit(look, add, parts, targets, animated, lowerSkin)
        return rig:pose(), parts
    end
    local cut, color = haircut(look), Wardrobe.hair[look.color]
    local hair = hairstyles[cut]
    local head = table.concat({look.profile, look.shape, look.age})
    local bodyShape = look.build .. look.fitness
    local eyes = head .. look.spacing .. look.eyeSize .. look.tilt .. look.fold
    local mouth = head .. look.lips .. look.width .. look.mouthY .. look.corners
    local shape = {}
    for i, key in ipairs(Look.morphs) do shape[i] = look[key] end
    local face = head .. table.concat(shape)
    add("skin", skin, 1, tone[2], face)
    local beard = Wardrobe.hair[look.beardColor - 1] or color
    parts[1].accent, parts[1].variant = beard, look.beard - 1 + 8 * (look.freckles - 1)
    local upper, lower, legs = Outfit.fit(look, add, parts, targets, animated, lowerSkin, studioMask)
    if not look.studio then dress(look, add, skin, tone[2], bodyShape, upper, lower) end
    Layers.fit(look, add, parts, targets, animated, lowerSkin, legs, lower, studioMask)
    local opening = long(cut) and targets.opening or nil
    targets.opening = nil
    add("eyes", iris[look.eyes] .. ".png", 3, nil, eyes)
    add("teeth", "teeth.jpg", 7, 0x997e74, mouth)
    local brow = brows[look.brows]
    add(brow, brow .. ".png", 5, color, eyes .. look.browHeight .. look.browTilt)
    Cosmetics.apply(look, parts[1], add("lashes", "lashes.png", 6, nil, eyes))
    local masked = Outfit.masked(look)
    if (look.mask == 1 or masked) and (look.beard == 3 or look.beard >= 5) then
        local layer = add("skin", skin, 11, beard, face)
        layer.variant = look.beard - 1
    end
    local frame = not masked and glasses[look.glasses - 1]
    if frame then
        local fit = head .. math.max(0, look.nose - 5) .. math.max(0, look.depth - 4)
        local glassesPart = add(frame, frame .. ".png", 9, nil, fit)
        glassesPart.variant = frame == "reader" and 1 or 0
    end
    targets.opening = opening
    if cut > 11 then
        local pack = ("styles-%s-%d"):format(body, 1 + math.floor((cut - 12) / 20))
        rigs[pack] = rigs[pack] or Rig.new(directory .. pack .. ".glb")
        local style = Hair.cuts[cut][4]
        add(style, "strands.png", 2, color, head, rigs[pack]).variant = 85 / 255
        add(style, "strands.png", 8, color, head, rigs[pack]).variant = 85 / 255
    elseif hair then
        targets.glasses = frame and 1 or 0
        local fit = head .. targets.glasses
        local level = hairLightness[cut] / 255
        add(hair, hair .. ".png", 2, color, fit).variant = level
        add(hair, hair .. ".png", 8, color, fit).variant = level
        local locks = add(hair .. "_locks", hair .. ".png", 10, color, fit)
        locks.near, locks.variant = true, level
    end
    return rig:pose(), parts
end

return Wardrobe
