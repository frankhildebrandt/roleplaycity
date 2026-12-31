-- The catalogue of offences. Together with a person it becomes a ticket.
local Offences = require("games.linden.records.offences")
local Money = require("games.linden.economy.money")
local Widgets = require("games.linden.devices.widgets")
local Parts = require("games.linden.devices.files.parts")
local Ticket = {}

local function catalogue(ui, c, x, y, w)
    local counts = c.page.counts
    for _, group in ipairs(Offences.groups) do
        Parts.title(ui, group.name, x + 4, y + 12, w)
        y = y + 26
        for _, offence in ipairs(group.list) do
            local count = counts[offence.id]
            if count then overlay.rect(x, y, w, 35, 9, ui.theme.panel) end
            Widgets.row(ui, "@more " .. offence.id, x, y, w, 36)
            ui:text((count and count > 1 and count .. "x " or "") .. offence.name, x + 10, y + 18, 16, ui.theme.ink, w - 220, nil, count and "bold")
            ui:text(offence.minutes > 0 and offence.minutes .. " min" or "", x + w - 142, y + 18, 15, ui.theme.soft, 60, "right")
            ui:text(offence.cents > 0 and Money.format(offence.cents) or "ohne", x + w - 44, y + 18, 15, ui.theme.ink, 92, "right")
            if count then ui:button("@less " .. offence.id, "-", x + w - 36, y + 4, 28, 28, ui.theme.quiet, ui.theme.ink) end
            y = y + 36
        end
    end
    return y
end

local function summary(ui, a, c, x, w)
    local page, y = c.page, a.y
    local cents, minutes = Offences.total(page.counts, page.discount)
    Widgets.quiet(ui, "@who", page.person and page.person.name or "Person wählen", x, y, w, 40)
    Parts.title(ui, "Nachlass in Prozent", x, y + 62, w)
    local chips = {}
    for i, percent in ipairs(Offences.discounts) do
        chips[i] = {label = tostring(percent), id = "discount " .. percent, on = page.discount == percent}
    end
    y = Parts.chips(ui, chips, x, y + 76, w) + 6
    ui:text(Money.format(cents), x, y + 20, 27, ui.theme.ink, w, nil, "bold")
    ui:text(minutes > 0 and minutes .. " Minuten Haft" or "Keine Haft", x, y + 48, 16, ui.theme.soft, w)
    local ready = page.person and next(page.counts) and c:may("ticket")
    local issue = not c:may("ticket") and "Ab " .. require("games.linden.duty.ranks")[2] or "Ausstellen"
    ui:button("@issue", issue, x, y + 70, w, 44, not ready and ui.theme.quiet or nil, not ready and ui.theme.soft or nil)
    ui:text("Die Rechnung geht an Langford Pay.", x, y + 130, 14, ui.theme.soft, w)
end

function Ticket.draw(ui, a, c)
    local page = c.page
    page.counts, page.discount = page.counts or {}, page.discount or 0
    local side = 216
    Parts.scroll(ui, {x = a.x, y = a.y, w = a.w - side - 26, h = a.h}, c, function(y)
        return catalogue(ui, c, a.x, y, a.w - side - 26)
    end)
    summary(ui, a, c, a.x + a.w - side, side)
end

function Ticket.press(verb, value, c)
    local page = c.page
    local count = page.counts and page.counts[value] or 0
    if verb == "more" and Offences.byID[value] then page.counts[value] = math.min(Offences.most, count + 1)
    elseif verb == "less" then page.counts[value] = count > 1 and count - 1 or nil
    elseif verb == "discount" then page.discount = tonumber(value)
    elseif verb == "who" then
        c:go({name = "people", pick = function(person) page.person = {number = person.number, name = person.name} end})
    elseif verb == "issue" and page.person and next(page.counts) then
        c:send(("ticket %s %d %s"):format(page.person.number, page.discount, Offences.write(page.counts)))
    end
end

return Ticket
