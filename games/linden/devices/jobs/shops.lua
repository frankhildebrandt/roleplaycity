-- Which shops a business runs. Only the server team hands them over.
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Shops = {confirm = {shop = true}}

function Shops.draw(ui, a, c)
    local answer = Stack.fetch(c, "shops " .. c.page.job)
    if not answer then return Rows.loading(ui, a) end
    local body = Rows.head(ui, a, "Läden", "Ein übergebener Laden verkauft nur Ware aus dem Lager und nur, solange jemand im Dienst ist.")
    Widgets.list(ui, c.hud, answer.rows, body.y + 4, a.y + a.h, 48, function(row, x, y, w)
        local id, owner, name, firm = unpack(row)
        local own = tonumber(owner) == c.page.job
        Widgets.row(ui, nil, x, y, w, 48)
        ui:text(name, x + 10, y + 23, 17, ui.theme.ink, w * 0.5, nil, "bold")
        if own or owner == "0" then
            Parts.confirm(ui, c, ("shop %s %d"):format(id, own and 0 or 1), own and "Zurücknehmen" or "Übergeben", x + w - 144, y + 7, 140, 33)
        else ui:text(firm, x + w - 10, y + 23, 16, ui.theme.soft, w * 0.4, "right") end
    end, a.x, a.w)
end

function Shops.press(verb, value, c)
    if verb == "shop" then c.hud:send(("jobs shop %d %s"):format(c.page.job, value)) end
end

return Shops
