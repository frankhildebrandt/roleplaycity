local Panel = require("games.linden.ui.panel")
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Places = require("games.linden.economy.places")
local mint, paper, soft, amber = 0x91e2c6, 0xfff9ee, 0xb8c9cd, 0xffc399
local label = Panel.label

local function summary(ui, l, fonts)
    local e = ui.state
    if not e then return end
    local size = l.small and 14 or 19
    local width = math.min(512, l.stage - 2*l.pad)
    local x, top = (l.stage - width)/2, l.tabs[1].y
    local step = math.min(79, (l.back.y - top - 7) / 7)
    local body, bold = fonts.body, fonts.bold
    label(fonts.serif, ui.editor.profile.name, x, top + .43*step, l.small and 22 or 33, paper, width)
    local function pair(row, title, value, color)
        local y = top + (row+.42)*step
        label(body, title, x, y, size, soft, width*.38)
        label(bold, value, x+width, y, size, color, width*.61, "right")
    end
    pair(1, "Geldbörse", Money.format(e.cash), mint)
    pair(2, "Bankkonto", Money.format(e.bank), paper)
    local function bar(row, title, key)
        local value = math.min(100, math.floor(100 * (e[key]+ui.elapsed) / Needs[key]))
        local color = value >= Needs.warning and amber or mint
        pair(row, title, value .. " %", color)
        local y = top + (row+.80)*step
        overlay.rect(x, y, width, 5, 2, 0x344c53)
        if value > 0 then overlay.rect(x, y, width * value / 100, 5, 2, color) end
    end
    bar(3, "Hunger", "hunger")
    bar(4, "Durst", "thirst")
    local effect, seconds = Goods[e.effect], e.remaining-ui.elapsed
    pair(5, "Wirkung", seconds > 0 and effect.name .. " · " .. seconds .. " s" or "Nüchtern",
        seconds > 0 and amber or paper)
    local due = Money.interval - e.online - ui.elapsed
    local pay = due > 0 and ("%d:%02d min"):format(math.floor(due/60), due%60) or "Fällig"
    pair(6, "Gehalt", Money.format(Money.salary) .. " · " .. pay, soft)
    local here = Places[ui.here]
    label(bold, here and here.name or "I   Schließen", x, l.back.cy, size, here and mint or soft, width*.6)
    label(body, "Q / E   Reiter", x+width, l.back.cy, size-1, soft, width*.38, "right")
end

local function row(l, fonts, box, entry, selected)
    local size = l.small and 14 or 18
    local pad = l.small and 10 or 15
    local x, width = box.x+pad, box.w-2*pad
    local y = box.cy - (l.small and 8 or 10)
    local room = 0
    Panel.row(box, selected)
    if entry.value then
        room = math.min(width*.47, fonts.bold:width(entry.value, size, 0) + 10)
        label(fonts.bold, entry.value, x+width, y, size, mint, room-6, "right")
    end
    label(fonts.bold, entry.name, x, y, size, paper, width-room)
    label(fonts.body, entry.detail, x, box.cy + (l.small and 8 or 12), size-1, soft, width)
end

return function(ui)
    local l, fonts = ui:layout(), ui.editor.fonts
    overlay.clear(0x10232b)
    overlay.glow(l.stage/2, l.h*.27, l.stage*.85, l.h*.7, 0x48237c76)
    local caption = #ui.rows > #l.rows and ui.page.row .. " / " .. #ui.rows or "Inventar"
    Panel.draw(l, fonts, ui.title, caption, ui.tabs, ui.tab)
    Panel.button(fonts.bold, ui.editor.sheet:switch(), "B   Garderobe", false, l.small)
    summary(ui, l, fonts)
    for i, area in ipairs(l.rows) do
        local index = ui.first + i - 1
        row(l, fonts, area, ui.rows[index], index == ui.page.row)
    end
    local pending = ui.request or ui.pending
    local note = pending and "Warte auf den Server ..." or ui.note or ui.hint
    if note then label(fonts.bold, note, l.x, l.note, l.small and 13 or 16, ui.note and amber or soft, l.size) end
    Panel.button(fonts.bold, l.back, ui.page.parent and "Zurück" or "Garderobe", false, l.small)
    if not pending and (ui.confirm or ui.rows[ui.page.row].action) then
        Panel.button(fonts.bold, l.next, ui.primary or "Auswählen", true, l.small)
    end
end
