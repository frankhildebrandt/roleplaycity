-- What somebody still has to pay in Langford Pay: fines of the police and bills of businesses.
local Money = require("games.linden.economy.money")
local Offences = require("games.linden.records.offences")
local Parts = require("games.linden.devices.files.parts")
local Widgets = require("games.linden.devices.widgets")
local Dues = {height = 62}

function Dues.count(inbox) return #inbox.bills + #inbox.invoices end

-- Everything that is open. `id` names it in the taps and requests.
function Dues.list(inbox)
    local list = {}
    for _, bill in ipairs(inbox.bills) do
        list[#list + 1] = {id = "fine " .. bill.id, title = Offences.describe(bill.offences), kind = "Bußgeld", cents = bill.cents}
    end
    for _, bill in ipairs(inbox.invoices) do
        list[#list + 1] = {id = ("invoice %d %d"):format(bill.job, bill.id), title = bill.firm, kind = "Rechnung", cents = bill.cents,
                           purpose = bill.purpose}
    end
    return list
end

-- A fine asks once more before the money leaves the account. A bill first shows what it is for.
local function row(ui, state, due, x, y, w)
    overlay.rect(x, y, w, 54, 13, ui.theme.panel)
    ui:text(due.title, x + 12, y + 17, 16, ui.theme.ink, w - 128, nil, "bold")
    ui:text(due.kind .. "  ·  " .. Money.format(due.cents), x + 12, y + 37, 15, ui.theme.warn, w - 128)
    local label = due.purpose and "Ansehen" or state.bill == due.id and "Sicher?" or "Bezahlen"
    ui:button((due.purpose and "@due " or "@") .. due.id, state.waiting and "..." or label, x + w - 106, y + 10, 96, 34)
end

-- The first ones above the movements. Three or more leave room for one and a way to the others.
function Dues.preview(ui, view, state, x, y, w)
    local list = Dues.list(view.inbox)
    for i = 1, #list > 2 and 1 or #list do
        row(ui, state, list[i], x, y, w)
        y = y + Dues.height
    end
    if #list <= 2 then return y end
    Widgets.quiet(ui, "@dues", ("Alle %d offenen ansehen"):format(#list), x, y, w, 36)
    return y + 44
end

function Dues.draw(ui, view, hud, state)
    local list = Dues.list(view.inbox)
    if #list == 0 then return Widgets.empty(ui, "Alles bezahlt", "Hier stehen offene Rechnungen und Bußgelder.", 170) end
    local x, w = Widgets.column(ui)
    if state.note then ui:text(state.note, x + 3, 109, 15, ui.theme.warn, w - 6, nil, "bold") end
    Widgets.list(ui, hud, list, state.note and 124 or 97, ui.h - 40, Dues.height, function(due, x, y, w) row(ui, state, due, x, y, w) end)
end

-- One bill with everything that it says, paid by card from anywhere or in cash at the business.
function Dues.detail(ui, view, state, money)
    local due
    for _, other in ipairs(Dues.list(view.inbox)) do if other.id == state.due then due = other end end
    if not due then return Widgets.empty(ui, "Nicht mehr offen", "Diese Rechnung ist erledigt.", 170) end
    local x, w = Widgets.column(ui, 420)
    ui:text("Rechnung von " .. due.title, x, 118, 20, ui.theme.ink, w, nil, "bold")
    local y = Parts.wrapped(ui, due.purpose, x, 140, w, 17) + 14
    ui:text(Money.format(due.cents), x, y + 14, 32, ui.theme.ink, w, nil, "bold")
    y = y + 46
    for _, way in ipairs({{"bank", "Vom Konto bezahlen"}, {"cash", "Bar bezahlen"}}) do
        local source, label = unpack(way)
        local enough = money and money[source] >= due.cents
        ui:button(enough and "@settle " .. due.id .. " " .. source or "@idle", state.waiting and "Wird bezahlt ..." or label, x, y, w, 44,
            not enough and ui.theme.quiet or nil, not enough and ui.theme.soft or nil)
        y = y + 52
    end
    Parts.wrapped(ui, state.note or "Bar geht es an der Kasse des Betriebs oder direkt bei den Leuten im Dienst.", x, y, w, 15,
        state.note and ui.theme.warn)
end

return Dues
