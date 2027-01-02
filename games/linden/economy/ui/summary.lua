local Goods = require("games.linden.economy.goods")
local Items = require("games.linden.economy.ui.items")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local icon = require("games.linden.economy.ui.icons")
local label = require("games.linden.ui.panel").label
local mint, paper, soft, amber = 0x98e7c9, 0xfff9ee, 0xb5cdd0, 0xffc288

local function inspect(ui, fonts, l, r, top)
    local s, gap = l.side, l.gap
    local h, w = s.y+s.h-top, s.w
    local size = l.small and 14 or 18
    overlay.rect(s.x, top, w, h, 11, 0x1b373e)
    local good = r and Goods[r.id]
    local title = good and good.name or r and r.name or r and r.kind == "quick" and "Freie Taste" or "Freier Platz"
    local detail = good and Items.detail(ui, r) or "Artikel hier ablegen"
    local weight = good and Items.measure(r) or ""
    if good and r.count == 0 then weight = "Nicht dabei" end
    local inner = w-2*gap
    local lines = good and Items.lines(good, detail, fonts.bold, size-1, inner, 3) or {detail}
    local room = h - (#lines-1)*(size+1)
    local art = math.min(94, room - 4.3*size)
    local cy = top + (room + math.max(0, art))*.5
    if art > 0 and good then
        icon(r.id, s.cx, top+(room-3.1*size)*.5, art)
    else
        cy = top+room/2
    end
    label(fonts.bold, title, s.cx, cy-size*1.1, size+2, paper, inner, "center")
    label(fonts.body, weight, s.cx, cy+size*.17, size, soft, inner, "center")
    for i, line in ipairs(lines) do
        label(fonts.bold, line, s.cx, cy+size*1.46+(i-1)*(size+1), size-1, mint, inner, "center")
    end
end

-- A small window has no room beside the grid. One line has to do.
local function brief(ui, l)
    local e, fonts = ui.state, ui.editor.fonts
    local function need(key) return math.min(100, math.floor(100 * (e[key]+ui.elapsed) / Needs[key])) end
    local hunger, thirst = need("hunger"), need("thirst")
    local right = l.jacket.label and l.jacket.x-l.gap or l.x+l.width
    local left = l.x+112
    label(fonts.bold, Money.format(e.cash), left, l.titleY, 13, mint, (right-left)*.38)
    label(fonts.body, ("Hunger %d %% · Durst %d %%"):format(hunger, thirst), right, l.titleY, 13,
        math.max(hunger, thirst) >= Needs.warning and amber or soft, (right-left)*.6, "right")
end

return function(ui, l, focus)
    if l.side.w == 0 then return brief(ui, l) end
    local e, fonts, s = ui.state, ui.editor.fonts, l.side
    local size = l.small and 13 or 18
    local h = l.group and s.h*.63 or s.h
    local pad = l.small and 9 or 21
    local x, top, width = s.x+pad, s.y+pad, s.w-2*pad
    local step = (h-2*pad)/7
    overlay.rect(s.x, s.y, s.w, h, 12, 0xd018343c)
    label(fonts.serif, ui.editor.profile.name, x, top+step*.39, size*1.36, paper, width)
    local function pair(row, title, value, color)
        local y = top + (row+.45)*step
        label(fonts.body, title, x, y, size, soft, width*.41)
        label(fonts.bold, value, x+width, y, size, color, width*.57, "right")
    end
    pair(1, "Geldbörse", Money.format(e.cash), mint)
    pair(2, "Bankkonto", Money.format(e.bank), paper)
    local function bar(row, title, key)
        local value = math.min(100, math.floor(100 * (e[key]+ui.elapsed) / Needs[key]))
        local color = value >= Needs.warning and amber or mint
        pair(row, title, value .. " %", color)
        local y = top + (row+.81)*step
        overlay.rect(x, y, width, 4, 2, 0x38545c)
        if value > 0 then overlay.rect(x, y, width * value / 100, 4, 2, color) end
    end
    bar(3, "Hunger", "hunger")
    bar(4, "Durst", "thirst")
    local effect, seconds = Goods[e.effect], e.remaining-ui.elapsed
    pair(5, "Wirkung", seconds > 0 and effect.name .. " · " .. seconds .. " s" or "Nüchtern",
        seconds > 0 and amber or paper)
    local due = Money.interval - e.online - ui.elapsed
    local pay = due > 0 and ("%d:%02d min"):format(math.floor(due/60), due%60) or "Fällig"
    pair(6, "Gehalt", l.group and pay or Money.format(Money.salary + (ui.editor.wage or 0)) .. " · " .. pay, soft)
    if l.group then inspect(ui, fonts, l, focus, s.y+h+l.gap) end
end
