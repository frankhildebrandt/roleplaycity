local Style = {
    ink = 0x11232a, track = 0x243b42, border = 0x365057, paper = 0xfff9ee,
    soft = 0xb2c5c6, mint = 0x8ce3c2, gold = 0xffcf8f, blue = 0x95d3ed,
    sea = 0x183b49,
}

function Style.center(font, text, x, y, size, color)
    local w = font:width(text, size, 0)
    font:draw(text, math.floor(x - w / 2), math.floor(y - size / 2), size, color, 0)
end

function Style.accent(group)
    if group == 3 then return 0xffaa98 end
    if group == 4 then return Style.blue end
    return group == 1 and Style.mint or Style.gold
end

function Style.fit(font, text, x, y, size, color, space)
    local width = font:width(text, size, 0)
    if width > space then size = size * space / width end
    font:draw(text, math.floor(x), math.floor(y - size / 2), size, color, 0)
end

function Style.distance(meters)
    if meters < 1000 then return ("%.0f m"):format(meters) end
    return (("%.1f km"):format(meters / 1000):gsub("%.", ","))
end

function Style.badge(font, group, index, x, y, radius, color, text)
    if group == 1 then
        overlay.circle(x, y, radius, color)
    else
        overlay.rect(x - radius, y - radius, radius * 2, radius * 2, 3, color)
    end
    Style.center(font, tostring(index), x, y, radius + 5, text)
end

return Style
