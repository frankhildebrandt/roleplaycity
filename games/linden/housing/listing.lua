local Money = require("games.linden.economy.money")
local Homes = require("games.linden.housing.homes")
local plan = require("games.linden.housing.plan")
local Listing = {}
local ink, soft, pale, red = 0x112f39, 0x526975, 0xe2ece9, 0x9e3f36
local status = {free = "Frei", occupied = "Vergeben", owner = "Mein Zuhause", key = "Schlüssel", guest = "Gast"}

-- Each group of four listings fits on the tablet at its smallest logical size.
function Listing.list(ui, box, flat, width)
    local offset = 0
    for i, unit in ipairs(Homes) do
        if unit == flat then offset = math.floor((i-1)/4)*4 end
    end
    ui:text(flat.site.address, 24, 117, 21, ink, width-114, nil, "bold")
    ui:button("@travel", "Anreisen", width-74, 100, 92, 33, pale, ink)
    local step = (ui.h-173-(#Homes > 4 and 40 or 0))/4
    for i = 1, 4 do
        local unit = Homes[offset+i]
        if not unit then break end
        local home, y = box.homes[unit.id], 144+(i-1)*step
        local hot = ui:area("@choose " .. unit.id, 20, y, width, step-8)
        local selected = unit == flat
        local color = selected and 0xffffff or ink
        overlay.rect(20, y, width, step-8, 12, selected and unit.color or hot and pale or 0xffffff)
        overlay.rect(31, y+13, 4, step-34, 2, selected and 0x9affffff or unit.color)
        ui:text(unit.title, 46, y+step*.23, 18, color, width-36, nil, "bold")
        local price = home and home.paid and "Eigentum" or Money.format(unit.rent) .. " / 30 Tage"
        ui:text(unit.size .. " m²   ·   " .. price, 46, y+step*.48, 16, selected and 0xf2f7fd or soft, width-36)
        local label = home and status[home.role] or "Lädt ..."
        if home and #home.rings > 0 then label = label .. "   ·   Klingel (" .. #home.rings .. ")" end
        ui:text(label, 46, y+step*.72, 15, selected and color or unit.color, width-36, nil, "bold")
    end
    if offset > 0 then ui:button("@choose " .. Homes[offset].id, "Zurück", 20, ui.h-67, 94, 32, pale, ink) end
    if Homes[offset+5] then ui:button("@choose " .. Homes[offset+5].id, "Weiter", width-74, ui.h-67, 94, 32, pale, ink) end
end

local details = {
    free = {"Besichtigung", "Öffne die freie Wohnung mit E.", "Abschluss vor Ort."},
    occupied = {"Vergeben", "Drücke E an der Wohnungstür", "und warte dort auf Einlass."},
    key = {"Eigener Schlüssel", "Öffne die Wohnungstür mit E.", "Dein Schlüssel gilt bis zum Widerruf."},
    guest = {"Zu Besuch", "Mit E kommst du hinein.", "Beim Verlassen endet dein Besuch."},
}

function Listing.contract(ui, flat, home, me, x, y, w, h)
    local info, width = details[home.role], math.floor(w*.48)
    local px, pw = x+width+12, w-width-12
    plan(ui, flat, x, y, width, h-49)
    if info then
        ui:text(info[1], px, y+h*.15, 23, flat.color, pw, nil, "bold")
        ui:text(info[2], px, y+h*.27, 16, ink, pw)
        local buy = home.role == "free" and flat.price and ("Kaufpreis " .. Money.format(flat.price))
        ui:text(buy or info[3], px, y+h*.35, 16, ink, pw)
    elseif home.paid then
        ui:text("Eigentum", px, y+h*.15, 23, flat.color, pw, nil, "bold")
        ui:text("Unbefristet, ohne Mietzahlungen.", px, y+h*.27, 16, ink, pw)
        ui:text("Rückgabe zum Kaufpreis möglich.", px, y+h*.35, 16, ink, pw)
    else
        ui:text("Bezahlt bis", px, y+h*.14, 16, soft, pw)
        ui:text(os.date("%d.%m.%Y um %H:%M", home.expires), px, y+h*.25, 21, ink, pw, nil, "bold")
        ui:text("Keine automatische Verlängerung", px, y+h*.36, 16, soft, pw)
    end
    local term = home.paid and "Kaufpreis" or "pro 30 Tage"
    ui:text(Money.format(home.paid or flat.rent), px, y+h*.56, 27, ink, pw, nil, "bold")
    ui:text(term .. "   ·   " .. flat.size .. " m²", px, y+h*.68, 16, soft, pw)
    if home.paid then
        ui:button("@ask sell", "Zum Kaufpreis zurückgeben", x, y+h-40, w, 40, 0xfae7e2, red)
    elseif home.role == "owner" then
        ui:button("@ask quit", "Ausziehen", x, y+h-40, width, 40, 0xfae7e2, red)
        ui:button("@ask extend", "30 Tage verlängern", px, y+h-40, pw, 40, flat.color)
    elseif home.role == "free" and Homes.canSign(flat, me) then
        ui:button("@ask rent", "Für 30 Tage mieten", x, y+h-40, flat.price and width or w, 40, flat.color)
        if flat.price then
            ui:button("@ask buy", "Kaufen · " .. Money.format(flat.price), px, y+h-40, pw, 40, pale, ink)
        end
    elseif home.role == "occupied" and Homes.atBell(flat, me) then
        ui:button("@ring", "Klingeln", x, y+h-40, w, 40, flat.color)
    else
        local text = home.role == "free" and "Vertragsabschluss am Aushang, vor der Tür oder in der Wohnung."
            or "Die Wohnungstür liegt im Flur · " .. flat.direction
        ui:text(text, x+w/2, y+h-20, 16, soft, w, "center")
    end
end

Listing.labels = {buy = "Jetzt kaufen", sell = "Zurückgeben", rent = "Jetzt mieten", extend = "Verlängern", quit = "Jetzt ausziehen",
    grant = "Schlüssel geben", revoke = "Schlüssel entziehen"}

function Listing.confirm(ui, flat, offer, x, y, w, h)
    local verb = offer.action:match("^%a+")
    local title, detail, note = Listing.labels[verb], offer.name, "Der Zugang gilt bis zum Widerruf oder Auszug."
    if verb == "quit" then
        detail, note = "Alle Schlüssel und deine Einrichtung gehen verloren.", "Die restliche Miete wird nicht erstattet."
    elseif verb == "buy" then
        detail = "Einmalig " .. Money.format(flat.price) .. " vom Bankkonto abbuchen."
        note = "Unbefristetes Eigentum. Rückgabe zum Kaufpreis möglich."
    elseif verb == "sell" then
        detail = "Du erhältst " .. Money.format(offer.paid) .. " auf dein Bankkonto zurück."
        note = "Alle Schlüssel und deine Einrichtung gehen verloren."
    elseif verb == "rent" or verb == "extend" then
        detail = "Für 30 Tage werden " .. Money.format(flat.rent) .. " vom Konto abgebucht."
        note = "Die Miete läuft auch offline. Du verlängerst selbst."
    elseif verb == "revoke" then
        note = "Diese Person verliert den Zugang sofort."
    end
    local color = (verb == "quit" or verb == "sell" or verb == "revoke") and red or flat.color
    overlay.rect(x, y, w, h, 14, 0xffffff)
    ui:text(title .. "?", x+21, y+h*.20, 24, color, w-42, nil, "bold")
    ui:text(detail, x+21, y+h*.39, 18, ink, w-42, nil, "bold")
    ui:text(note, x+21, y+h*.52, 16, soft, w-42)
    ui:button("@cancel", "Abbrechen", x+20, y+h-64, w*.38, 42, pale, ink)
    ui:button("@confirm", title, x+w*.38+30, y+h-64, w*.62-50, 42, color)
end

return Listing
