-- Langford Pay shows the account of the Inselbank: balance, movements of this session and transfers to contacts from anywhere. Cash is
-- still paid in and out at a machine.
local Money = require("games.linden.economy.money")
local Ledger = require("games.linden.economy.ledger")
local answers = require("games.linden.economy.notices")
local Offences = require("games.linden.records.offences")
local People = require("games.linden.devices.people")
local Phonebook = require("games.linden.social.phonebook")
local Field = require("games.linden.devices.field")
local Icons = require("games.linden.devices.icons")
local Widgets = require("games.linden.devices.widgets")
local Bank = {title = "Langford Pay", label = "Langford", kind = "Dein Konto bei der Inselbank", icon = "steps", color = 0x18272b,
              ink = 0xd7b67f}

local function sheet(hud)
    return hud:sheet("bank")
end

local function request(view, hud, action)
    local state = sheet(hud)
    state.waiting = {since = clock.now(), last = view.inbox.economy, action = action}
    Ledger.expect(view.inbox, action)
    hud:send("econ " .. action)
end

local function account(view)
    return view.inbox.economy and view.inbox.economy.state
end

function Bank.open(view, hud)
    local state = sheet(hud)
    state.note, state.amount, state.review = nil, nil, nil
    state.mode = hud.number and "amount" or nil
    if hud.number then state.amount = Field.new(9, {only = "[%d,.]"}) end
    request(view, hud, "view")
end

function Bank.back(hud)
    return sheet(hud).mode and "bank" or "home"
end

function Bank.field(hud)
    local state = sheet(hud)
    return state.mode == "amount" and not state.review and not state.waiting and state.amount
end

-- A lost answer only triggers a fresh look at the balance, never a second payment.
local function settle(view, hud)
    local state = sheet(hud)
    local waiting, answer = state.waiting, view.inbox.economy
    if not waiting then return end
    if answer and answer ~= waiting.last and not answer.key then
        state.waiting = nil
        if waiting.action == "view" then return end
        state.note = answer.status == "paid" and (waiting.action:find(" fine ") and "Bußgeld bezahlt." or "Überweisung ausgeführt.") or answers[answer.status]
        state.review = nil
        if answer.status == "paid" then state.mode, state.amount, hud.number = nil, nil, nil end
        if answer.status == "busy" or answer.status == "changed" then request(view, hud, "view") end
    elseif clock.now() - waiting.since > 3 then
        if waiting.action ~= "view" then
            state.note, state.mode, state.review = "Keine Antwort. Prüfe deinen Kontostand.", nil, nil
        end
        request(view, hud, "view")
    end
end

local function card(ui, money, x, y, w)
    overlay.rect(x, y, w, 106, 16, Bank.color)
    overlay.rect(x, y + 74, w, 32, 16, 0x233a40)
    overlay.rect(x, y + 74, w, 14, 0, 0x233a40)
    Icons.draw(Bank.icon, x + w - 38, y + 38, 40, Bank.ink)
    ui:text("Kontostand", x + 16, y + 20, 15, 0xd8d2c4, w - 90)
    ui:text(money and Money.format(money.bank) or "...", x + 16, y + 47, 29, 0xffffff, w - 84, nil, "bold")
    ui:text("Geldbörse   " .. (money and Money.format(money.cash) or "..."), x + 16, y + 90, 16, Bank.ink, w - 32)
end

local function movement(ui)
    return function(entry, x, y, w)
        Widgets.row(ui, nil, x, y, w, 46)
        ui:text(entry.text, x + 8, y + 15, 17, ui.theme.ink, w - 140, nil, "bold")
        ui:text(entry.time, x + 8, y + 33, 14, ui.theme.soft, w - 140)
        local plus = entry.amount > 0
        ui:text((plus and "+ " or "- ") .. Money.format(math.abs(entry.amount)), x + w - 8, y + 23, 17,
            plus and ui.theme.accent or ui.theme.ink, 126, "right", "bold")
    end
end

