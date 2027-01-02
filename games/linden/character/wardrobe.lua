local Corvane = require("games.linden.character.corvane")
local Underwear = require("games.linden.character.underwear")
local Armwear = require("games.linden.character.armwear")
local BodyHair = require("games.linden.character.body_hair")
local Eyewear = require("games.linden.character.accessories.eyewear")
local Harness = require("games.linden.character.harness")
local Headwear = require("games.linden.character.accessories.headwear")
local Masks = require("games.linden.character.accessories.mask_layers")
local Torso = require("games.linden.character.torso")
local Look = require("games.linden.character.look")
local Cosmetics = require("games.linden.character.cosmetics")
local Dyes = require("games.linden.character.dyes")
local Costumes = require("games.linden.character.costumes")
local Coats = require("games.linden.character.coats")
local Beards = require("games.linden.character.beard_catalog")
local Hair = require("games.linden.character.hair_catalog")
local Outfit = require("games.linden.character.outfit")
local Layers = require("games.linden.character.layers")
local Face = require("games.linden.character.face")
local Fabrics = require("games.linden.character.fabrics")
local Materials = require("games.linden.character.materials")
local Openwork = require("games.linden.character.openwork")
local Sheer = require("games.linden.character.sheer")
local Photos = require("games.linden.character.skin_photos")
local Pieces = require("games.linden.character.separates")
local Stockings = require("games.linden.character.stockings")
local Tailoring = require("games.linden.character.tailoring")
local folds = require("games.linden.character.folds")
local Zoning = require("games.linden.character.zoning")
local Straps = require("games.linden.gear.straps")
local Wardrobe = {}
local Tops = require("games.linden.character.tops")
local bodyLod = Tops.procedural and os.getenv("RPC_BODY_LOD") ~= "0"
local outfitLod = bodyLod and os.getenv("RPC_OUTFIT_LOD") ~= "0"
local directory = "assets/characters/"
local rigs = {}
local surfaces = setmetatable({}, {__mode = "v"})
local fabricAtlas, streetPrints
local meshes = setmetatable({}, {__mode = "v"})

local bodies = {"male", "female"}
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
Wardrobe.hair = Dyes.natural
Wardrobe.dye = {0xffffff, 0x78a4aa, 0xc36d5f, 0xdfb66f, 0x7680b3, 0x504f59, 0x91ab71, 0xbc809e}
Wardrobe.pants = {0xffffff, 0x32405a, 0x675654, 0xa39a80, 0x566149, 0x48515e, 0x845060, 0x292934}

-- A standalone classic trouser keeps its original denim shade in the pattern picker too.
function Wardrobe.trouserColor(look)
    if (look.trousersColor or 1) > 1 then return Fabrics.palette[look.trousersColor - 1] end
    if look.pants == 1 and look.trousers ~= look.outfit and denim[look.trousers] then return denim[look.trousers] end
    return Wardrobe.pants[look.pants]
end

local function originalUpper(look)
    return jackets[look.jacket] or look.outfit
end

-- Match accessory clearance to the outermost garment.
function Wardrobe.upper(look)
    return Outfit.cut(look) or originalUpper(look)
end

-- Use the short tucked cut under hats and restore the chosen style on removal.
local function haircut(look)
    if Headwear.tucksHair(look) and look.hair ~= 9 then return 3 end
    return look.hair
end

-- Only these cuts lie on the chest and follow a neckline. All others keep their mesh when the clothes change.
local function long(cut)
    return Hair.cuts[cut][2] == 3
end

-- Open hair already hangs clear of everyday clothes. Only a higher collar or a hood turns it away.
local function clearance(angle)
    return 0.6 * math.max(0, angle - 0.30)
end

-- Return how far open hair leans away from the collar below it. All other cuts end above the clothes.
function Wardrobe.collar(look)
    if Costumes.head(look) then return end
    if not long(haircut(look)) then return end
    local upper, collar = Outfit.cut(look)
    if collar then return clearance(collar(look)) end
    upper = upper or originalUpper(look)
    return clearance(collarAngles[patterns[upper] or upper] + 0.025 * math.max(0, look.build - 5))
end

