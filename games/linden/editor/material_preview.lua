local Cloths = require("games.linden.character.cloths")
local Fabric = require("games.linden.editor.fabric_preview")
local Fields = require("games.linden.editor.zone_fields")
local Kinds = require("games.linden.closet.kinds")
local Palette = require("games.linden.palette")

-- A swatch says more about a material than a small figure. Woven cloths show their weave, all others their shine.
local Preview = {}
local weaves = {}
for print, cloth in pairs(Cloths.prints) do weaves[cloth] = print end
-- Opacity and width of the light strip across the swatch, from soft satin to polished metal.
local shine = {[15] = {0x70, 0.34}, [16] = {0x20, 0.5}, [18] = {0x38, 0.16}, [19] = {0x14, 0.6}, [20] = {0xb0, 0.10},
               [21] = {0xd8, 0.22}, [22] = {0x58, 0.42}, [23] = {0x90, 0.5}, [24] = {0x60, 0.12}, [25] = {0x18, 0.3}}

local function dye(look, id)
    local slot, zone = Fields.split(id)
    local color = zone == "main" and 1 or Fields.value(look, Fields.id(slot, zone, "color"))
    return Palette.palette[color > 1 and color - 1 or look[Kinds.byField[slot][2]]]
end

local function strip(r, opacity, width)
    local reach = r.h * 0.35
    overlay.clip(r.x, r.y, r.w, r.h)
    for i = 3, 1, -1 do
        local color = math.floor(opacity / 3) * 0x1000000 + 0xffffff
        overlay.line(r.cx - reach, r.y + r.h, r.cx + reach, r.y, r.w * width * i / 3, color)
    end
    overlay.unclip()
end

function Preview.draw(look, id, r, cloth)
    local color = dye(look, id)
    if weaves[cloth] then return Fabric.draw(r, color, weaves[cloth]) end
    overlay.rect(r.x, r.y, r.w, r.h, 6, color)
    if shine[cloth] then strip(r, unpack(shine[cloth])) end
end

return Preview
