-- Keep GPU resources with the font set that owns the sign pass.
local Prints = {}

local function sheet(fonts, key, rows)
    local sheets = fonts.sheets
    if not sheets then return end
    if not sheets[key] then
        sheets[key] = overlay.Tiles.new("assets/brands/" .. key .. ".png", 4, rows)
    end
    return sheets[key]
end

function Prints.mark(fonts, index, x, y, z, size, yaw)
    local art = sheet(fonts, "emblems", 4)
    if art then art:sign(index, x, y, z, size, size, yaw, 0xffffff) end
end

function Prints.poster(fonts, index, x, y, z, width, yaw)
    local art = sheet(fonts, "posters", 2)
    if art then art:sign(index, x, y, z, width, width*2/3, yaw, 0xffffff) end
end

return Prints