local function shirt(look, add, worn, upper, name, dye, shape)
    local print = Tailoring.print(look, "shirt")
    if print > 1 or (look.shirtColor or 1) > 1 or Materials.altered(look, "shirt") then
        worn.shirt = add("upper" .. upper, Fabrics.texture, 15, dye, shape)
        worn.shirt.variant = print
        return
    end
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
local function dress(look, add, targets, worn, skin, tone, shape, newUpper, newLower)
    local lower = look.trousers or look.outfit
    local matching = lower == look.outfit and clothes[lower]
    local pants = Wardrobe.trouserColor(look)
    if not newUpper then
        local upper = look.duty and originalUpper(look) or look.outfit
        local pattern = patterns[upper] or upper
        local name, dye = clothes[pattern], Fabrics.palette[(look.shirtColor or 1) - 1] or Wardrobe.dye[look.dye]
        add("trim" .. pattern, skin, 1, tone, shape)
        if look.duty then
            return require("games.linden.duty.appearance").fit(look, add, shape, bodies[look.body])
        end
        if not newLower and matching and upper == lower and not Coats.sleeve(look)
            and (look.shirtColor or 1) == 1 and (look.trousersColor or 1) == 1
            and Tailoring.print(look, "shirt") == 1 and (look.trousersPrint or 1) == 1
            and not Materials.altered(look, "shirt") and not Materials.altered(look, "trousers") then
            add(name, name .. ".jpg", 4, dye, shape).accent = pants
            return
        end
        shirt(look, add, worn, upper, name, dye, shape)
    end
    if not newLower and clothes[lower] then
        local original = matching and denim[lower]
        local mesh = (original and "denim" or "trousers") .. lower
        targets.trousers = true
        if (look.trousersPrint or 1) > 1 or (look.trousersColor or 1) > 1 or Materials.altered(look, "trousers") then
            worn.trousers = add(mesh, Fabrics.texture, 15, pants, shape)
            worn.trousers.variant = 8192 + (look.trousersPrint or 1)
        else
            add(mesh, clothes[lower] .. ".jpg", 4, nil, shape).accent = pants
        end
        targets.trousers = nil
    end
end

local function morphs(look)
    local targets = {["profile" .. look.profile] = 1, age = (look.age - 1) / 2}
    Torso.bind(targets, look)
    Face.bind(targets, look)
    targets.round, targets.square = math.max(0, 5 - look.shape) / 4, math.max(0, look.shape - 5) / 4
    for _, key in ipairs(Look.morphs) do
        local value = 2 * (look[key] - 1) / (Look.limits[key] - 1) - 1
        targets[key .. (value < 0 and "-decr" or "-incr")] = math.abs(value)
    end
    return targets
end

-- Cache ink as part of the skin only. An outfit change can keep the same painted surfaces.
local function surface(file, body, ink, group, owner, preparing)
    if file == Fabrics.texture then
        fabricAtlas = fabricAtlas or Surface.new(directory .. file)
        return fabricAtlas
    end
    if group and ink and ink.draft and not ink.draft:touches(group) then ink = ink.original end
    if type(ink) == "table" then
        local layered = ink.canvas or ink.draft
        if not layered then return surface(file, body, ink.base, group, owner, preparing) end
        ink.textures = ink.textures or setmetatable({}, {__mode="v"})
        local name = file or "canvas"
        local key = body .. ":" .. name
        if preparing then return ink.textures[key] ~= nil or Surface.prepare(directory .. file) end
        local texture = ink.textures[key]
        if not texture then
            texture = Surface.new(file and directory .. file or "", body, ink.base, layered, ink.draft or layered,
                                  ink.draft ~= nil)
            ink.textures[key] = texture
        end
        return Photos.use(ink.textures, key, texture, owner)
    end
    if not file then
        local code = ink or ""
        local key = "canvas:" .. body .. ":" .. code
        local texture = surfaces[key] or Surface.new(body, code)
        surfaces[key] = texture
        return texture
    end
    local key = file
    if ink and ink ~= "" then key = file .. ":" .. ink end
    if preparing then return surfaces[key] ~= nil or Surface.prepare(directory .. file) end
    local texture = surfaces[key]
    if not texture then
        local path = directory .. file
        texture = key == file and Surface.new(path) or Surface.new(path, body, ink)
        surfaces[key] = texture
    end
    return Photos.use(surfaces, key, texture, owner)
end

local function skinFile(look)
    return bodies[look.body] .. complexion[look.skin][1] .. look.age .. ".jpg"
end

-- Keep the two base rigs and the default faces ready for a covered first frame.
local defaults
function Wardrobe.warm(loading)
    if defaults then return end
    defaults = {surface(clothes[4] .. ".jpg")}
    for id, body in ipairs(bodies) do
        rigs[body] = rigs[body] or Rig.new(directory .. body .. ".glb")
        local look = Look.neutral()
        look.body = id
        surface(skinFile(look), id, nil, nil, defaults)
        loading:pulse()
    end
