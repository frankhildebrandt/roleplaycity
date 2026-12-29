local Money = require("games.linden.economy.money")
local Goods = require("games.linden.economy.goods")
local Rules = require("games.linden.business.rules")
local Book = {}

local function description(order)
    if order.kind == "hire" then return "Arbeitsvertrag", Rules.roles[order.subject] end
    if order.kind == "bill" then return "Rechnung", order.subject end
    local buy = order.kind == "buy"
    if order.side == "peer" then buy = not buy end
    return buy and "Einkauf" or "Verkauf", order.count .. " × " .. Goods[order.subject].name
end

function Book.orders(d)
    d.title, d.detail = "Auftragsbuch", "Anfragen und bestätigte Lieferungen   ·   Jeweils zehn Minuten gültig"
    for _, order in ipairs(d.state.orders) do
        local title, detail = description(order)
        local status = order.accepted and "Bestätigt" or order.side == "peer" and "Eingang" or "Offen"
        local partner = order.side == "peer" and order.firm or order.person
        d:row("order " .. order.id, title .. "   ·   " .. detail, status .. "   ·   " .. partner,
            Money.format(order.amount), function() d:open("order", order) end)
    end
    d.hint = "Die Abmeldung einer beteiligten Person storniert den offenen Vorgang."
end

function Book.order(d, order)
    local title, subject = description(order)
    local peer = order.side == "peer"
    d.title, d.detail = title .. "   ·   #" .. order.id, order.firm .. "   ·   " .. order.person
    local confirm
    if order.kind == "hire" then
        confirm = "Vertrag annehmen"
        d:row("terms", subject, "Lohn je erfolgreicher Übergabe", Money.format(order.amount))
        d:row("termsInfo", "Arbeitsvertrag", "Änderungen ersetzen alte Konditionen und stornieren zugewiesene Aufträge.")
    elseif order.kind == "bill" then
        confirm = "Jetzt bezahlen"
        d:row("terms", subject, "Sofortige Zahlung vom privaten Konto an die Firma", Money.format(order.amount))
        if peer then d:row("bank", "Privates Bankkonto", "Aktuelles Guthaben", Money.format(d.state.bank)) end
    else
        local purchase = order.kind == "sell"
        local effect = purchase and "Du bezahlst und erhältst Ware." or "Du gibst Ware ab und erhältst Geld."
        confirm = purchase and "Verbindlich kaufen" or "Verbindlich verkaufen"
        d:row("terms", subject, peer and effect or "Gesamtpreis bei der Übergabe", Money.format(order.amount))
        d:row("assigned", order.worker, "Für die Firma vor Ort   ·   Sichtkontakt bis 3,25 m",
            order.accepted and "Bestätigt" or "Angefragt")
        if order.side == "worker" and d.state.job then
            d:row("payment", "Dein Lohn", "Direkt aufs Bankkonto bei der Übergabe", Money.format(d.state.job.wage))
        else
            d:row("payment", "Zahlung bei Übergabe", "Bis dahin kannst du diese Bestellung jederzeit stornieren.")
        end
    end
    d:button("cancel", peer and not order.accepted and "Ablehnen" or "Stornieren", function()
        d:send("cancel " .. order.id, "orders")
    end, true)
    if peer and not order.accepted then
        d:button("accept", confirm, function() d:send("accept " .. order.id, "orders") end)
    elseif order.accepted and order.responsible then
        d:button("deliver", "Jetzt übergeben", function() d:send("deliver " .. order.id, "orders") end)
    end
end

function Book.review(d, review)
    d.title, d.detail = review.title, review.detail
    for i, row in ipairs(review.rows) do d:row("check " .. i, row[2], row[1], row[3]) end
    d:button("commit", review.confirm, function() d:send(review.command, review.tab) end, review.danger)
    d.hint = "Bitte alle Angaben vor der Bestätigung prüfen."
end

return Book
