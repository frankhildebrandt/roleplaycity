-- Parts that several apps draw in the same way.
local Widgets = {}

-- The column that holds an app: the whole phone, or the middle of the tablet.
function Widgets.column(ui, most)
    local w = math.min(ui.w - 30, most or 574)
    return (ui.w - w) / 2, w
end

function Widgets.empty(ui, title, note, y)
    ui:text(title, ui.w / 2, y, 19, ui.theme.ink, ui.w - 40, "center", "bold")
    ui:text(note, ui.w / 2, y + 28, 16, ui.theme.soft, ui.w - 40, "center")
end

-- How long ago something happened.
function Widgets.age(at)
    local minutes = math.max(0, math.floor((clock.now() - at) / 60))
    if minutes < 1 then return "gerade eben" end
    if minutes < 60 then return "vor " .. minutes .. " min" end
    if minutes < 24 * 60 then return "vor " .. math.floor(minutes / 60) .. " h" end
    return "vor " .. math.floor(minutes / 1440) .. " T"
end

-- A scrolling list of rows with the same height. The wheel moves it by whole rows. Without x and w it fills the column.
function Widgets.list(ui, hud, items, top, bottom, height, draw, x, w)
    if not x then x, w = Widgets.column(ui) end
    local n = math.max(1, math.floor((bottom - top) / height))
    hud.scroll = math.max(0, math.min(hud.scroll, #items - n))
    for i = 1, math.min(n, #items) do draw(items[hud.scroll + i], x, top + (i - 1) * height, w) end
    if #items > n then
        ui:text(("%d - %d / %d"):format(hud.scroll + 1, hud.scroll + n, #items), x + w / 2, ui.h - 30, 14,
            ui.theme.soft, w, "center")
    end
end

-- The background and the dividing line of a row that can be tapped.
function Widgets.row(ui, id, x, y, w, h)
    if id and ui:area(id, x, y, w, h) then overlay.rect(x, y, w, h, 12, ui.theme.hover) end
    overlay.rect(x + 8, y + h - 1, w - 16, 1, 0, ui.theme.stroke)
end

function Widgets.tabs(ui, names, active, y)
    local x, w = Widgets.column(ui)
    local width = w / #names
    overlay.rect(x, y, w, 36, 12, ui.theme.field)
    for i, name in ipairs(names) do
        local left = x + (i - 1) * width
        local hot = ui:area("@tab " .. i, left, y, width, 36)
        if i == active then overlay.rect(left + 3, y + 3, width - 6, 30, 10, ui.theme.primary)
        elseif hot then overlay.rect(left + 3, y + 3, width - 6, 30, 10, ui.theme.quiet) end
        ui:text(name, left + width / 2, y + 18, 16, i == active and 0xffffff or ui.theme.ink, width - 10, "center", "bold")
    end
    return y + 48
end

function Widgets.quiet(ui, id, label, x, y, w, h)
    ui:button(id, label, x, y, w, h, ui.theme.quiet, ui.theme.ink)
end

-- A setting with its present value. A tap changes it.
function Widgets.setting(ui, id, name, value, y, icon)
    local x, w = Widgets.column(ui, 506)
    Widgets.row(ui, id, x, y, w, 64)
    ui:text(name, x + 8, y + 20, 18, ui.theme.ink, w - 60, nil, "bold")
    ui:text(value, x + 8, y + 43, 16, ui.theme.soft, w - 60)
    if icon then require("games.linden.devices.icons").draw(icon, x + w - 22, y + 32, 25, ui.theme.accent) end
end

return Widgets
