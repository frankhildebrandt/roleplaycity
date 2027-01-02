-- The open bills of a business, the latest first.
local Business = require("games.linden.business.inbox")
local Money = require("games.linden.economy.money")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Bills = {confirm = {revoke = true}}

-- Bills disappear, so a page of older ones can run empty. Then it goes back to the newest.
function Bills.draw(ui, a, c)
    local page, free = c.page, Rows.may(c, c.page.job, "bill")
    local answer = Stack.fetch(c, ("bills %d %d"):format(page.job, page.before or 999999999))
    if answer and page.before and #answer.rows == 0 then page.before, answer = nil, nil end
    if not answer then return Rows.loading(ui, a) end
    local body = Rows.head(ui, a, "Offene Rechnungen", "Die Kundschaft zahlt in Langford Pay, vom Konto oder bar an der Kasse.")
    if free then ui:button("@new", "Neue Rechnung", a.x + a.w - 170, a.y, 170, 38) end
    if #answer.rows == 0 then return Parts.empty(ui, body, "Nichts offen", "Bezahlte Rechnungen stehen im Kassenbuch.") end
    local foot = Rows.foot(ui, a, page, answer, answer.head[2] == "1")
    Widgets.list(ui, c.hud, answer.rows, body.y + 4, a.y + a.h - foot, 54, function(row, x, y, w)
        local id, cents, customer, by, purpose = unpack(row)
        local room = free and 150 or 10
        Widgets.row(ui, nil, x, y, w, 54)
        ui:text(Business.name(c.view.inbox, customer), x + 10, y + 18, 17, ui.theme.ink, w * 0.45, nil, "bold")
        ui:text(Money.format(tonumber(cents)), x + w - room, y + 18, 17, ui.theme.accent, 180, "right", "bold")
        ui:text(("Nr. %s  ·  %s  ·  Von %s"):format(id, purpose, Business.name(c.view.inbox, by)), x + 10, y + 39, 14,
            ui.theme.soft, w - room - 10)
        if free then Parts.confirm(ui, c, "revoke " .. id, "Zurücknehmen", x + w - 132, y + 10, 128, 33) end
    end, a.x, a.w)
end

function Bills.press(verb, value, c)
    if verb == "new" then Stack.go(c, {name = "money", job = c.page.job, right = "bill", verb = "bill"})
    elseif verb == "revoke" then c.hud:send(("jobs revoke %d %s"):format(c.page.job, value))
    else Rows.turn(verb, value, c) end
end

return Bills
