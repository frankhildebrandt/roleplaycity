local Panel = require("games.linden.ui.panel")
local Goods = require("games.linden.economy.goods")
local Items = require("games.linden.economy.ui.items")
local Luggage = require("games.linden.economy.luggage")
local Money = require("games.linden.economy.money")
local icon = require("games.linden.economy.ui.icons")
local label = Panel.label
local mint, paper, soft, amber = 0x98e7c9, 0xfff9ee, 0xb5cdd0, 0xffc288
local ink, slate, green = 0x15353c, 0x526765, 0x16695a

local function product(fonts, l, r, selected)
    local x, y, w, h = r.x, r.y, r.w, r.h
    local px = l.small and 15 or 21
    local detail = h >= px*8.6
    local text = px * (detail and 3.9 or 2.8)
    local size = math.min(122, h-text-6, w*.64)
    local top = y + h - text
    local edge = selected and 2 or 1
    overlay.rect(x, y, w, h, 11, selected and mint or 0x45646a)
    overlay.rect(x+edge, y+edge, w-2*edge, h-2*edge, 10, selected and 0x254a4c or 0x1e3942)
    local good = Goods[r.id]
    local blocked = r.owned or r.closed or r.left == 0
    local price = r.owned and "Im Besitz" or r.left == 0 and "Ausverkauft" or (good and good.script and "Rezept · " or "") .. Money.format(r.price)
    if r.left and r.left > 0 and r.left < Luggage.stack then price = price .. " · noch " .. r.left end
    -- Many goods in a small window: the picture moves beside the price and the footprint is left out.
    local compact = h < px*4.4
    if compact then
        local side = h*.46
        icon(r.id, x+5+side/2, y+h-5-side/2, side)
        label(fonts.bold, r.name, x+8, y+px*.9, px-2, paper, w-px*2-6)
        label(fonts.bold, price, x+w-8, y+h-px*.95, px-2, blocked and soft or mint, w-side-20, "right")
    else
        icon(r.id, r.cx, (y+top)/2+2, size)
    end
    if good and not compact then
        local width, height = px*2.45, px*1.35
        overlay.rect(x+px*.4, y+px*.34, width, height, 6, 0x112a32)
        label(fonts.bold, good.w .. " × " .. good.h, x+px*.4+width/2, y+px, px-2, soft, width-6, "center")
    end
    if not compact then label(fonts.bold, r.name, r.cx, top+px*.45, px, paper, w-12, "center") end
    if detail then label(fonts.body, r.description, r.cx, top+px*1.52, px-3, soft, w-14, "center") end
    if not compact then label(fonts.bold, price, r.cx, y+h-px, px, blocked and soft or mint, w-10, "center") end
    if not blocked then
        local cx, cy = x+w-px, y+px
        overlay.circle(cx, cy, px*.68, selected and mint or 0x335960)
        local color = selected and ink or paper
        overlay.line(cx-4, cy, cx+4, cy, 1.8, color)
        overlay.line(cx, cy-4, cx, cy+4, 1.8, color)
    end
end

local function line(fonts, l, r, hot)
    local size = math.min(l.small and 13 or 17, r.h / 2.5)
    local px = math.min(r.h*.84, l.small and 30 or 54)
    local x = r.x + px + l.gap
    local right = r.x + r.w - (l.reviewing and l.gap or size*2.15)
    local space = right-x
    if hot and not l.reviewing then overlay.rect(r.x, r.y+1, r.w, r.h-2, 6, 0xe7e6d9) end
    icon(r.id, r.x+px/2+2, r.cy, px)
    label(fonts.bold, r.name, x, r.cy-size*.58, size+1, ink, space*.61)
    label(fonts.body, r.count .. " × " .. Money.format(r.price), x, r.cy+size*.59, size, slate, space*.61)
    label(fonts.bold, Money.format(r.price*r.count), right, r.cy, size+1, green, space*.38, "right")
    if not l.reviewing then
        local cx = r.x+r.w-size
        overlay.circle(cx, r.cy, size*.79, hot and 0xc36643 or 0xd7d8ca)
        overlay.line(cx-size*.4, r.cy, cx+size*.4, r.cy, 2, hot and paper or ink)
    end
end

