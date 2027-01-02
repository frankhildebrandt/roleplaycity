-- Parts that the pages of the files share. A page draws inside an area with x, y, w and h, beside the sections.
local Kinds = require("games.linden.records.kinds")
local Offences = require("games.linden.records.offences")
local Money = require("games.linden.economy.money")
local Text = require("games.linden.social.text")
local Field = require("games.linden.devices.field")
local Icons = require("games.linden.devices.icons")
local Widgets = require("games.linden.devices.widgets")
local Parts = {step = 36}

function Parts.empty(ui, a, title, note)
    ui:text(title, a.x + a.w / 2, a.y + 90, 19, ui.theme.ink, a.w - 20, "center", "bold")
    ui:text(note, a.x + a.w / 2, a.y + 118, 16, ui.theme.soft, a.w - 20, "center")
end

function Parts.loading(ui, a)
    Parts.empty(ui, a, "Einen Moment", "Die Akte wird geladen.")
end

function Parts.title(ui, text, x, y, w)
    ui:text(text, x, y, 15, ui.theme.soft, w, nil, "bold")
end

-- A field that takes the keyboard after a tap.
function Parts.field(ui, c, id, field, x, y, w, rows, hint)
    local bottom = Field.draw(ui, field, x, y, w, rows, hint, c.page.focus == field and c.time or nil)
    ui:area("@" .. id, x, y, w, bottom - y)
    return bottom
end

-- Small labels in rows. With an id they can be tapped.
function Parts.chips(ui, list, x, y, w)
    local left = x
    for _, chip in ipairs(list) do
        local width = math.min(w, ui.fonts.bold:width(chip.label, 15, 0) + 22)
        if left > x and left + width > x + w then left, y = x, y + 34 end
        local hot = chip.id and ui:area("@" .. chip.id, left, y, width, 28)
        overlay.rect(left, y, width, 28, 9, chip.color or chip.on and ui.theme.primary or hot and ui.theme.hover or ui.theme.quiet)
        ui:text(chip.label, left + width / 2, y + 14, 15, (chip.color or chip.on) and 0xffffff or ui.theme.ink, width - 14, "center", "bold")
        left = left + width + 6
    end
    return #list > 0 and y + 36 or y
end

-- Keep only what can be seen of the areas that were added since.
local function trim(ui, first, a)
    for i = #ui.areas, first + 1, -1 do
        local box = ui.areas[i]
        local top, bottom = math.max(a.y, box.y), math.min(a.y + a.h, box.y + box.h)
        if bottom <= top then table.remove(ui.areas, i) else box.y, box.h = top, bottom - top end
    end
end

-- Content that may be higher than its area. `draw` gets the first line and returns the last one.
function Parts.scroll(ui, a, c, draw)
    local hud, page = c.hud, c.page
    local most = math.max(0, math.ceil(((page.height or 0) - a.h) / Parts.step))
    hud.scroll = math.max(0, math.min(hud.scroll, most))
    local top, first = a.y - hud.scroll * Parts.step, #ui.areas
    ui:clip(a.x - 2, a.y, a.w + 12, a.h)
    page.height = draw(top) - top
    overlay.unclip()
    trim(ui, first, a)
    if most == 0 then return end
    local length = math.max(30, a.h * a.h / page.height)
    overlay.rect(a.x + a.w + 5, a.y + (a.h - length) * hud.scroll / most, 4, length, 2, ui.theme.quiet)
end

-- Tell that a search found more than fits on the tablet.
function Parts.more(ui, a, data)
    if data.total <= #data.rows then return end
    ui:text(data.total .. " Treffer. Grenze die Suche ein.", a.x + a.w, ui.h - 30, 14, ui.theme.soft, a.w / 3, "right")
end

function Parts.wrapped(ui, text, x, y, w, size, color)
    for _, line in ipairs(Text.wrap(text, ui.fonts.body, size, w)) do
        ui:text(line, x, y + size * 0.65, size, color or ui.theme.ink)
        y = y + size * 1.3
    end
    return y
end

-- A button for something that cannot be undone. The first tap only asks.
function Parts.confirm(ui, c, id, label, x, y, w, h)
    local sure = c.page.sure == id
    ui:button("@" .. id, sure and "Sicher?" or label, x, y, w, h, sure and ui.theme.danger or ui.theme.quiet,
        not sure and ui.theme.warn or nil)
end

-- The state of a record as a label, if its kind has one.
function Parts.state(record, id)
    local states = Kinds[record.kind].states
    if not states then return end
    local color = record.state == 1 and (record.kind == "warrant" and 0xb0433a or 0x8a5a1c) or 0x55705f
    return {label = states[record.state], color = color, id = id}
end

function Parts.record(ui, record, x, y, w)
    local kind, state = Kinds[record.kind], Parts.state(record)
    Widgets.row(ui, "@read " .. record.id, x, y, w, 58)
    Icons.draw(kind.icon, x + 22, y + 28, 24, ui.theme.accent)
    local room = w - 56 - (state and 116 or 10)
    ui:text(record.title, x + 46, y + 19, 17, ui.theme.ink, room, nil, "bold")
    local about = {Kinds.forms[record.form].name, record.author, Widgets.age(record.changed)}
    if record.subject ~= "" then table.insert(about, 2, record.subject) end
    ui:text(table.concat(about, "  ·  "), x + 46, y + 40, 14, ui.theme.soft, room)
    if state then Parts.chips(ui, {state}, x + w - 8 - ui.fonts.bold:width(state.label, 15, 0) - 22, y + 15, 130) end
    if record.private then Icons.draw("lock", x + 34, y + 40, 12, ui.theme.danger) end
end

-- The time in custody that is left, counting down.
function Parts.left(ticket)
    local seconds = math.max(0, math.ceil(ticket.ends - clock.now()))
    return seconds > 0 and ("%d:%02d min"):format(math.floor(seconds / 60), seconds % 60)
end

function Parts.sum(cents, minutes)
    local parts = {cents > 0 and Money.format(cents) or "Ohne Bußgeld"}
    if minutes > 0 then parts[2] = minutes .. " min Haft" end
    return table.concat(parts, "  ·  ")
end

function Parts.ticket(ui, c, ticket, x, y, w)
    Widgets.row(ui, nil, x, y, w, 58)
    Icons.draw("coin", x + 22, y + 28, 24, ui.theme.accent)
    local free = c:may("void") or c.unit and ticket.officer == c.unit.name
    local room = w - 56 - (free and not ticket.paid and 130 or 10)
    ui:text(Offences.describe(ticket.offences), x + 46, y + 19, 17, ui.theme.ink, room, nil, "bold")
    local left = Parts.left(ticket)
    local about = {Parts.sum(ticket.cents, ticket.minutes), ticket.officer, Widgets.age(ticket.at)}
    if ticket.cents > 0 then table.insert(about, 2, ticket.paid and "bezahlt" or "offen") end
    if left then table.insert(about, 2, "noch " .. left) end
    ui:text(table.concat(about, "  ·  "), x + 46, y + 40, 14, ui.theme.soft, room)
    if free and (not ticket.paid or ticket.cents == 0) then
        Parts.confirm(ui, c, "void " .. ticket.id, "Zurücknehmen", x + w - 126, y + 13, 118, 32)
    end
end

return Parts
