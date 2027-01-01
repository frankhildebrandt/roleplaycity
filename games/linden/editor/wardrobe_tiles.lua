local Armwear = require("games.linden.character.armwear")
local Cloths = require("games.linden.character.cloths")
local Fabrics = require("games.linden.character.fabrics")
local Framing = require("games.linden.editor.framing")
local Layout = require("games.linden.editor.layout")
local Motifs = require("games.linden.closet.motifs")
local Pieces = require("games.linden.character.separates")
local Preview = require("games.linden.editor.preview")
local Torso = require("games.linden.character.torso")
local Wardrobe = require("games.linden.character.wardrobe")
local Tiles = {}

-- Strings, lacing and open backs are sold by the view from behind.
local backs = {[14] = true, [15] = true}
for cut = 22, 29 do backs[cut] = true end

-- Free the view of a covered item in its thumbnail. The large preview retains the outfit.
local function fitting(picker, id)
    local look, cat = picker:trial(id, true), picker.catalogue
    local slot = cat.field:match("^(%a+)%.main%.cloth$") or cat.field:match("^(%a+)Cloth$")
    local under = slot and slot ~= "coat" and slot ~= "jacket"
    if cat.field == "shirt" or cat.field == "top" or under or cat.field:find("Cover$") then
        look.coat, look.jacket = 1, 1
    elseif Motifs.places[cat.view] then
        look.hair = 1
    elseif cat.field == "armSide" or cat.field == "armEnd" then
        if look.armwear == 1 then look.armwear = 3 end
    elseif cat.field:find("^harness") then
        if look.harness == 1 then look.harness = 2 end
    elseif cat.field == "belt" and look.trousers == 8 and look.bottom == 1 and look.skirt == 1 then
        look.bottom = 14
    elseif cat.field == "stockingsWeave" then
        if look.stockings == 1 then look.stockings = 9 end
    elseif cat.field == "braLift" or cat.field == "braGather" then
        if look.bra == 1 or look.bra == 17 then look.bra = 5 end
        look.body = 2
        if (look.bust or 4) < 6 then look.bust = 6 end
    elseif cat.field == "corsetFit" then
        look.coat, look.jacket = 1, 1
        if not Torso.corsetTop(look.top) then look.top = 101 end
        look.body = 2
        if (look.bust or 4) < 6 then look.bust = 6 end
    elseif cat.field == "trousers" or cat.field == "trouserCut" or cat.field == "skirt" or cat.field == "shorts" then
        look.dress, look.costume, look.swim, look.jacket, look.coat = 1, 1, 1, 1, 1
        if cat.field ~= "shorts" then look.shorts = 1 end
    end
    local preview = Preview.new()
    preview:frame(cat.view, look)
    preview.zoom = 1
    preview.player.state.look = preview:selection(look)
    if cat.field == "briefs" and backs[look.briefs] then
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

-- Swatches keep their weave undistorted and start on a full pixel.
local function square(r)
    local edge = math.floor(math.min(r.w, r.h))
    return Layout.rect(math.floor(r.cx - edge / 2), math.floor(r.cy - edge / 2), edge, edge)
end

-- Show a pattern or print in the colour of the garment that carries it.
function Tiles.fabric(look, row, r, value)
    look = Pieces.view(look)
    local slot, kind = unpack(row.fabric or {row.id:match("^(.-)(%u%l+)$")})
    local color = dye(look, slot)
    local pattern = kind == "Print" and value or look[slot .. "Print"]
    local motif = kind == "Motif" and value or look[slot .. "Motif"]
    require("games.linden.editor.fabric_preview").draw(square(r), color, pattern, motif or 1)
end

-- Cache the static poses of just the visible page. No character is refitted during a normal redraw.
function Tiles.draw(picker, renderer, r, value, visible)
    if picker.print or picker.motif then return Tiles.fabric(picker.draft, picker.catalogue, r, value) end
    if picker.material and value <= #Cloths.names then
        return require("games.linden.editor.material_preview").draw(picker.draft, picker.catalogue.field, square(r), value)
    end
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
