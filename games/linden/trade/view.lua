-- Draws the window of a trade: the own bags, both sides of the table with what they offer, and who has confirmed it.
local Goods = require("games.linden.economy.goods")
local Grid = require("games.linden.economy.ui.grid")
local Inbox = require("games.linden.trade.inbox")
local Items = require("games.linden.economy.ui.items")
local Menu = require("games.linden.economy.ui.menu")
local Money = require("games.linden.economy.money")
local Panel = require("games.linden.ui.panel")
local People = require("games.linden.trade.people")
local Places = require("games.linden.economy.ui.places")
local Pointer = require("games.linden.trade.pointer")
local Text = require("games.linden.social.text")
local card = require("games.linden.economy.ui.pointer").draw
local icon = require("games.linden.economy.ui.icons")
local mint, paper, soft, amber = 0x98e7c9, 0xfff9ee, 0xb5cdd0, 0xffc288
local label = Panel.label

local function recent(at)
    return at and clock.now() - at < Inbox.flash
end

-- As much of a text as fits.
local function clip(font, text, size, width)
    local cut, count = text, Text.length(text)
    while font:width(cut, size, 0) > width and count > 4 do
        count = count - 1
        cut = Text.short(text, count)
    end
    return cut
end

-- Long titles, such as those of full bags, take a second line before they are cut.
local function title(font, r, x, width, size)
    local function line(text, px, cy) label(font, clip(font, text, px, width), x, cy, px, paper, width) end
    if font:width(r.title, size, 0) <= width then return line(r.title, size, r.cy) end
    size = size * .84
    if r.h < size * 2.1 then return line(r.title, size, r.cy) end
    local lines = Text.wrap(r.title, font, size, width)
    line(lines[1], size, r.cy - (lines[2] and size * .5 or 0))
    if lines[2] then line(table.concat(lines, "", 2), size, r.cy + size * .5) end
end

local function row(fonts, l, r, focus)
    local hot, fresh = r == focus, recent(r.fresh)
    overlay.rect(r.x, r.y, r.w, r.h, 5, fresh and amber or hot and mint or 0x35545b)
    overlay.rect(r.x + 1, r.y + 1, r.w - 2, r.h - 2, 4, fresh and 0x4a3d2b or hot and 0x254a4c or 0x1b353d)
    if r.id then icon(r.id, r.x + r.h * .6, r.cy, r.h * .92) end
    title(fonts.bold, r, r.x + r.h * 1.2, r.w - r.h * 1.2 - 6, l.small and 12 or 15)
end

-- What the line below the name says about the decision of this side.
local function verdict(side, other)
    if side.ready then return "Bestätigt", mint end
    if other and recent(side.at) then
        return side.gone and "Entfernt: " .. side.gone or "Angebot geändert", amber
    end
    return "Noch nicht bestätigt", soft
end

local function column(fonts, l, area, side, name, focus, other, drop)
    local size, pad = l.small and 13 or 18, area.pad
    local text, color = verdict(side, other)
    local height = l.cash.y + l.cash.h - area.y
    overlay.rect(area.x - 1, area.y - 1, area.w + 2, height + 2, 12, side.ready and mint or drop and paper or 0x35545b)
    overlay.rect(area.x, area.y, area.w, height, 11, side.ready and 0x1c463f or 0x142b33)
    label(fonts.bold, name, area.x + pad, area.y + area.head * .3, size, paper, area.w - 2 * pad)
    text = clip(fonts.bold, text, size - 2, area.w - 2 * pad)
    label(fonts.bold, text, area.x + pad, area.y + area.head * .7, size - 2, color, area.w - 2 * pad)
    for _, r in ipairs(area.rows) do row(fonts, l, r, focus) end
    if #area.rows == 0 then
        label(fonts.body, other and "Hier liegt noch nichts" or "Leg hier etwas hin", area.cx,
            area.y + area.head + (l.small and 20 or 40), size - 2, soft, area.w - 2 * pad, "center")
    end
end

local function cash(fonts, l, r, value, color, hot)
    local size, pad = l.small and 13 or 17, l.mine.pad
    overlay.rect(r.x + pad, r.y, r.w - 2 * pad, 1, 0, 0x45646a)
    if hot then overlay.rect(r.x + 4, r.y + 3, r.w - 8, r.h - 6, 6, 0x254a4c) end
    label(fonts.body, "Bargeld", r.x + pad, r.cy, size - 1, soft, r.w * .32)
    label(fonts.bold, value, r.x + r.w - pad, r.cy, size, color, r.w * .58, "right")
end

