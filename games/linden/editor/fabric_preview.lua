-- Show the same weave, contrasting inks and placed design used by the clothing shader.
local Fabrics = require("games.linden.character.fabrics")
local Preview = {}
local swatches
local count = #Fabrics.prints
local flowers = {10, 11, 37, 38, 39, 40, 97, 98, 99, 100, 101, 102, 103, 104}
local warm = {}
for i, pattern in ipairs(flowers) do warm[pattern] = 3 * count + i end
local decals = 3 * count + #flowers

function Preview.draw(rect, dye, pattern, motif)
    if not swatches then swatches = overlay.Tiles.new("assets/characters/swatches.png", 16, 32) end
    local r, g, b = math.floor(dye / 65536), math.floor(dye / 256) % 256, dye % 256
    local pale = r * 26 + g * 63 + b * 11 > 52 * 255
    local ink = (pale and 2 * count or count) + pattern
    if not pale and r > b + 0.12 * 255 and warm[pattern] then ink = warm[pattern] end

    local side = math.max(rect.w, rect.h) * 1.06
    local x, y = rect.cx - side / 2, rect.cy - side / 2
    overlay.clip(rect.x, rect.y, rect.w, rect.h)
    swatches:draw(pattern, x, y, side, side, dye)
    swatches:draw(ink, x, y, side, side, 0xffffff)
    local size = math.min(rect.w, rect.h)
    if motif and motif > 1 and size > 2 then
        -- Hide the outermost filtered pixel without enlarging the shirt graphic.
        local left, top = math.floor(rect.cx - size / 2), math.floor(rect.cy - size / 2)
        overlay.clip(left+1, top+1, size-2, size-2)
        local slot = decals + (pale and #Fabrics.motifs - 1 or 0) + motif - 1
        swatches:draw(slot, left, top, size, size, 0xffffff)
    end
    overlay.unclip()
end

return Preview
