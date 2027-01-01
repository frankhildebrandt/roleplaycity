local fastening = require("games.linden.character.fastenings")
local Belts = require("games.linden.character.belts")
local Skirts = require("games.linden.character.skirts")
local Bottoms = require("games.linden.character.bottoms")
local Coats = require("games.linden.character.coats")
local Costumes = require("games.linden.character.costumes")
local Dresses = require("games.linden.character.dresses")
local Pieces = require("games.linden.character.separates")
local Swimwear = require("games.linden.character.swimwear")
local Stockings = require("games.linden.character.stockings")
local Tailoring = require("games.linden.character.tailoring")
local Tops = require("games.linden.character.tops")
local Underwear = require("games.linden.character.underwear")
local Outfit = {}

local whole = {swim = Swimwear, costume = Costumes, dress = Dresses}
local mantles = {[4] = true, [5] = true, [7] = true, [9] = true, [12] = true, [16] = true}

local function selected(cut, names)
    return cut ~= 1 and names[cut] ~= nil
end

-- Preserve the precedence of one-piece garments in previously saved characters.
local function suit(look)
    if look.studio or look.duty then return end
    if selected(look.swim, Swimwear.names) then return "swim" end
    if selected(look.costume, Costumes.names) then return "costume" end
    if selected(look.dress, Dresses.names) then return "dress" end
end

-- Name the slot whose garment hangs freely around the legs.
function Outfit.skirt(look)
    local cut = suit(look)
    if cut == "costume" then return Costumes.tails[look.costume] and cut end
    if cut then return (cut == "dress" or cut == "swim" and look.swim == 11) and cut end
    return not look.studio and not look.duty and selected(look.skirt, Skirts.names) and "skirt"
end

function Outfit.masked(look)
    return Costumes.masked(look)
end

function Outfit.mascot(look)
    return Costumes.mascot(look)
end

-- Give wide capes and the folded vest hood room below each rig's hair pivot.
local function mantleCollar(look)
    return look.body == 1 and 1.32 or 1.45
end

-- The skater's shallow hood needs less clearance than a cape under loose hair and braids.
local function skaterCollar(look)
    return look.body == 1 and 0.67 or 0.93
end

local function outer(look, full)
    if full == "costume" then return end
    if full == "swim" and (Pieces.isPair(look.swim) or look.swim <= 4
        or (look.dress or 1) > 1 or (look.costume or 1) > 1) then return end
    if selected(look.coat, Coats.names) then
        if not full or not Coats.closed[look.coat] then return "coat" end
    elseif look.jacket and look.jacket > 1 then
        return "jacket"
    end
end

-- Resolve the same outer layer for the editor, character service and worn mesh.
function Outfit.fastening(look)
    if look.studio or look.duty then return end
    if (look.swim or 1) == 1 then look = Pieces.view(look) end
    local slot = outer(look, suit(look))
    if slot then return fastening(slot, look[slot]), slot, look[slot] end
end

-- Fit hair, cuffs and necklaces to the outermost garment.
function Outfit.cut(look)
    if look.studio then return 4 end
    if look.duty then return end
    if (look.swim or 1) == 1 then look = Pieces.view(look) end
    local full = suit(look)
    local layer = outer(look, full)
    if layer == "coat" then return 2, Coats.collar end
    if layer == "jacket" then return look.jacket == 4 and 9 or look.jacket end
    if full == "costume" and look.costume == 35 then return 2, skaterCollar end
    if full == "costume" and mantles[look.costume] then return 2, mantleCollar end
    if not full and look.top == 13 then return 2, mantleCollar end
    if full or selected(look.top, Tops.names) or look.outfit == 8 then return 4 end
end

-- An upper and a lower cut can each own only one skin surface at the waistband.
local function trousers(look)
    if selected(look.skirt, Skirts.names) then return "skirt" end
    if selected(look.bottom, Bottoms.names) or selected(look.shorts, Pieces.shorts) then return "bottom" end
    if look.trousers ~= 8 then return end
    if Pieces.suit(look.swim) and not Stockings.tights(look) then return "swim" end
    if look.outfit == 8 and Underwear.body(look) then return "briefs" end
    if Stockings.tights(look) or selected(look.swimBottom, Pieces.swimBottom) or selected(look.briefs, Underwear.briefs) then
        return "briefs"
    end
end

-- A closed garment temporarily hides the saved top and its special waistband.
local function shirt(look, layer)
    if layer == "coat" and Coats.closed[look.coat] then return "coat" end
    if selected(look.top, Tops.names) then return "top" end
    if look.outfit ~= 8 then return end
    if selected(look.vest, Pieces.vests) then return "vest" end
    if Pieces.suit(look.swim) then return "swim" end
    if selected(look.swimTop, Pieces.swimTop) or selected(look.bra, Underwear.bras) then return "bra" end
end

-- Use the same precedence as the visible outfit before queuing any geometry.
function Outfit.prepare(look, priority)
    if look.studio or look.duty then return end
    if (look.swim or 1) == 1 then look = Pieces.view(look) end
    if not suit(look) and shirt(look, outer(look)) == "top" then return Tops.prepare(look, priority) end
end

-- Return the replaced classic slots and the exposed legs that may receive stockings.
function Outfit.fit(look, add, parts, targets, animated, lowerSkin, studioMask, rig)
    if look.studio or look.duty then return end
    local full = suit(look)
    local layer = outer(look, full)
    local upper, lower = full or shirt(look, layer), full or trousers(look)
    local legs
    if full then
        legs = whole[full].fit(look, add, parts, targets, animated, lowerSkin)
    else
        if upper == "coat" or not upper and (look.vest or 1) > 1 then
            look = setmetatable({top = 1, bra = 1, swimTop = 1, vest = 1}, {__index = look})
        elseif upper == "top" then
            Tops.fit(look, add, parts, targets, animated, lowerSkin, rig, lower == "briefs")
        end
        if selected(look.vest, Pieces.vests) then
            Tailoring.vest(look, add, parts, targets, upper == "vest" and lowerSkin(), parts[1].color)
        end
        local under = upper == "bra" or upper == "top" or upper == "vest" or lower == "briefs"
        if lower == "swim" then
            legs = Swimwear.fit(look, add, parts, targets, animated, lowerSkin, upper ~= "swim")
        elseif Pieces.suit(look.swim) then
            if upper and upper ~= "coat" then
                Swimwear.tuck(look, add, parts, targets, upper == "swim" and lowerSkin())
            end
            if lower == "briefs" then
                legs = Stockings.waist(look, add, look.build .. look.fitness, lowerSkin(), parts[1].color)
            end
        elseif under then
            legs = Underwear.fit(look, add, parts, targets, animated, lowerSkin,
                upper == "bra", lower == "briefs", studioMask)
        end
        if lower == "skirt" then legs = Skirts.fit(look, add, parts, targets, animated, lowerSkin) end
        if lower == "bottom" then legs = Bottoms.fit(look, add, parts, targets, animated, lowerSkin) end
        Belts.fit(look, add, parts, targets, animated)
    end
    return upper, lower, legs, layer
end

-- Classic shirts also need to be fitted before the jacket samples the layer underneath.
function Outfit.cover(look, layer, add, parts, targets, animated, lowerSkin)
    if layer == "coat" then Coats.fit(look, add, parts, targets, animated, lowerSkin) end
    if layer == "jacket" then Tailoring.outer(look, add, parts, layer) end
    if layer and fastening(layer, look[layer]) then parts.coat = #parts end
end

return Outfit
