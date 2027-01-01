-- The order to tow one car: the reason, which sets the fee, and whether the police keeps the car.
local Impound = require("games.linden.ownership.impound")
local Money = require("games.linden.economy.money")
local Parts = require("games.linden.devices.files.parts")
local Widgets = require("games.linden.devices.widgets")
local Tow = {}

local function choice(ui, id, name, value, on, x, y, w)
    Widgets.row(ui, id, x, y, w, 42)
    overlay.circle(x + 18, y + 21, 9, ui.theme.stroke)
    overlay.circle(x + 18, y + 21, 7, on and ui.theme.primary or ui.theme.panel)
    ui:text(name, x + 38, y + 21, 17, ui.theme.ink, w - 160, nil, on and "bold")
    ui:text(value, x + w - 10, y + 21, 16, ui.theme.soft, 110, "right")
end

function Tow.draw(ui, a, c)
    local page, y = c.page, a.y
    ui:text(page.plate .. " abschleppen", a.x + 4, y + 14, 22, ui.theme.ink, a.w, nil, "bold")
    y = y + 40
    for _, reason in ipairs(Impound.reasons) do
        choice(ui, "@reason " .. reason.id, reason.name, Money.format(reason.fee), page.reason == reason.id, a.x, y, a.w)
        y = y + 42
    end
    choice(ui, "@lock", "Bis zur Freigabe sperren", "", page.locked, a.x, y + 12, a.w)
    ui:button("@order", "Hookline beauftragen", a.x, y + 70, a.w, 44, not page.reason and ui.theme.quiet or nil,
        not page.reason and ui.theme.soft or nil)
end

function Tow.press(verb, value, c)
    local page = c.page
    if verb == "reason" then page.reason = value
    elseif verb == "lock" then page.locked = not page.locked
    elseif verb == "order" and page.reason then
        c:send(("tow %s %d %s"):format(page.reason, page.locked and 1 or 0, page.plate))
    end
end

return Tow
