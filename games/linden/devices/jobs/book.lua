-- The cash book of a business: every booking with its name, time and purpose, the latest first.
local Business = require("games.linden.business.inbox")
local Money = require("games.linden.economy.money")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Book = {}

local function entry(ui, c)
    return function(row, x, y, w)
        local _, at, cents, balance, name, purpose = unpack(row)
        cents = tonumber(cents)
        Widgets.row(ui, nil, x, y, w, 52)
        ui:text(purpose, x + 10, y + 18, 16, ui.theme.ink, w - 200, nil, "bold")
        ui:text(("%s  ·  %s Uhr"):format(Business.name(c.view.inbox, name), os.date("%d.%m.%Y, %H:%M", tonumber(at))), x + 10, y + 38, 14,
            ui.theme.soft, w - 200)
        if cents ~= 0 then
            ui:text((cents > 0 and "+ " or "- ") .. Money.format(math.abs(cents)), x + w - 10, y + 18, 17,
                cents > 0 and ui.theme.accent or ui.theme.ink, 180, "right", "bold")
        end
        ui:text(Money.format(tonumber(balance)), x + w - 10, y + 38, 14, ui.theme.soft, 180, "right")
    end
end

function Book.draw(ui, a, c)
    local page = c.page
    local answer = Stack.fetch(c, ("book %d %d"):format(page.job, page.before or 999999999))
    if not answer then return Rows.loading(ui, a) end
    if #answer.rows == 0 then return Parts.empty(ui, a, "Noch nichts gebucht", "Hier steht später jede Buchung.") end
    local more = answer.head[2] == "1"
    Widgets.list(ui, c.hud, answer.rows, a.y, a.y + a.h - Rows.foot(ui, a, page, answer, more), 52, entry(ui, c), a.x, a.w)
end

Book.press = Rows.turn
return Book
