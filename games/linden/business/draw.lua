local Money = require("games.linden.economy.money")
local Rules = require("games.linden.business.rules")
local notices = require("games.linden.business.notices")
local ink, soft, sea, dark = 0x142f3a, 0x4f6772, 0x09695e, 0x153e4c
local pale, white, coral = 0xe0ece8, 0xffffff, 0x9b432f
local tabs = {{"overview", "Betrieb"}, {"orders", "Auftragsbuch"}, {"bank", "Konto"}, {"goods", "Lager"}, {"team", "Team"}}

local function sidebar(d, ui, w)
    local state, x = d.state, 18
    local firm, job = state.firm, state.job
    local role = firm and "Firmenleitung" or job and Rules.roles[job.role] or "Lindenholm"
    local name = firm and firm.name or job and job.name or "Privat"
    overlay.rect(x, 100, w, ui.h-140, 16, dark)
    overlay.circle(x+20, 125, 4, 0xefbd76)
    ui:text(role, x+32, 125, 16, 0xc3e6df, w-44)
    ui:text(name, x+16, 155, 22, white, w-32, nil, "bold")
    local step = math.min(53, (ui.h-300)/5)
    for i, tab in ipairs(tabs) do
        if i <= 2 or firm then
            local id, y = tab[1], 186 + (i-1)*step
            local current = id == d.active
            d.keys["tab " .. id] = function() d:tab(id) end
            local over = ui:area("@tab " .. id, x+9, y, w-18, step-5)
            if current or over then overlay.rect(x+9, y, w-18, step-5, 10, current and pale or 0x275360) end
            local middle = y+(step-5)/2
            ui:text(tab[2], x+21, middle, 17, current and dark or white, w-64, nil, "bold")
            if id == "orders" and #state.orders > 0 then
                overlay.circle(x+w-30, middle, 12, 0xf1bd73)
                ui:text(tostring(#state.orders), x+w-30, middle, 16, ink, 20, "center", "bold")
            end
        end
    end
    if not firm or ui.h >= 610 then
        ui:text(firm and "Firmenkonto" or "Privates Konto", x+16, ui.h-145, 15, 0xc3e6df, w-32)
        ui:text(Money.format(firm and firm.bank or state.bank), x+16, ui.h-121, 21, white, w-32, nil, "bold")
    end
    ui:button("@refresh", "Neu laden", x+11, ui.h-88, w-22, 36, 0x295664)
end

local function row(ui, item, x, y, w, h, active)
    local id = "@" .. item.id
    local hot = active and ui:area(id, x, y, w, h)
    local bg = hot and 0xe2efec or white
    overlay.rect(x, y, w, h, 11, bg)
    if item.input then
        local focused = item.focused
        overlay.rect(x+2, y+5, 4, h-10, 2, focused and sea or 0xc5d5d4)
        ui:text(item.title, x+17, y+h/2, 17, soft, w*0.42)
        local cursor = focused and clock.now() % 1 < 0.6 and "|" or ""
        local value = item.value == "" and not focused and "Eingeben" or item.value
        ui:text(value .. cursor, x+w-17, y+h/2, 21, focused and sea or ink, w*0.49, "right", "bold")
        return
    end
    local space = item.value and math.min(163, w*0.33) or 0
    ui:text(item.title, x+15, y+h/2-10, 18, ink, w-31-space, nil, "bold")
    ui:text(item.detail, x+15, y+h/2+11, 16, soft, w-31-space)
    if item.counter then
        ui:button("@minus", "-", x+w-142, y+h/2-18, 38, 36, pale, ink)
        ui:text(item.value, x+w-77, y+h/2, 20, ink, 46, "center", "bold")
        ui:button("@plus", "+", x+w-50, y+h/2-18, 38, 36, pale, ink)
    elseif item.value then
        ui:text(item.value, x+w-16, y+h/2, 17, active and sea or ink, space-8, "right", "bold")
    end
end

local function content(d, ui, x, w)
    local room = ui.h - (#d.buttons > 0 and 280 or 224)
    local n = math.max(1, math.floor(room/60))
    local step = math.min(78, room / math.min(n, math.max(1, #d.rows)))
    local last = math.max(0, #d.rows - n)
    local hud = d.hud
    hud.scroll = math.max(0, math.min(hud.scroll, last))
    local right = x+w
    if d.keys.back then
        ui:button("@back", "Zurück", right-90, 100, 90, 34, pale, ink)
        right = right-100
    end
    if last > 0 then
        d.keys.earlier = function() hud.scroll = math.max(0, hud.scroll-n) end
        d.keys.later = function() hud.scroll = math.min(last, hud.scroll+n) end
        ui:button("@earlier", "<", right-140, 100, 34, 34, pale, ink)
        local page = ("%d-%d / %d"):format(hud.scroll+1, hud.scroll+n, #d.rows)
        ui:text(page, right-70, 117, 15, soft, 66, "center")
        ui:button("@later", ">", right-34, 100, 34, 34, pale, ink)
        right = right-151
    end
    ui:text(d.title, x, 116, 24, ink, right-x-6, nil, "bold")
    ui:text(d.detail, x, 146, 16, soft, w)
    for i = 1, math.min(n, #d.rows) do
        local item = d.rows[hud.scroll+i]
        row(ui, item, x, 166+(i-1)*step, w, step-6, d.keys[item.id])
    end
    if #d.rows == 0 then
        ui:text("Keine Einträge", x+w/2, 166+room*0.42, 21, soft, w, "center", "bold")
    end
    for i, button in ipairs(d.buttons) do
        local width = (w+10)/#d.buttons
        ui:button("@" .. button.id, button.label, x+(i-1)*width, ui.h-108, width-10, 42,
            d.mail.pending and soft or button.danger and coral or sea)
    end
end

return function(d, ui)
    local w = math.floor(ui.w*0.252)
    local x = w+40
    local note = d.mail.pending and "Bitte warten ..." or d.note or notices[d.mail.status]
    if not d.state then
        ui:text(note or "Firmenregister", ui.w/2, ui.h/2, 20, ink, ui.w-70, "center", "bold")
        if not d.mail.pending then ui:button("@refresh", "Neu laden", ui.w/2-80, ui.h/2+32, 160, 40) end
        return
    end
    sidebar(d, ui, w)
    content(d, ui, x, ui.w-x-22)
    ui:text(note or d.hint or "", x, ui.h-44, 16, note and sea or soft, ui.w-x-22)
end