-- Fines of the police that are still open. The first tap asks before the money leaves the account.
local function bills(ui, view, state, x, y, w)
    for i = 1, math.min(2, #view.inbox.bills) do
        local bill = view.inbox.bills[i]
        overlay.rect(x, y, w, 54, 13, ui.theme.panel)
        ui:text(Offences.describe(bill.offences), x + 12, y + 17, 16, ui.theme.ink, w - 128, nil, "bold")
        ui:text("Bußgeld  ·  " .. Money.format(bill.cents), x + 12, y + 37, 15, ui.theme.warn, w - 128)
        ui:button("@fine " .. bill.id, state.waiting and "..." or state.bill == bill.id and "Sicher?" or "Bezahlen", x + w - 106, y + 10, 96, 34)
        y = y + 62
    end
    return y
end

local function overview(ui, view, hud, state)
    local x, w = Widgets.column(ui)
    card(ui, account(view), x, 98, w)
    ui:button("@choose", "Überweisen", x, 214, w, 42)
    local top = bills(ui, view, state, x, 266, w)
    ui:text(state.note or "Bewegungen seit der Anmeldung", x + 3, top + 9, 15, state.note and ui.theme.accent or ui.theme.soft, w - 6,
        nil, "bold")
    local list = view.inbox.ledger
    if #list == 0 then return Widgets.empty(ui, "Noch keine Bewegungen", "Bargeld gibt es am Automaten.", top + 64) end
    Widgets.list(ui, hud, list, top + 22, ui.h - 40, 46, movement(ui))
end

local function recipients(ui, view, hud)
    local list = {}
    for _, person in ipairs(Phonebook.sorted(view.inbox)) do
        if person.slot and not person.blocked then list[#list + 1] = person end
    end
    if #list == 0 then
        return Widgets.empty(ui, "Kein Kontakt erreichbar", "Empfänger müssen online und gespeichert sein.", 170)
    end
    Widgets.list(ui, hud, list, 97, ui.h - 40, 58, function(person, x, y, w)
        Widgets.row(ui, "@to " .. person.number, x, y, w, 58)
        People.face(ui, person, x + 24, y + 28, 19)
        ui:text(person.name, x + 53, y + 19, 18, ui.theme.ink, w - 60, nil, "bold")
        ui:text(person.number, x + 53, y + 40, 15, ui.theme.soft, w - 60)
    end)
end

local function hint(money, cents)
    if not cents then return "Betrag eingeben, z. B. 12,50" end
    if not money then return "Kontostand wird geladen" end
    if cents > money.bank then return "Dafür reicht das Guthaben nicht" end
end

local function amount(ui, view, hud, state, time)
    local person, money = view.inbox.contacts[hud.number], account(view)
    local x, w = Widgets.column(ui, 420)
    if not person or person.stranger or not person.slot then
        return Widgets.empty(ui, "Nicht erreichbar", "Speichere die Nummer und warte auf den Kontakt.", 170)
    end
    People.face(ui, person, ui.w / 2, 134, 30)
    ui:text("An " .. person.name, ui.w / 2, 184, 21, ui.theme.ink, w, "center", "bold")
    ui:text("Verfügbar   " .. (money and Money.format(money.bank) or "..."), ui.w / 2, 209, 16, ui.theme.soft, w, "center")
    local cents = Money.parse(state.amount.value)
    local issue = hint(money, cents)
    if state.review and not issue then
        ui:text(Money.format(cents), ui.w / 2, 256, 34, ui.theme.ink, w, "center", "bold")
        ui:text("Danach   " .. Money.format(money.bank - cents), ui.w / 2, 290, 16, ui.theme.soft, w, "center")
        ui:button("@pay", state.waiting and "Wird überwiesen ..." or "Jetzt überweisen", x, 318, w, 44)
        return Widgets.quiet(ui, "@change", "Ändern", x, 370, w, 42)
    end
    Field.draw(ui, state.amount, x, 236, w, 1, "Betrag in EUR", time)
    ui:text(state.note or issue or Money.format(cents), ui.w / 2, 296, 16, ui.theme.soft, w, "center")
    if not issue then ui:button("@review", "Prüfen", x, 318, w, 44) end
end

function Bank.draw(ui, view, hud, time)
    settle(view, hud)
    local state = sheet(hud)
    if state.mode == "choose" then return recipients(ui, view, hud) end
    if state.mode == "amount" then return amount(ui, view, hud, state, time) end
    overview(ui, view, hud, state)
end

local function pay(view, hud, state)
    local money, cents = account(view), Money.parse(state.amount.value)
    if state.waiting or hint(money, cents) then return end
    request(view, hud, ("%d wire %s %d"):format(money.revision, hud.number, cents))
end

local function fine(view, hud, state, id)
    local money = account(view)
    if state.waiting or not money then return end
    if state.bill ~= id then state.bill = id return end
    state.bill = nil
    request(view, hud, ("%d fine %d"):format(money.revision, id))
end

function Bank.badge(inbox) return #inbox.bills end

function Bank.press(action, view, hud)
    local state = sheet(hud)
    local bill = tonumber(action:match("^fine (%d+)$"))
    if bill then return fine(view, hud, state, bill) end
    state.bill = nil
    local number = action:match("^to (%d+)$")
    if number then return hud:show("bank", view, number) end
    if action == "choose" then state.mode, state.note, hud.scroll = "choose", nil, 0
    elseif action == "review" and state.amount and not hint(account(view), Money.parse(state.amount.value)) then
        state.review, state.note = true, nil
    elseif action == "change" and not state.waiting then state.review = nil
    elseif action == "pay" and state.review then pay(view, hud, state) end
end

function Bank.submit(view, hud)
    Bank.press("review", view, hud)
end

return Bank
