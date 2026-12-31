local wallpaper = require("games.linden.devices.wallpaper")
local Night = require("games.linden.devices.theme").night
local Icons = require("games.linden.devices.icons")
local Apps = require("games.linden.devices.apps")
local Text = require("games.linden.social.text")
local Home = {}

local days = {"Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag"}
local months = {"Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August",
                "September", "Oktober", "November", "Dezember"}

-- Sizes of the icons and the space each one takes. The dock keeps its place on every page.
local function layout(ui)
    if ui.phone then return {size = 50, step = 76, row = 84, columns = 4, dock = ui.h - 106, label = 14} end
    return {size = 64, step = 108, row = 118, columns = 6, dock = ui.h - 116, label = 17}
end

local function rows(ui, l)
    return math.max(1, math.floor((l.dock - l.size / 2 - 16 - 52) / l.row))
end

local function icon(ui, l, name, inbox, x, y)
    local app, id = Apps.screens[name], name
    if type(name) == "table" then app, id = {icon = "pin", label = name.app, color = 0x985032}, "package " .. name.id end
    local size = l.size
    local hot = ui:area(id, x - l.step / 2, y - size / 2 - 7, l.step, size + 38)
    overlay.rect(x - size / 2 - 1, y - size / 2 - 1, size + 2, size + 2, size * 0.29, 0x40ffffff)
    overlay.rect(x - size / 2, y - size / 2, size, size, size * 0.28, app.color)
    if hot then overlay.rect(x - size / 2, y - size / 2, size, size, size * 0.28, 0x30ffffff) end
    Icons.draw(app.icon or name, x, y, size * 0.60, app.ink or 0xffffff)
    ui:text(app.label or app.title, x, y + size / 2 + 17, l.label, 0xffffff, l.step - 3, "center")
    if app.badge then Icons.badge(ui, app.badge(inbox), x + size / 2, y - size / 2) end
end

local function row(ui, l, list, first, count, inbox, y)
    for i = 1, count do icon(ui, l, list[first + i - 1], inbox, ui.w / 2 + (i - (count + 1) / 2) * l.step, y) end
end

local function dots(ui, page, count)
    for i = 1, count do
        local x, y = ui.w / 2 + (i - (count + 1) / 2) * 28, ui.h - 37
        local hot = ui:area("page " .. i, x - 14, y - 12, 28, 24)
        overlay.circle(x, y, i == page and 5 or 3.5, (i == page or hot) and 0xffffff or 0x9a9cb8)
    end
end

-- The apps of a device that this player may use now, followed by those of the installed packages.
local function installed(device, view)
    local list, packs = {}, view.packages
    for _, name in ipairs(Apps[device]) do
        if Apps.available(name, view) then list[#list + 1] = name end
    end
    for _, spec in ipairs(packs and next(packs.active.apps) and packs.active.list or {}) do
        if spec.app then list[#list + 1] = spec end
    end
    return list
end

local function grid(ui, l, list, first, last, inbox)
    local width, top = l.columns * l.step + 14, 46
    local used = math.ceil((last - first + 1) / l.columns)
    overlay.rect((ui.w - width) / 2, top, width, used * l.row + 12, 22, 0x8c0e1224)
    for i = first, last do
        local index = i - first
        local x = ui.w / 2 + (index % l.columns - (l.columns - 1) / 2) * l.step
        icon(ui, l, list[i], inbox, x, top + 16 + l.size / 2 + math.floor(index / l.columns) * l.row)
    end
end

local function time(ui, view)
    local now = view.stamp and os.date("!*t", math.floor(view.stamp)) or os.date("*t")
    local date = ("%s, %d. %s"):format(days[now.wday], now.day, months[now.month])
    local x, y = ui.phone and ui.w/2 or 46, ui.h * 0.22
    local align = ui.phone and "center" or nil
    ui:area("notices", ui.phone and 20 or 40, y - 58, 270, 106)
    ui:text(date, x, y-44, ui.phone and 17 or 22, 0xf2eee6, ui.w-50, align, "bold")
    ui:text(ui.time, x, y+5, ui.phone and 75 or 91, 0xffffff, ui.w-50, align, "bold")
end

-- The latest events lie on the lock screen until somebody opens their list.
local function notices(ui, inbox, bottom)
    local x, w = ui.phone and 18 or 40, ui.phone and ui.w - 36 or 330
    local count = math.min(2, inbox.fresh, #inbox.notices)
    local y = ui.phone and bottom - count * 48 or ui.h * 0.22 + 66
    for i = 1, count do
        local notice = inbox.notices[i]
        local hot = ui:area("notices", x, y, w, 43)
        overlay.rect(x, y, w, 43, 13, hot and Night.hot or Night.pill)
        ui:text(Text.short(notice.title, 30), x + 13, y + 14, 15, 0xffffff, w - 70, nil, "bold")
        ui:text(notice.time, x + w - 12, y + 14, 13, Night.soft, 50, "right")
        ui:text(Text.short(notice.detail, 40), x + 13, y + 31, 14, Night.soft, w - 24)
        y = y + 48
    end
end

local function pill(ui, view)
    local inbox = view.inbox
    local label = view.location .. "   ·   " .. (inbox.number or "Lindenholm")
    if inbox.call then label = inbox.call.contact.name .. "   ·   Zum Anruf" end
    local width = math.min(ui.fonts.bold:width(label, 17, 0) + 32, ui.w-30)
    local top = (ui.h * 0.57 + ui.h - 154)/2-18
    overlay.rect((ui.w-width)/2, top, width, 36, 18, inbox.call and 0x2b6e52 or Night.pill)
    ui:text(label, ui.w/2, top+18, 17, 0xf6f8f6, width-18, "center", "bold")
    ui:area(inbox.call and "call" or "contacts", (ui.w-width)/2, top, width, 36)
    return top
end

function Home.draw(ui, view, hud)
    wallpaper.draw(ui, hud.memory:get("wall"))
    local inbox, l = view.inbox, layout(ui)
    local list, dock = installed(hud.device, view), Apps.dock[hud.device]
    local capacity = l.columns * rows(ui, l)
    hud.pages = 1 + math.ceil(math.max(0, #list - dock) / capacity)
    hud.page = math.max(1, math.min(hud.page or 1, hud.pages))
    if hud.page == 1 then
        time(ui, view)
        notices(ui, inbox, pill(ui, view) - 8)
    else
        local first = dock + (hud.page - 2) * capacity + 1
        grid(ui, l, list, first, math.min(#list, first + capacity - 1), inbox)
    end
    row(ui, l, list, 1, math.min(dock, #list), inbox, l.dock)
    dots(ui, hud.page, hud.pages)
end

return Home
