local Style = {
    ink = 0x11232a, track = 0x243b42, border = 0x365057, current = 0x2d514e,
    panel = 0xed11232a, paper = 0xfff9ee, soft = 0xb2c5c6, mint = 0x8ce3c2,
    gold = 0xffcf8f, warning = 0xffb694,
}

function Style.box(area, color, radius)
    overlay.rect(area.x, area.y, area.w, area.h, radius or 8, color)
end

-- Catalog names and status messages may contain multibyte German characters.
local function shorten(font, text, size, width)
    local result = ""
    for ch in text:gmatch("[^\128-\191][\128-\191]*") do
        if font:width(result .. ch .. "...", size, 0) > width then break end
        result = result .. ch
    end
    return result .. "..."
end

function Style.text(font, text, x, cy, size, color, width, align)
    local measured = width and font:width(text, size, 0)
    if measured and measured > width then
        size = math.max(12, math.floor(size * (width - 1) / measured))
        if font:width(text, size, 0) > width then text = shorten(font, text, size, width) end
    end
    if align then x = x - align * font:width(text, size, 0) end
    font:draw(text, math.floor(x), math.floor(cy - size / 2), size, color, 0)
end

function Style.center(font, text, x, y, size, color, width)
    Style.text(font, text, x, y, size, color, width, 0.5)
end

function Style.key(font, label, x, y, width, size)
    overlay.rect(x, y - size / 2 - 3, width, size + 6, 5, 0x28daede3)
    Style.center(font, label, x + width / 2, y, size, Style.paper, width - 3)
end

function Style.turn(x, y, direction)
    local start = direction == 1 and 65 or 225
    overlay.arc(x, y + 1, 8, 2, start, start + 250, Style.mint)
    overlay.triangle(x + direction * 8, y - 8, x + direction * 8, y, x + direction, y - 2, Style.mint)
end

return Style
