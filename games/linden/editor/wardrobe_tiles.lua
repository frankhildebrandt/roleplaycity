local Armwear = require("games.linden.character.armwear")
local Fabrics = require("games.linden.character.fabrics")
local Framing = require("games.linden.editor.framing")
local Layout = require("games.linden.editor.layout")
local Pieces = require("games.linden.character.separates")
local Preview = require("games.linden.editor.preview")
local Wardrobe = require("games.linden.character.wardrobe")
local Tiles = {}

-- A lining only shows below an open cloth, so its thumbnails wear a net.
local sample = {
    chest = {top = 20, topCloth = 16, topSheer = 1, topColor = 9, outfit = 8, bra = 17, swimTop = 1, vest = 1, swim = 1,
             dress = 1, costume = 1, coat = 1, jacket = 1},
    hip = {bottom = 31, bottomCloth = 16, bottomSheer = 1, bottomColor = 9, trousers = 8, briefs = 1, swimBottom = 1,
           lower = 5, swim = 1, skirt = 1, shorts = 1, stockings = 1, dress = 1, costume = 1, coat = 1, jacket = 1},
}

-- Free the view of a covered item in its thumbnail. The large preview retains the outfit.
local function fitting(picker, id)
    local look, cat = picker:trial(id, true), picker.catalogue
    if cat.field == "shirt" or cat.field == "top" or cat.field:find("Cloth$") and cat.field ~= "coatCloth" and cat.field ~= "jacketCloth" then
        look.coat, look.jacket = 1, 1
    elseif cat.field == "chestCover" then
        for key, value in pairs(sample.chest) do look[key] = value end
    elseif cat.field == "hipCover" then
        for key, value in pairs(sample.hip) do look[key] = value end
    elseif cat.field == "armSide" or cat.field == "armEnd" then
        if look.armwear == 1 then look.armwear = 3 end
    elseif cat.field == "belt" and look.trousers == 8 and look.bottom == 1 and look.skirt == 1 then
        look.bottom = 14
    elseif cat.field == "stockingsWeave" then
        if look.stockings == 1 then look.stockings = 9 end
    elseif cat.field == "trousers" or cat.field == "trouserCut" or cat.field == "skirt" or cat.field == "shorts" then
        look.dress, look.costume, look.swim, look.jacket, look.coat = 1, 1, 1, 1, 1
        if cat.field ~= "shorts" then look.shorts = 1 end
    end
    local preview = Preview.new()
    preview:frame(cat.view, look)
    preview.zoom = 1
    preview.player.state.look = preview:selection(look)
    if cat.field == "briefs" and (id == 14 or id == 15 or id >= 22 and id <= 29) then
        preview.view, preview.player.yaw = "briefsBack", math.pi
    elseif (cat.field == "armwear" or cat.field == "armEnd") and Armwear.gloves[look.armwear] then
        local left = look.armSide == 2
        preview.view, preview.player.yaw = left and "galaL" or "galaR", left and -1.2 or 1.2
    end
    preview.avatar:animate(preview.player, 0)
    return preview
end

local function dye(look, slot)
    if slot == "socks" then look = Pieces.sockView(look) end
    if slot == "shirt" then return Fabrics.custom[look.shirtColor] or Wardrobe.dye[look.dye] end
    if slot == "trousers" then return Wardrobe.trouserColor(look) end
    if Pieces.colors[slot] then return Fabrics.custom[look[slot .. "Color"]] or Pieces.colors[slot][look[slot]] or Fabrics.palette[1] end
    return Fabrics.palette[look[slot .. "Color"] or 1]
end

-- Show a pattern or print in the colour of the garment that carries it.
function Tiles.fabric(look, field, r, value)
    look = Pieces.view(look)
    local slot, kind = field:match("^(.-)(%u%l+)$")
    local color = dye(look, slot)
    local pattern = kind == "Print" and value or look[slot .. "Print"]
    local motif = kind == "Motif" and value or look[slot .. "Motif"]
    local edge = math.floor(math.min(r.w, r.h))
    local tile = Layout.rect(math.floor(r.cx - edge / 2), math.floor(r.cy - edge / 2), edge, edge)
    require("games.linden.editor.fabric_preview").draw(tile, color, pattern, motif or 1)
end

-- Cache the static poses of just the visible page. No character is refitted during a normal redraw.
function Tiles.draw(picker, renderer, r, value, visible)
    if picker.print or picker.motif then return Tiles.fabric(picker.draft, picker.catalogue.field, r, value) end
    if picker.palette then
        local color = picker.palette[value]
        overlay.rect(r.x, r.y, r.w, r.h, 6, color or 0x243b42)
        if not color then overlay.line(r.x + 6, r.y + r.h - 6, r.x + r.w - 6, r.y + 6, 2, 0x8ce3c2) end
        return
    end
    local preview = picker.tiles[value] or fitting(picker, value)
    visible[value] = preview
    overlay.rect(r.x, r.y, r.w, r.h, 6, 0x426064)
    overlay.clip(math.floor(r.x), math.floor(r.y), math.ceil(r.w), math.ceil(r.h))
    Framing.tile(preview, renderer, r)
    overlay.unclip()
end

return Tiles
