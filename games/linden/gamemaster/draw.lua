local Pages = require("games.linden.gamemaster.pages")
local Panel = require("games.linden.ui.panel")
local Text = require("games.linden.social.text")
local label = Panel.label
local paper, soft, mint, warning, ink = 0xfff9ee, 0xaac0c2, 0x91e2c6, 0xffc399, 0x11232a

-- A long text shrinks a little first and then loses its end.
local function fit(font, text, size, width)
    local pixels = font:width(text, size, 0)
    if pixels <= width then return text, size end
    size = math.max(size * 0.86, size * width / pixels)
    local most = math.min(Text.length(text), math.floor(Text.length(text) * width / font:width(text, size, 0)) + 4)
    while most > 3 and font:width(Text.short(text, most), size, 0) > width do most = most - 1 end
    return Text.short(text, most), size
end

local function put(font, text, x, cy, size, color, width, align)
    text, size = fit(font, text, size, width)
    label(font, text, x, cy, size, color, width, align)
end

-- While somebody types, the end of the text stays in view.
local function tail(font, text, size, width)
    while font:width(text, size, 0) > width do text = text:gsub("^[%z\1-\127\194-\244][\128-\191]*", "") end
    return text
end

local function caret(x, cy, size)
    if clock.now() % 1 < 0.6 then overlay.rect(x + 2, cy - size * 0.55, 1.7, size * 1.1, 0, mint) end
end

local function line(fonts, row, cell, focused, size, pad)
    local z = cell.zone
    local x, w = z.x + pad, z.w - pad * 2 - 6
    local h = math.min(cell.h - 8, 40)
    overlay.rect(z.x, z.cy - h / 2, z.w - 6, h, 7, ink)
    local value = row.field.value
    if not focused then return put(fonts.body, value, x, z.cy, size, paper, w) end
    value = tail(fonts.body, value, size, w)
    label(fonts.body, value, x, z.cy, size, paper, w)
    caret(x + fonts.body:width(value, size, 0), z.cy, size)
end

local function area(fonts, row, cell, focused, size, pad)
    local step, top, field = size + 3, cell.y + size + pad, row.field
    local box = {x = cell.x + 6, y = top, w = cell.w - 12, h = cell.y + cell.h - top - 6}
    local x, w = box.x + pad, box.w - pad * 2 - 4
    overlay.rect(box.x, box.y, box.w, box.h, 7, ink)
    label(fonts.bold, row.title, cell.x + pad, cell.y + size * 0.5 + pad * 0.5, size, paper, cell.w * 0.5)
    label(fonts.body, Text.length(field.value) .. " / " .. field.limit, cell.x + cell.w - pad,
        cell.y + size * 0.5 + pad * 0.5, size - 2, soft, cell.w * 0.4, "right")
    local lines = Text.wrap(field.value, fonts.body, size, w)
    local most = math.max(1, math.floor((box.h - 6) / step))
    local first = focused and math.max(1, #lines - most + 1) or 1
    local last = math.min(#lines, first + most - 1)
    local cy = box.y + 3 + step / 2
    for i = first, last do label(fonts.body, lines[i], x, cy + (i - first) * step, size, paper, w) end
    if not focused then return end
    caret(x + fonts.body:width(lines[last] or "", size, 0), cy + math.max(0, last - first) * step, size)
end

local function arrow(x, y, direction)
    overlay.line(x, y - 5, x + direction * 4, y, 2, mint)
    overlay.line(x, y + 5, x + direction * 4, y, 2, mint)
end

local function choice(fonts, row, cell, size)
    local z = cell.zone
    arrow(z.x + 12, z.cy, -1)
    arrow(z.x + z.w - 16, z.cy, 1)
    label(fonts.bold, row.list[row.at][2], z.cx - 2, z.cy, size, mint, z.w - 48, "center")
end

local function entry(fonts, row, cell, small, pad)
    local size, dy = small and 15 or 18, row.detail and (small and 8 or 11) or 0
    local room = cell.w - pad * 2
    local aside = row.value and math.min(room * 0.3, fonts.bold:width(row.value, size - 1, 0)) + 12 or 0
    put(fonts.bold, row.title, cell.x + pad, cell.cy - dy, size, paper, room - aside)
    if row.detail then put(fonts.body, row.detail, cell.x + pad, cell.cy + dy, size - 2, soft, room - aside) end
    if row.value then label(fonts.bold, row.value, cell.x + cell.w - pad, cell.cy, size - 1, mint, room * 0.3, "right") end
end

local function part(fonts, row, cell, focused, small)
    Panel.row(cell, focused)
    local pad, size = small and 10 or 16, small and 14 or 17
    if row.tall then return area(fonts, row, cell, focused, size, pad) end
    if not row.field and not row.list then return entry(fonts, row, cell, small, pad) end
    label(fonts.bold, row.title, cell.x + pad, cell.cy, size, paper, cell.zone.x - cell.x - pad - 6)
    if row.list then return choice(fonts, row, cell, size) end
    line(fonts, row, cell, focused, size, small and 8 or 12)
end

-- A hint or an answer may take two lines.
local function note(menu, l, fonts)
    local said = menu.note
    local text = said and said.text or menu.pending and "Warte auf den Server" or menu.page.hint
    if not text then return end
    local size = l.small and 13 or 16
    local lines = Text.wrap(text, fonts.body, size, l.size)
    local color = said and (said.good and mint or warning) or soft
    local count = math.min(2, #lines)
    for i = 1, count do
        label(fonts.body, lines[i], l.x, l.note + (i - (count + 1) / 2) * (size + 2), size, color, l.size)
    end
end

local function button(fonts, area, spec, ready, focused, small)
    if focused then overlay.rect(area.x - 3, area.y - 3, area.w + 6, area.h + 6, 11, paper) end
    if spec.danger then
        overlay.rect(area.x, area.y, area.w, area.h, 9, warning)
        return label(fonts.bold, spec.label, area.cx, area.cy, small and 14 or 17, ink, area.w - 14, "center")
    end
    Panel.button(fonts.bold, area, spec.label, ready, small)
end

local function buttons(menu, l, fonts)
    local page, free = menu.page, not menu.pending
    Panel.button(fonts.bold, l.back, page.back and "Zurück" or "Schließen", false, l.small)
    local function at(offset) return page.form and menu.at == #page.rows + offset end
    if l.extra then button(fonts, l.extra, page.extra, false, at(1), l.small) end
    if l.main then button(fonts, l.main, page.main, free and page.main.act ~= nil, at(2), l.small) end
end

return function(menu, l)
    local fonts, page = menu.hud.fonts, menu.page
    Panel.draw(l, fonts, "Spielleitung", "Lindenholm", Pages.tabs, menu.tab)
    for _, cell in ipairs(l.cells) do part(fonts, page.rows[cell.at], cell, cell.at == menu.at, l.small) end
    if l.pager then
        local row = l.pager
        Panel.button(fonts.bold, l.previous, "Vorige", false, l.small)
        Panel.button(fonts.bold, l.more, "Nächste", false, l.small)
        label(fonts.bold, l.page .. " / " .. l.pages, row.cx, row.cy, l.small and 13 or 16, soft, row.w * 0.3, "center")
    end
    if page.empty and #page.rows == (page.pinned or 0) then
        local free = l.rows[#page.rows + 1]
        label(fonts.body, page.empty, free.cx, free.cy, l.small and 14 or 17, soft, free.w, "center")
    end
    note(menu, l, fonts)
    buttons(menu, l, fonts)
end