local function receipt(ui, l, focus, drop)
    local fonts, s, g = ui.editor.fonts, l.side, l.gap
    local px, head = l.small and 14 or 19, l.small and 36 or 59
    local x, right, y = s.x+2*g, s.x+s.w-2*g, s.y+head/2
    if drop then overlay.rect(s.x-3, s.y-3, s.w+6, s.h+6, 15, mint) end
    overlay.rect(s.x, s.y, s.w, s.h, 12, drop and 0xe2f7e6 or 0xf6f1e4)
    label(fonts.serif, "Einkaufskorb", x, y, px*1.22, ink, s.w*.64)
    label(fonts.bold, l.units .. " Stück", right, y, px-1, green, s.w*.27, "right")
    overlay.rect(x, s.y+head, right-x, 1, 0, 0xc8ccbd)
    local seam = l.totalY-px*1.25
    if l.units == 0 then
        local cy = (s.y+head+seam)/2
        icon("basket", s.cx, cy-px, math.min(85, (seam-s.y-head)*.51))
        label(fonts.bold, "Artikel hier ablegen", s.cx, cy+px*1.95, px, green, s.w-4*g, "center")
    end
    for _, r in ipairs(l.lines) do line(fonts, l, r, focus == r) end
    for left = x, right-5, 10 do overlay.rect(left, seam, 5, 1, 0, 0xb0b9a9) end
    label(fonts.bold, "Gesamt", x, l.totalY, px, ink, s.w*.35)
    label(fonts.bold, Money.format(l.total), right, l.totalY, px*1.3, ink, s.w*.55, "right")
    local function button(r, name, primary)
        local hot = focus == r
        local bg = primary and (hot and 0x205851 or green) or hot and 0xc3cfbe or 0xdddfd1
        overlay.rect(r.x, r.y, r.w, r.h, 8, bg)
        label(fonts.bold, name, r.cx, r.cy, px, primary and paper or ink, r.w-10, "center")
    end
    if l.reviewing then
        button(l.cancel, "Zurück zum Korb")
    elseif l.units > 0 then
        button(l.clear, "Leeren")
        button(l.review, "Zur Kasse", true)
    else
        label(fonts.body, l.stock[1].closed and "Hier bedient gerade niemand" or "Noch keine Ware gewählt", s.cx, s.y+s.h-l.bar/2-g, px-1, slate, s.w-4*g, "center")
    end
end

local function payment(ui, l, r, focus, name)
    local after = ui.state[r.kind]-l.total
    local size = l.small and 16 or 21
    local text = after < 0 and "Guthaben reicht nicht" or "Danach " .. Money.format(after)
    local x, width = r.x+2*l.gap, r.w-4*l.gap
    Panel.row(r, focus == r)
    label(ui.editor.fonts.bold, name, x, r.cy-size*.7, size, paper, width*.6)
    label(ui.editor.fonts.body, text, x, r.cy+size*.66, size-1, after < 0 and amber or soft, width)
    label(ui.editor.fonts.bold, Money.format(l.total), x+width, r.cy-size*.7, size, mint, width*.39, "right")
end

-- The pockets and every worn bag, each with what is left of its fields and its weight.
local function capacity(ui, m, size)
    local fonts, e, top = ui.editor.fonts, ui.state, 5.2
    local function line(bag)
        label(fonts.bold, Luggage[bag.id].name, m.x, m.y+size*top, size, paper, m.w)
        label(fonts.body, Items.capacity(bag), m.x, m.y+size*(top+1.4), size, soft, m.w)
        top = top + 3.4
    end
    line(e.pocket)
    for slot = 1, #Luggage.places do
        local bag = e.worn.slots[slot]
        if bag and bag.slots then line(bag) end
    end
end

return function(ui, l, focus, target)
    local fonts, m = ui.editor.fonts, l.main
    local size = l.small and 14 or 19
    local s, y = l.side, l.titleY
    local function balance(name, amount, dy)
        label(fonts.body, name, s.x, y+dy, size, soft, s.w*.42)
        label(fonts.bold, Money.format(amount), s.x+s.w, y+dy, size, paper, s.w*.56, "right")
    end
    balance("Geldbörse", ui.state.cash, -size*.62)
    balance("Bankkonto", ui.state.bank, size*.62)
    if ui.page.full then
        label(fonts.bold, "Der Einkauf passt nicht.", m.x, m.y+size, size+2, amber, m.w)
        label(fonts.body, "Prüfe freie Felder, Gewicht und freie Hände.", m.x, m.y+size*2.8, size, paper, m.w)
        capacity(ui, m, size)
    elseif l.reviewing then
        local title = l.bank and "Wie möchtest du bezahlen?" or "Hier ist nur Barzahlung möglich."
        label(fonts.bold, title, m.x, m.y+size, size+1, paper, m.w)
        payment(ui, l, l.cash, focus, "Bar bezahlen")
        if l.bank then payment(ui, l, l.bank, focus, "Mit Karte bezahlen") end
    else
        label(fonts.bold, "Sortiment", m.x, m.y+size*.83, size, paper, m.w*.5)
        if l.service then Panel.button(fonts.bold, l.service, "Bankservice", false, l.small) end
        for _, r in ipairs(l.stock) do product(fonts, l, r, focus == r) end
    end
    receipt(ui, l, focus, target == l.basket)
end
