local Catalog = require("games.linden.admin.catalog")
local Panel = require("games.linden.ui.panel")
local Money = require("games.linden.economy.money")
local limit = require("games.linden.admin.grants").limit
local paper, soft, mint, warning = 0xfff9ee, 0xaac0c2, 0x91e2c6, 0xffc399
local Draw = {}

local function pager(row, x)
    local w, h = row.w * 0.32, math.min(37, row.h)
    return {x = x, y = row.cy - h/2, w = w, h = h, cx = x + w/2, cy = row.cy}
end

function Draw.layout(ui, a)
    local l = Panel.layout(#Catalog.tabs, 6)
    if ui.tab == 5 then return l end
    local item = ui.list[ui.index]
    l.first = 1
    if ui.tab == 1 then
        l.command = item.command
        l.action = item.command == "copy" and "Kopieren" or item.active and "Ausschalten" or "Einschalten"
        l.hint = "F5 oder Esc zum Schließen · Tab wechselt den Reiter"
    elseif ui.tab == 3 then
        local cents = Money.parse(ui.amount)
        l.action, l.hint = "Gutschreiben", "Gib einen Betrag bis " .. Money.format(limit) .. " ein."
        if cents and cents <= limit then
            if Money.valid(a.cash+cents) then
                l.command, l.hint = "cash " .. a.revision .. " " .. cents, "Betrag prüfen und bestätigen"
                l.after = Money.format(a.cash+cents)
            else
                l.hint = "Dieser Betrag passt nicht in deine Geldbörse."
            end
        end
    else
        local row = l.rows[6]
        l.page, l.pages = math.ceil(ui.index/5), math.ceil(#ui.list/5)
        l.first = (l.page-1)*5 + 1
        l.previous, l.more = pager(row, row.x), pager(row, row.x+row.w*0.68)
        if item.command then
            l.action, l.command = item.active and "Ausschalten" or "Einschalten", item.command
            l.hint = "Gilt für dieses Fahrzeug, bis das Serverteam sie wieder ändert."
        elseif ui.tab == 2 then
            l.action, l.command = "Hinzufügen", "item " .. a.revision .. " " .. item.id
            l.hint = "Eine Einheit ins eigene Inventar übernehmen"
        else
            l.action, l.command = "Bereitstellen", "vehicle " .. item.id
            l.hint = "Ersetzt dein bisheriges Fahrzeug dieser Sitzung."
        end
    end
    return l
end

local function row(fonts, r, item, selected, small)
    Panel.row(r, selected)
    local pad, size = small and 10 or 16, small and 15 or 18
    local x, right, width = r.x + pad, r.x + r.w - pad, r.w - pad * 2
    local dy = item.detail and r.h >= 36 and (small and 8 or 11) or 0
    Panel.label(fonts.bold, item.title, x, r.cy-dy, size, paper, width*0.66)
    if dy > 0 then Panel.label(fonts.body, item.detail, x, r.cy+dy, size-2, soft, width*0.72) end
    Panel.label(fonts.bold, item.value, right, r.cy, size-1, item.active == false and soft or mint, width*0.30, "right")
end

local function money(ui, l, fonts, a)
    local function line(i, title, value, selected)
        row(fonts, l.rows[i], {title = title, value = value}, selected, l.small)
    end
    line(1, "Geldbörse", Money.format(a.cash))
    local cursor = clock.now() % 1 < 0.6 and "|" or ""
    row(fonts, l.rows[2], {
        title = "Betrag in EUR", detail = "Tippen · Klick zum Leeren", value = ui.amount .. cursor,
    }, true, l.small)
    for i, value in ipairs(Catalog.presets) do
        line(i+2, "Vorgabe", value .. " EUR", ui.amount == value)
    end
    line(6, "Nach Gutschrift", l.after or "–")
end

function Draw.menu(ui, a)
    local l, fonts = Draw.layout(ui, a), ui.hud.fonts
    local size, last = l.small and 13 or 16, l.rows[6]
    Panel.draw(l, fonts, "Adminmenü", "F5  ·  Lindenholm", Catalog.tabs, ui.tab)
    if ui.tab == 3 then
        money(ui, l, fonts, a)
    else
        for i = 1, 5 do
            local n = l.first + i - 1
            if ui.list[n] then row(fonts, l.rows[i], ui.list[n], ui.index == n, l.small) end
        end
        if l.previous then
            Panel.button(fonts.bold, l.previous, "Zurück", false, l.small)
            Panel.button(fonts.bold, l.more, "Weiter", false, l.small)
            Panel.label(fonts.bold, l.page .. " / " .. l.pages, last.cx, last.cy, size, soft, last.w*0.30, "center")
        else
            local keys = "WASD · Leertaste hoch · Strg runter · Umschalt schnell"
            Panel.label(fonts.body, keys, last.cx, last.cy, size, soft, last.w, "center")
        end
    end
    local hint = ui.note or ui.pending and "Warte auf den Server …" or l.hint
    Panel.label(fonts.body, hint, l.x, l.note, size, ui.note and warning or soft, l.size)
    Panel.button(fonts.bold, l.back, "Schließen", false, l.small)
    Panel.button(fonts.bold, l.next, l.action, l.command and not ui.pending, l.small)
end

return Draw
