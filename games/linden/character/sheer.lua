-- Thin garments show the shape and the colour of the underwear and the skin below them.
local Fabrics = require("games.linden.character.fabrics")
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

local function silhouette(look, upper, under, targets, animated)
    local map = SheerMap.new()
    local tone = tones[look.skin]
    local function add(rig, name, color, cloth) map:add(rig:part(name, targets, animated), color, cloth) end
    local top, bottom = Underwear.library(look.body, "bra", upper.cut), Underwear.library(look.body, "briefs", under.cut)
    local base = Underwear.library(look.body)
    add(base, "arms", tone, false)
    add(top, "torso" .. upper.cut, tone, false)
    add(bottom, "waist" .. under.cut, tone, false)
    add(bottom, "legs" .. under.cut, tone, false)
    add(top, "bra" .. upper.cut, upper.dye, upper.visible)
    add(bottom, "briefs" .. under.cut, under.dye, under.visible)
    for _, piece in ipairs({upper, under}) do
        if piece.extra then add(piece.rig, piece.extra, piece.color, true) end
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

-- Nets and lace are lined in their own dye wherever nothing is worn below them.
local function line(half, dye)
    if not half.visible and not half.extra then half.dye, half.visible = dye, true end
end

-- All thin garments of one figure share their maps. A map depends on the body and on what lies below.
function Sheer.fit(slot, worn, look, targets, animated, open)
    local texture = worn[slot].texture
    local upper, under = half(look, "bra", "swimTop", 2), beneath(look, slot, worn)
    if open then
        if look.body == 2 then line(upper, worn[slot].color) end
        line(under, worn[slot].color)
    end
    local key = table.concat({look.body, look.build, look.fitness, targets.fitKey, look.skin,
        upper.cut, upper.dye, upper.extra or "", upper.color or "", tostring(upper.visible), under.cut, under.dye, under.extra or "", under.color or "", tostring(under.visible)}, ":")
    if not maps[key] then
        local fit = setmetatable({silhouette = true, underShirt = 0, backEase = 0, opening = false}, {__index = targets})
        maps[key] = Surface.new(texture, silhouette(look, upper, under, fit, animated))
    end
    return maps[key]
end

return Sheer