end

function Wardrobe.photos(look)
    local file = skinFile(look)
    return {body = look.body, face = file, layers = "layers-" .. file}
end

function Wardrobe.available(photos, ink, layers)
    return surface(layers and photos.layers or photos.face, photos.body, ink, nil, nil, true)
end

-- Lay straps in the background if the caller can wait. Another figure may finish the same ones first.
local function lay(rig, name, key, targets, animated, parts, pause)
    targets.straps = rig:lay(name, targets, animated)
    while not meshes[key] and not targets.straps:ready() do pause(parts, true) end
    local mesh = meshes[key] or rig:part(name, targets, animated)
    targets.straps = nil
    return mesh
end

-- "pause" is called after every part and may yield, so the work can spread over several frames. See Fitting.
function Wardrobe.fit(look, ink, pause)
    if not look.duty and not look.studio and (look.swim or 1) == 1 then look = Pieces.view(look) end
    if not streetPrints and (look.dress == 120 and look.dressGraphic == 2 or look.top == 226 or look.bottom == 176) then
        streetPrints = surface("street-prints.png")
        surface(Fabrics.texture):patterns(streetPrints)
    end
    -- Lua cannot see the memory owned by the GPU when cycling through outfits.
    collectgarbage("step", 128)
    local body = bodies[look.body]
    rigs[body] = rigs[body] or Rig.new(directory .. body .. ".glb")
    local rig, targets, parts = rigs[body], morphs(look), {worn = {}}
    local photoOwner = Tops.procedural and parts
    targets.bodyLod, targets.silhouette = bodyLod, (look.straps or "") ~= ""
    Face.rigs[look.body] = rig
    targets.picking = look.picking or look.studio
    local animated = {"blink" .. look.profile, "speech", "smile", "brow"}
    local sleeve, cropped = Coats.sleeve(look), Coats.cropped(look)
    local inside, insideKey, allowance
    local trousers, trousersKey, skirt
    local skin = skinFile(look)
    -- Fit the foundation before the outer cloth, keeping the draw order used by transparency and tattoos.
    local support, supportKey
    local function foundation()
        local name = "bra" .. look.bra
        local form = setmetatable({sculpted = 1, taut = 0, opening = Underwear.openings[look.bra] or 0,
            underShirt = 0, backEase = 1, outerSleeve = sleeve or 0, croppedJacket = cropped}, {__index = targets})
        local tag
        form.appliques, tag = Zoning.appliques(look, name)
        supportKey = Torso.key(body, name, look.build .. look.fitness .. "01", form)
        if sleeve then supportKey = supportKey .. ":" .. sleeve .. (cropped and "crop" or "") end
        if tag then supportKey = supportKey .. ":" .. tag end
        support = meshes[supportKey] or Underwear.library(look.body, "bra", look.bra):part(name, form, animated)
        meshes[supportKey] = support
    end
    local function add(name, file, kind, color, shape, library)
        local key = Torso.key(body, name, shape, targets)
        if sleeve and kind ~= 1 and (name:match("^upper%d") or name:match("^top")
            or name:match("^bra%d") or name:match("^vest%d") or name:match("^swimTop") or name:match("^dress")) then
            targets.outerSleeve, targets.croppedJacket = sleeve, cropped
            if kind == 15 then
                parts.underCoat = parts.underCoat or {}
                table.insert(parts.underCoat, #parts + 1)
            end
            key = key .. ":" .. sleeve .. (cropped and "crop" or "")
        elseif sleeve and (name:match("^openCoat%d") or name:match("^jacket%d")) then
            targets.jacketInside, targets.jacketAllowance = inside, allowance or 0.006
            targets.jacketTrousers = trousers
            key = key .. ":" .. (insideKey or "base") .. ":" .. (trousersKey or "bare")
        end
        local top = parts.worn.top
        local slot = name:match("^top") and "top" or name:match("^vest%d") and "vest"
        if slot and look.body == 2 and (look.bra or 1) > 1 and look.bra ~= 17 and (look.swimTop or 1) == 1 then
            if not support then foundation() end
            targets.foundation, targets.conformity = support, Materials.conformity(look, slot)
            key = key .. ":over:" .. supportKey .. ":" .. targets.conformity
        end
        if slot == "vest" and top and parts.trim and Corvane.sculpted(look.body, "top", look.top) then
            targets.jacketSkin, targets.jacketInside = parts.trim.mesh, top.mesh
            key = key .. ":over:" .. top.key
        elseif top and parts.trim and Corvane.sculpted(look.body, "top", look.top)
            and targets.jacketAllowance then
            local inner = parts.worn.vest or top
            local lining = parts.worn.vest and top or parts.worn.bra or parts.trim
            targets.jacketSkin, targets.jacketInside = lining.mesh, inner.mesh
            key = key .. ":over:" .. inner.key .. ":" .. (lining.key or "skin")
        elseif look.body == 2 and (targets.jacketAllowance or name:match("^coat%d")) then
            local form = setmetatable({sculpted = 1, opening = Torso.cups}, {__index = targets})
            local ref = Torso.key(body, "torsoBare", look.build .. look.fitness .. ":lining", form)
            local chest = meshes[ref] or Underwear.library(look.body):part("torsoBare", form, animated)
            meshes[ref] = chest
            targets.jacketSkin, targets.jacketInside = chest, inside or chest
            if not inside then targets.jacketAllowance = 0.045 end
        end
        local tag
        if kind == 15 then targets.appliques, tag = Zoning.appliques(look, name) end
        if tag then key = key .. ":" .. tag end
        -- Borders and ornaments follow the skirt they are sewn to.
        targets.skirt = skirt
        if support and name == "bra" .. look.bra then key = supportKey end
        local mesh = meshes[key] or targets.strapBed and pause and lay(library, name, key, targets, animated, parts, pause)
            or (library or rig):part(name, targets, animated)
        skirt = skirt or mesh:hangs() and mesh or nil
        targets.foundation, targets.conformity = nil, nil
        targets.appliques, targets.jacketSkin = nil, nil
        if targets.outerSleeve and not inside then
            inside, insideKey = mesh, key
            local light = name:match("^bra") or name:match("^swimTop")
            allowance = light and 0.022 or name:match("^vest") and 0.015 or 0.010
        end
        if targets.trousers and not trousers then trousers, trousersKey = mesh, key end
        targets.outerSleeve, targets.jacketInside, targets.jacketAllowance = nil, nil, nil
        targets.jacketTrousers, targets.croppedJacket, targets.skirt = nil, nil, nil
        meshes[key] = mesh
        local texture = type(file) == "string" and surface(file, look.body, kind == 1 and ink,
            look.studio and 1, file == skin and photoOwner) or file
        parts[#parts + 1] = {mesh = mesh, key = key, texture = texture, kind = kind, color = color or 0xffffff,
                             transparent = kind == 8, folds = {folds(name)}}
        local part = parts[#parts]
        if kind == 15 then Zoning.apply(part, look, name) end
        if pause then pause(parts) end
        return part
    end
    -- Drawn hair consists of closed surfaces and soft tips, which blend with everything behind them.
    local function drawn(kind, name, pack, dye, shape, tips)
        local library = ("%s-%s-%d"):format(kind, body, pack)
        rigs[library] = rigs[library] or Rig.new(directory .. library .. ".glb")
        targets.outfitLod = outfitLod and not targets.picking
        Dyes.apply(add(name, "strands.png", 2, dye, shape, rigs[library]), look, name, tips)
        targets.outfitLod = nil
        Dyes.apply(add(name, "strands.png", 8, dye, shape, rigs[library]), look, name, tips)
    end
    local tone = complexion[look.skin]
    local function lowerSkin()
        return surface("layers-" .. skin, look.body, ink, look.studio and 6, photoOwner)
    end
    -- The stylised torso needs an ink-only mask. Never substitute a skin photograph.
    local function studioMask()
        return surface(nil, look.body, ink, look.studio and 2)
    end
    local suit, animal = Costumes.mascot(look), Costumes.head(look)
    if suit and animal then
        Costumes.fitMascot(look, add)
        Straps.fit(look, add, parts, targets)
        return rig:pose(), parts
    end
    local cut, dyes, finer = haircut(look), Dyes.of(look), Face.key(look)
    local head = table.concat({look.profile, look.shape, look.age, finer}, ":")
    local bodyShape = look.build .. look.fitness
    local eyes = table.concat({head, look.spacing, look.eyeSize, look.tilt, look.fold}, ":")
    local mouth = table.concat({head, look.lips, look.width, look.mouthY, look.corners}, ":")
    local shape = {}
    for i, key in ipairs(Look.morphs) do shape[i] = look[key] end
    local face = head .. table.concat(shape, ":")
    add(suit and "skinHead" or animal and "skinHands" or "skin", skin, 1, tone[2], animal and bodyShape or face)
    local beard = Beards.cuts[Beards.chosen(look)]
    parts[1].accent, parts[1].variant = dyes.beard, (beard[5] or 0) + 8 * (look.freckles - 1)
    look = Stockings.held(look)
    local harness = not suit and Harness.worn(look)
    if harness then targets.cinch, targets.gathered = Harness.outline(look, targets), look.harness end
    targets.outfitLod = outfitLod and not targets.picking
    local upper, lower, legs, layer = Outfit.fit(look, add, parts, targets, animated, lowerSkin, studioMask, rig)
    if not suit then
        if not look.studio then dress(look, add, targets, parts.worn, skin, tone[2], bodyShape, upper, lower) end
        Layers.fit(look, add, parts, targets, animated, lowerSkin, legs, lower, studioMask)
    end
    Sheer.skin(look, parts, add, lowerSkin, tone[2], targets, animated, photoOwner)
    targets.cinch, targets.gathered = nil, nil
    if not suit then
        if harness then Harness.fit(look, add, parts, targets, upper, layer) end
        if layer then Outfit.cover(look, layer, add, parts, targets, animated, lowerSkin) end
        Armwear.fit(look, add, parts, targets)
        Straps.fit(look, add, parts, targets)
        if (look.stockingsPrint or 1) > 16 then
            for _, part in ipairs(parts) do
                if part.kind == 16 then part.texture:patterns(surface(Fabrics.texture)) end
            end
        end
    end
    local opening = long(cut) and targets.opening or nil
    targets.opening = nil
    targets.outfitLod = nil
    Materials.dress(look, parts.worn, function(slot)
        return Sheer.fit(slot, parts.worn, look, targets, animated)
    end)
    Openwork.order(parts)
    if animal then
        Costumes.fitHead(look, add, targets)
        return rig:pose(), parts
    end
    add("eyes", iris[look.eyes] .. ".png", 3, nil, eyes)
    add("teeth", "teeth.jpg", 7, 0x997e74, mouth)
    Cosmetics.apply(look, parts[1], dyes.brows)
    local brow, browColor = brows[look.brows], Cosmetics.brows(look, dyes.brows)
    if browColor then
        add(brow, brow .. ".png", 5, browColor, table.concat({eyes, look.browHeight, look.browTilt}, ":")).variant = look.browStyle == 5 and 1 or 0
    end
    local lashes, coat, mascara = Cosmetics.lashes(look)
    if lashes then
        local part = add("lashes", lashes, 6, nil, eyes)
        part.variant, part.accent = coat, mascara
    end
    -- Everything from here on is worn on the head and follows its finer shape.
    targets.headField, targets.headKey = Face.field(look), finer
    local covered = Outfit.masked(look)
    local masked = covered or Masks.coversEyes(look) or Headwear.fullFace(look)
    if beard.pack and not Headwear.fullFace(look) and (look.mask == 1 or covered or Masks.eyesOnly(look)) then
        drawn("beards", beard[4], beard.pack, dyes.beard, face)
    end
    local frame = not masked and (look.eyewear or 1) == 1 and glasses[look.glasses - 1]
    if frame then
        local fit = table.concat({head, math.max(0, look.nose - 5), math.max(0, look.depth - 4)}, ":")
        local glassesPart = add(frame, frame .. ".png", 9, nil, fit)
        glassesPart.variant = frame == "reader" and 1 or 0
    end
    targets.opening = opening
    local style = Hair.cuts[cut]
    if style.pack then drawn("styles", style[4], style.pack, dyes.hair, head, dyes.tips) end
    local lengths = not animal and Headwear.lengths(look)
    if lengths then drawn("street-hair", lengths, 1, dyes.hair, head, dyes.tips) end
    targets.opening = nil
    if not masked and (look.eyewear or 1) > 1 then Eyewear.fit(look, add, parts, targets, animated) end
    Cosmetics.bones(look, parts)
    return rig:pose(), parts
end

-- Body hair roots in the finished outfit. Return the index of its first part, or nothing without any.
function Wardrobe.grow(look, pose, parts)
    local first = #parts + 1
    BodyHair.fit(look, pose, parts, Wardrobe.hair[look.color])
    return parts[first] and first
end

return Wardrobe
