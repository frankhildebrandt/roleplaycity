-- Thin garments show the shape and the colour of the underwear and the skin below them.
local Backstage = require("games.linden.character.backstage")
local Bottoms = require("games.linden.character.bottoms")
local Fabrics = require("games.linden.character.fabrics")
local Materials = require("games.linden.character.materials")
local Openwork = require("games.linden.character.openwork")
local Pieces = require("games.linden.character.separates")
local Photos = require("games.linden.character.skin_photos")
local Swimwear = require("games.linden.character.swimwear")
local Tailoring = require("games.linden.character.tailoring")
local Underwear = require("games.linden.character.underwear")
local Sheer = {}
local tones = {0xe2ad90, 0xd39c7c, 0xb9805f, 0x9c6748, 0x6e432c, 0x4b2d20}
local maps = setmetatable({}, {__mode = "v"})

-- Describe one half. Without a visible piece, a plain cut in the skin tone keeps a smooth natural shape.
local function half(look, slot, swim, plain)
    local tone = tones[look.skin]
    local dye = Fabrics.palette[look[slot .. "Color"] or 1]
    if (look[swim] or 1) > 1 then
        local cut, pack = Swimwear.source(look, swim)
        return {cut = plain, dye = tone, visible = false, extra = swim .. cut, rig = Tailoring.rig(look.body, pack),
                color = Fabrics.palette[look[swim .. "Color"] or 1]}
    end
    local cut = look[slot] or 1
    if slot == "bra" and Materials.studioCover(look) then
        local shape = Materials.linings.ChestCover[look.braChestCover]
        return {cut = plain, dye = tone, visible = false, extra = "swimTop" .. shape.cut,
                rig = Tailoring.rig(look.body), color = dye, front = shape.front,
                edge = shape.edge and "swimTopEdge" .. shape.cut, shape = shape.shape}
    end
    if cut > 1 and not (slot == "bra" and cut == 17) then return {cut = cut, dye = dye, visible = true} end
    return {cut = plain, dye = tone, visible = false}
end

-- A one-piece supplies both halves. Fitted trunks stand in for loose boxers.
local function lower(look)
    if Underwear.body(look) then
        return {cut = look.bra, slot = "bra", dye = Fabrics.palette[look.braColor or 1], visible = true}
    end
    local below = half(look, "briefs", "swimBottom", 3)
    local boxer = Pieces.colors.lower[look.lower]
    if not below.visible and not below.extra and boxer and look.lower < 5 then
        below.dye, below.visible = Fabrics.palette[(look.lowerColor or 1) - 1] or boxer, true
    end
    return below
end

local function lined(texture, layers, targets, animated)
    local fit = setmetatable({underShirt = 0, backEase = 0, opening = false, cinch = false}, {__index = targets})
    return Backstage.line(texture, layers, fit, animated)
end

