-- Show the same weave, contrasting inks and placed design used by the clothing shader.
local Preview = {}
local swatches
local warm = {[10] = 193, [11] = 194, [37] = 195, [38] = 196, [39] = 197, [40] = 198}

function Preview.draw(rect, dye, pattern, motif)
    if not swatches then swatches = overlay.Tiles.new("assets/characters/swatches.png", 16, 16) end
    local r, g, b = math.floor(dye / 65536), math.floor(dye / 256) % 256, dye % 256
    local pale = r * 26 + g * 63 + b * 11 > 52 * 255
    local ink = (pale and 128 or 64) + pattern
    if not pale and r > b + 0.12 * 255 and warm[pattern] then ink = warm[pattern] end

    local side = math.max(rect.w, rect.h) * 1.06
    local x, y = rect.cx - side / 2, rect.cy - side / 2
    overlay.clip(rect.x, rect.y, rect.w, rect.h)
    swatches:draw(pattern, x, y, side, side, dye)
    swatches:draw(ink, x, y, side, side, 0xffffff)
    if motif and motif > 1 then
        local size = math.min(rect.w, rect.h)
        swatches:draw((pale and 221 or 197) + motif, rect.cx - size / 2, rect.cy - size / 2, size, size, 0xffffff)
    end
    overlay.unclip()
end

return Preview
