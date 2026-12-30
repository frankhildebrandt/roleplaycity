-- Thin garments show the shape and the colour of the underwear and the skin below them.
local Fabrics = require("games.linden.character.fabrics")
local Materials = require("games.linden.character.materials")
local Pieces = require("games.linden.character.separates")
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
    if cut > 1 and cut ~= 17 then return {cut = cut, dye = dye, visible = true} end
    return {cut = plain, dye = tone, visible = false}
end

-- Loose boxers have no cut of their own on this rig. Fitted trunks stand in for them.
local function lower(look)
    local below = half(look, "briefs", "swimBottom", 3)
    local boxer = Pieces.colors.lower[look.lower]
    if not below.visible and not below.extra and boxer and look.lower < 5 then
        below.dye, below.visible = Fabrics.palette[(look.lowerColor or 1) - 1] or boxer, true
    end
    return below
end

local function silhouette(look, upper, under, targets, animated, cutout)
    local map = SheerMap.new()
    if cutout then map:cutout() end
    local tone = tones[look.skin]
    local function add(rig, name, color, cloth, front, shape, solid)
        map:add(rig:part(name, targets, animated), color, cloth, front == true, shape, solid)
    end
    local top, bottom = Underwear.library(look.body, "bra", upper.cut), Underwear.library(look.body, "briefs", under.cut)
    local base = Underwear.library(look.body)
    add(base, "arms", tone, false)
    add(top, "torso" .. upper.cut, tone, false)
    add(bottom, "waist" .. under.cut, tone, false)
    add(bottom, "legs" .. under.cut, tone, false)
    add(top, "bra" .. upper.cut, upper.dye, upper.visible)
    add(bottom, "briefs" .. under.cut, under.dye, under.visible)
    for _, piece in ipairs({upper, under}) do
        if piece.extra then add(piece.rig, piece.extra, piece.color, true, piece.front, piece.shape) end
        if piece.edge then add(piece.rig, piece.edge, piece.color, true, piece.front, piece.shape) end
    end
    return map
end

local uppers = {top = true, vest = true, shirt = true}

-- Trousers and skirts lie between a shirt and the briefs, so the shirt shows their waistband instead.
local function beneath(look, slot, worn)
    local outer = worn.shorts or worn.bottom or worn.skirt or worn.trousers
    if not uppers[slot] or not outer then return lower(look) end
    return {cut = 3, dye = outer.color, visible = true}
end

local function signature(half)
    return table.concat({half.cut, half.dye, tostring(half.visible), half.extra or "", half.color or "",
        tostring(half.front), half.shape or ""}, ":")
end

local foundation = {bra = true, briefs = true, swim = true, swimTop = true, swimBottom = true, lower = true}

local function occupied(half) return half.visible or half.extra ~= nil end

-- Sew an opaque lining into one half, unless something is worn there. The wearer chooses its shape.
local function line(look, half, slot, shapes, choice, dye)
    if occupied(half) then return end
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
    if chest and look.body == 1 then return false end
    -- Studiocover (bra 14) always offers its cover shape on a bare upper body, even when opaque.
    if key == "braChestCover" and look.bra == 14 then return true end
    if Materials.stage(look, slot) == 1 then return false end
    if foundation[slot] then return true end
    return Materials.open(look, slot) and not occupied(chest and half(look, "bra", "swimTop", 2) or lower(look))
end

local function coverMap(look, targets, animated)
    local map = SheerMap.new()
    map:cover()
    local shape = Materials.linings.ChestCover[look.braChestCover]
    local rig = Tailoring.rig(look.body)
    local function add(name)
        map:add(rig:part(name, targets, animated), 0xffffff, true, shape.front == true, shape.shape, true)
    end
    add("swimTop" .. shape.cut)
    if shape.edge then add("swimTopEdge" .. shape.cut) end
    return map
end

-- All thin garments of one figure share their maps. A map depends on the body and on what lies below.
function Sheer.fit(slot, worn, look, targets, animated, open)
    local texture = worn[slot].texture
    if slot == "bra" and Materials.studioCover(look) then
        local key = table.concat({"cover", look.body, look.build, look.fitness, targets.fitKey, look.braChestCover}, ":")
        if not maps[key] then
            local fit = setmetatable({silhouette = true, underShirt = 0, backEase = 0, opening = false}, {__index = targets})
            maps[key] = Surface.new(texture, coverMap(look, fit, animated))
        end
        return maps[key]
    end
    local first = foundation[slot]
    local upper = first and bare(look, 2) or half(look, "bra", "swimTop", 2)
    local under = first and bare(look, 3) or beneath(look, slot, worn)
    if open or first then
        -- A white lining leaves the dye of a thin closed cloth as it is.
        local dye = open and worn[slot].color or 0xffffff
        local shapes = Materials.linings
        if look.body == 2 then line(look, upper, "swimTop", shapes.ChestCover, look[slot .. "ChestCover"], dye) end
        line(look, under, "swimBottom", shapes.HipCover, look[slot .. "HipCover"], dye)
    end
    local cutout = slot == "dress" or slot == "skirt"
    local key = table.concat({look.body, look.build, look.fitness, targets.fitKey, look.skin,
        signature(upper), signature(under), tostring(cutout)}, ":")
    if not maps[key] then
        local fit = setmetatable({silhouette = true, underShirt = 0, backEase = 0, opening = false}, {__index = targets})
        maps[key] = Surface.new(texture, silhouette(look, upper, under, fit, animated, cutout))
    end
    return maps[key]
end

return Sheer