local function silhouette(look, upper, under)
    local layers = {}
    local tone = tones[look.skin]
    local function add(rig, name, dye, cloth, front, shape)
        layers[#layers + 1] = {rig = rig, name = name, dye = dye, cloth = cloth, front = front, shape = shape}
    end
    local top, bottom = Underwear.library(look.body, "bra", upper.cut), Underwear.library(look.body, under.slot or "briefs", under.cut)
    local base = Underwear.library(look.body)
    add(base, "arms", tone, false)
    add(top, upper.natural and "torsoBare" or "torso" .. upper.cut, tone, false)
    if bottom:has("waist" .. under.cut) then add(bottom, "waist" .. under.cut, tone, false) end
    add(bottom, "legs" .. under.cut, tone, false)
    if not upper.natural then add(top, "bra" .. upper.cut, upper.dye, upper.visible) end
    add(bottom, "briefs" .. under.cut, under.dye, under.visible)
    for _, piece in ipairs({upper, under}) do
        if piece.extra then add(piece.rig, piece.extra, piece.color, true, piece.front, piece.shape) end
        if piece.edge then add(piece.rig, piece.edge, piece.color, true, piece.front, piece.shape) end
    end
    return layers
end

local uppers = {top = true, vest = true, shirt = true}

-- Trousers and skirts lie between a shirt and the briefs, so the shirt shows their waistband instead.
local function beneath(look, slot, worn)
    local outer = worn.shorts or worn.bottom or worn.skirt or worn.trousers
    if not uppers[slot] or not outer then return lower(look) end
    return {cut = 3, dye = outer.color, visible = true}
end

local function signature(half)
    return table.concat({half.slot or "", half.cut, half.dye, tostring(half.visible), half.extra or "", half.color or "",
        tostring(half.front), half.shape or "", tostring(half.natural)}, ":")
end

local foundation = Materials.foundation

-- Fit an opaque patch to one half of the tattoo rig.
local function line(look, half, slot, shapes, choice, dye)
    local shape = shapes[choice or 1]
    if not shape.cut then
        half.dye, half.visible = dye, true
        return
    end
    half.extra, half.rig, half.color = slot .. shape.cut, Tailoring.rig(look.body), dye
    half.front, half.edge, half.shape = shape.front, shape.edge and slot .. "Edge" .. shape.cut, shape.shape
end

-- Underwear and swimwear lie directly on the skin.
local function bare(look, cut)
    return {cut = cut, dye = tones[look.skin], visible = false}
end

-- Tell whether a garment shows the lining of one half, so that choosing its shape makes a difference.
function Sheer.lined(look, key)
    local slot, chest = Materials.lined[key].slot, Materials.lined[key].half == "ChestCover"
    if not foundation[slot] or chest and look.body == 1 then return false end
    if key == "braHipCover" and not Underwear.body(look) then return false end
    -- Studiocover (bra 14) always offers its cover shape on a bare upper body, even when opaque.
    if key == "braChestCover" and look.bra == 14 then return true end
    return Materials.stage(look, slot) > 1
end

local function coverLayers(look)
    local layers = {}
    local shape = Materials.linings.ChestCover[look.braChestCover]
    local rig = Tailoring.rig(look.body)
    local function add(name)
        layers[#layers + 1] = {rig = rig, name = name, dye = 0xffffff, cloth = true, front = shape.front, shape = shape.shape}
    end
    add("swimTop" .. shape.cut)
    if shape.edge then add("swimTopEdge" .. shape.cut) end
    return layers
end

-- Cache each silhouette with its source surface. Tattoos belong only to that particular skin.
local painted = setmetatable({}, {__mode = "k"})
local function layered(texture, look, targets, animated, upper, under, photoOwner)
    local key = table.concat({look.body, look.build, look.fitness, targets.fitKey, look.skin,
        signature(upper), signature(under)}, ":")
    local cache = painted[texture]
    if not cache then
        cache = setmetatable({}, {__mode = "v"})
        painted[texture] = cache
    end
    local photo = cache[key]
    if not photo then
        photo = lined(texture, silhouette(look, upper, under), targets, animated)
        cache[key] = photo
    end
    return Photos.use(cache, key, photo, photoOwner)
end

-- Closed thin fabrics show a softened projection of the layer beneath them.
function Sheer.fit(slot, worn, look, targets, animated)
    local texture = worn[slot].texture
    if slot == "bra" and Materials.studioCover(look) then
        local key = table.concat({"cover", look.body, look.build, look.fitness, targets.fitKey, look.braChestCover}, ":")
        local map = maps[key]
        if not map then
            map = lined(texture, coverLayers(look), targets, animated)
            maps[key] = map
        end
        return map
    end
    local first = foundation[slot]
    local upper = first and bare(look, 2) or half(look, "bra", "swimTop", 2)
    local under = first and bare(look, 3) or beneath(look, slot, worn)
    if first then
        local shapes = Materials.linings
        if look.body == 2 then line(look, upper, "swimTop", shapes.ChestCover, look[slot .. "ChestCover"], 0xffffff) end
        line(look, under, "swimBottom", shapes.HipCover, look[slot .. "HipCover"], 0xffffff)
    end
    return layered(texture, look, targets, animated, upper, under)
end

-- The two halves resolve independently. Saved cover settings on outer garments never enter the choice.
local function lining(look, outer, chest, worn, add)
    local piece = bare(look, chest and 2 or 3)
    if not outer then return piece end
    local choice, dye = Openwork.cover(look, outer, chest, worn, add)
    if not choice then return piece end
    if not chest or look.body == 2 then
        local key = chest and "ChestCover" or "HipCover"
        line(look, piece, chest and "swimTop" or "swimBottom", Materials.linings[key], choice, dye)
    end
    return piece
end

-- Without trousers or a skirt the skin takes the fit of the underwear. A separate skirt or trousers recess the waist, so
-- skin and underwear are rolled in with them and keep the back of the top. Under every other garment the underwear takes
-- the plain tuck, which the shader repeats for the skin. An accent lets the shader hold it behind the outer cloth.
-- Return whether the meshes already share one shape.
local function hang(look, parts, targets)
    local worn, hips = parts.worn, parts.hips
    if hips then
        targets.backEase, targets.underShirt, targets.rolledWaist = hips.backEase, hips.underShirt, hips.rolled
        return true
    end
    local separate = parts.waist or worn.skirt or worn.bottom or worn.shorts or worn.trousers
    local ease = separate and Bottoms.backEase(look) or 0
    targets.backEase, targets.rolledWaist, targets.underShirt = ease, ease > 0, ease > 0 and 0 or 1
    return targets.rolledWaist
end

-- Underwear that brings its own legs leaves the painted skin a hair's breadth inside them. The shader insets it below a
-- plain tuck.
local function recess(targets, hips, fitted)
    if hips then return targets.underShirt + 0.1 end
    return fitted and 0 or nil
end

-- Later garments take their own fit again.
local function release(targets)
    targets.backEase, targets.rolledWaist, targets.underShirt = nil, nil, nil
end

-- Height of the seam between the upper body and the waist as a share of two metres, in the first colour channel.
-- The shader holds the skin below it behind the underwear.
local seams = {0x8f0000, 0x830000}

-- Garments normally replace the skin they hide. Restore the tattoo rig and put both covers on it.
-- The skin takes the neckline of the cloth above it. A plain front would bulge through its middle.
-- Below a separate top it replaces the waist that ends behind a closed waistband.
-- Without open cloth only the underwear is added where a bare waist can show it. Wherever it shows, the skin of the
-- upper body steps behind it.
function Sheer.skin(look, parts, add, lowerSkin, tone, targets, animated, photoOwner)
    local worn, waist = parts.worn, parts.waist
    local chest, hips = Openwork.exposed(look, worn)
    local belly = Underwear.bellyShows(look) and (waist or parts.trim)
    local peeks = belly and not hips and (worn.skirt or worn.bottom or worn.shorts)
    if belly and (peeks or parts.hips) then
        -- A single skin panel can sit behind both a bra and a waistband.
        local both = belly.accent == 0xff0000
        belly.accent = both and 0xfe0000 or seams[look.body]
    end
    if not chest and not hips and not peeks then return end
    local fitted = hang(look, parts, targets)
    local function sew(name, file, kind, color, shape, library)
        local fit = shape .. targets.backEase .. (targets.underShirt or "") .. (targets.rolledWaist and "rolled" or "")
        local part = add(name, file, kind, color, fit, library)
        if kind == 15 and not fitted then part.accent = 0xff0000 end
        return part
    end
    if peeks then Openwork.peek(look, worn, sew) end
    if not chest and not hips then
        release(targets)
        return
    end
    local upper = lining(look, chest, true, worn, sew)
    local under = lining(look, hips, false, worn, sew)
    targets.underShirt = recess(targets, parts.hips, fitted)
    local natural = chest and look.body == 2 and (chest == "bra" or chest == "top" or chest == "vest")
    if natural then
        targets.sculpted, upper.natural = 1, true
        if upper.shape == "nipple" then
            upper.rig, upper.extra, upper.shape = Underwear.library(look.body), "torsoBare", "bandeau"
            if not worn.bra then upper.color = tones[look.skin] end
        end
    end
    local texture = layered(lowerSkin(), look, targets, animated, upper, under, photoOwner)
    local rig, shape = Underwear.library(look.body), look.build .. look.fitness
    -- Negative multiples of 64 mark skin below cloth without enabling freckles or facial hair. The shader insets the first.
    local function skin(name)
        local part = sew(name, texture, 1, tone, shape, rig)
        part.variant = fitted and -128 or -64
        return part
    end
    if chest then
        skin(natural and "torsoBare" or "torso17")
        targets.sculpted = nil
        skin("arms")
    end
    if not waist then
        skin("waist5")
    elseif hips then
        local accent = waist.accent
        for key, value in pairs(skin("waist5")) do waist[key] = value end
        waist.accent = accent
        table.remove(parts)
    end
    if hips then
        skin("inkLining")
        skin("legs5")
    end
    release(targets)
end

return Sheer
