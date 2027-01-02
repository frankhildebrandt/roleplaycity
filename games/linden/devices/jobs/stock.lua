-- The store of a business: how many pieces are there, what they cost and bring, and orders in steps of 1, 10 or 100.
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Shops = require("games.linden.business.shops")
local icon = require("games.linden.economy.ui.icons")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Stock = {}

local function steps(ui, page, x, y)
    for i, step in ipairs({1, 10, 100}) do
        Parts.chips(ui, {{id = "step " .. step, label = tostring(step), on = (page.step or 1) == step}}, x + (i - 1) * 50, y, 46)
    end
end

local function good(ui, c, free)
    local step = c.page.step or 1
    return function(row, x, y, w)
        local id, count = row[1], tonumber(row[2])
        local cost = Shops.wholesale(id)
        Widgets.row(ui, nil, x, y, w, 52)
        icon(id, x + 26, y + 25, 38)
        ui:text(Goods[id].name, x + 56, y + 18, 17, ui.theme.ink, w - 400, nil, "bold")
        ui:text(("Einkauf %s  ·  Verkauf %s"):format(Money.format(cost), Money.format(Goods[id].price)), x + 56, y + 38, 14,
            ui.theme.soft, w - 400)
        ui:text(count .. " Stück", x + w - (free and 244 or 10), y + 26, 18, count > 0 and ui.theme.ink or ui.theme.warn, 100, "right", "bold")
        if not free then return end
        local back = math.min(step, count)
        if back > 0 then Widgets.quiet(ui, ("@order %s -%d"):format(id, back), "- " .. back, x + w - 226, y + 9, 66, 33) end
        ui:button(("@order %s %d"):format(id, step), "+ " .. Money.format(step * cost), x + w - 152, y + 9, 148, 33)
    end
end

function Stock.draw(ui, a, c)
    local answer = Stack.fetch(c, "stock " .. c.page.job)
    if not answer then return Rows.loading(ui, a) end
    local free = Rows.may(c, c.page.job, "stock")
    local body = Rows.head(ui, a, "Lager", "Zurückgegebene Ware erstattet der Großhandel zum selben Preis.")
    if #answer.rows == 0 then return Parts.empty(ui, body, "Noch kein Laden", "Die Serverleitung übergibt dem Betrieb einen Laden.") end
    if free then steps(ui, c.page, a.x + a.w - 148, a.y + 4) end
    Widgets.list(ui, c.hud, answer.rows, body.y + 4, a.y + a.h, 52, good(ui, c, free), a.x, a.w)
end

function Stock.press(verb, value, c)
    if verb == "step" then c.page.step = tonumber(value)
    elseif verb == "order" then c.hud:send(("jobs order %d %s"):format(c.page.job, value)) end
end

return Stock
