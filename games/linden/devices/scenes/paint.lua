-- What the drawn backgrounds share.
local Paint = {}

-- A channel starts at its first number, rises by the second and bends by the third.
function Paint.mix(channels, t)
    local color = 0
    for _, c in ipairs(channels) do color = color * 256 + math.floor(c[1] + c[2] * t^(c[3] or 1)) end
    return color
end

function Paint.base(ui, color, top)
    local radius = ui.phone and 31 or 15
    overlay.rect(0, 0, ui.w, ui.h, radius, color)
    if top then overlay.rect(0, 0, ui.w, 90, radius, top) end
end

function Paint.bands(w, top, bottom, channels, count)
    local height = (bottom - top) / count
    for i = 0, count - 1 do overlay.rect(0, top + i * height, w, height + 1, 0, Paint.mix(channels, i / (count - 1))) end
end

return Paint