local function money(ui, l, fonts, focus)
    local mine, theirs, amount = ui.trade.mine, ui.trade.theirs, ui.amount
    local own = amount and amount .. (clock.now() % 1 < .6 and "|" or " ") or Money.format(mine.cash)
    cash(fonts, l, l.cash, own, amount and amber or mine.cash > 0 and mint or paper, amount or focus == l.cash)
    cash(fonts, l, l.credit, Money.format(theirs.cash), recent(theirs.paid) and amber or theirs.cash > 0 and mint or paper)
end

local function confirm(ui, l, fonts, focus)
    local r, ready = l.confirm, ui.trade.mine.ready
    if r.off then
        overlay.rect(r.x, r.y, r.w, r.h, 9, 0x1b323a)
        label(fonts.bold, "Bestätigen", r.cx, r.cy, l.small and 14 or 17, 0x6d878c, r.w - 14, "center")
    else
        Panel.button(fonts.bold, r, ready and "Zurücknehmen" or "Bestätigen", not ready, l.small)
    end
    if focus == r then
        overlay.rect(r.x + 10, r.y + r.h - 5, r.w - 20, 2, 1, r.off and 0x6d878c or ready and mint or 0x11232a)
    end
    local s, other = l.status, ui.trade.theirs.ready
    local text = ready and not other and "Warte auf die andere Seite" or other and "Die andere Seite ist einverstanden" or ""
    label(fonts.body, text, s.cx, s.cy, l.small and 13 or 16, other and mint or soft, s.w - 8, "center")
end

-- Everything in a bag on the table, as soon as the cursor is on a row that has no room for it.
local function content(fonts, l, r)
    local size = l.small and 13 or 16
    if not r or not r.title or not r.h or fonts.bold:width(r.title, size, 0) <= r.w - r.h * 1.2 - 6 then return end
    local width, step, pad = l.mine.x - l.x - 12, size * 1.35, l.small and 8 or 14
    local lines = Text.wrap(r.title, fonts.bold, size, width - 2 * pad)
    local height = #lines * step + 2 * pad
    local y = math.max(6, math.min(r.y, l.h - 6 - height))
    overlay.rect(l.x - 1, y - 1, width + 2, height + 2, 10, mint)
    overlay.rect(l.x, y, width, height, 9, 0x10232b)
    for i, line in ipairs(lines) do
        label(fonts.bold, line, l.x + pad, y + pad + (i - .5) * step, size, paper, width - 2 * pad)
    end
end

-- The last line: a remark, or what lies below the cursor.
local function note(ui, r)
    local text = ui:alert() or ui.note
    if text then return text, amber end
    if ui.amount then return "Betrag eintippen   ·   Eingabe übernimmt   ·   Esc verwirft", soft end
    local good = r and r.id and Goods[r.id]
    if good and r.title then return good.name .. " · " .. Items.describe(good), soft end
    if good then return good.name .. " · " .. Items.measure(r), soft end
    return "Klick legt alles hin   ·   Rechtsklick für die Menge   ·   Ziffern für Bargeld", soft
end

return function(ui)
    local l, fonts, trade = ui:layout(), ui.editor.fonts, ui.trade
    local focus, drag = Pointer.hover(ui, l), ui.drag and ui.drag.moved and ui.drag
    local target = drag and Pointer.target(ui, l, input.position())
    overlay.clear(0x0d2028)
    overlay.glow(l.w * .17, l.h * .08, l.w * .82, l.h * .87, 0x48217772)
    label(fonts.serif, "Handel", l.x, l.titleY, l.small and 25 or 38, paper, l.width * .5)
    Panel.button(fonts.bold, l.abort, "Esc   Abbrechen", focus == l.abort, l.small)
    if l.group then
        Grid.field(ui, l, focus)
        Places.draw(ui, l, focus)
    else
        label(fonts.body, "Deine Taschen werden geladen ...", l.x, l.mine.y + 20, l.small and 13 or 17, soft,
            l.mine.x - l.x - 20)
    end
    column(fonts, l, l.mine, trade.mine, "Du", focus, false, target and drag.source.kind ~= "mine")
    local other = trade.where and People.title(trade.name, trade.where) or "Andere Person"
    column(fonts, l, l.theirs, trade.theirs, other, focus, true)
    money(ui, l, fonts, focus)
    confirm(ui, l, fonts, focus)
    local text, color = note(ui, focus)
    label(fonts.bold, text, l.w / 2, l.note, l.small and 13 or 17, color, l.width, "center")
    if not ui.menu and not drag then content(fonts, l, focus) end
    if ui.menu then Menu.draw(ui, l) end
    if drag then card(ui, l, target or nil, target and {} or nil) end
end
