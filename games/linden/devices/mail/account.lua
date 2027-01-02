-- The own address and everybody whose mail does not come through.
local Address = require("games.linden.social.mail.address")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Account = {}

function Account.draw(ui, top, c)
    local x, w = Widgets.column(ui)
    overlay.rect(x, top, w, 82, 16, ui.theme.panel)
    ui:text("Deine Adresse", x + 14, top + 22, 15, ui.theme.soft, w - 28, nil, "bold")
    ui:text(c.store.address .. Address.domain, x + 14, top + 50, 20, ui.theme.ink, w - 28, nil, "bold")
    ui:text("Blockierte Adressen", x + 3, top + 108, 16, ui.theme.soft, w, nil, "bold")
    local list = Stack.fetch(c, "blocks")
    if not list then return end
    if #list == 0 then return ui:text("Niemand", x + 3, top + 138, 16, ui.theme.soft, w) end
    Widgets.list(ui, c.hud, list, top + 124, ui.h - 40, 50, function(address, left, y, width)
        Widgets.row(ui, "@allow " .. address, left, y, width, 50)
        ui:text(address, left + 8, y + 25, 17, ui.theme.ink, width - 110)
        ui:text("Aufheben", left + width - 8, y + 25, 16, ui.theme.accent, 90, "right", "bold")
    end)
end

function Account.press(verb, value, c)
    if verb == "allow" then c.hud:send("mail block 0 " .. value) end
end

return Account
