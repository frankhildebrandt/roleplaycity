local wallpaper = require("games.linden.devices.wallpaper")
local Icons = require("games.linden.devices.icons")
local Apps = require("games.linden.devices.apps")
local Home = {}

local days = {"Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag"}
local months = {"Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August",
                "September", "Oktober", "November", "Dezember"}

local function pages(ui, hud, count)
    if count <= 1 then return end
    for i = 1, count do
        local x, y = ui.w / 2 + (i - (count + 1)/2) * 28, ui.h - 37
        local hot = ui:area("page " .. i, x - 14, y - 12, 28, 24)
        overlay.circle(x, y, i == hud.page and 5 or 3.5, (i == hud.page or hot) and 0xffffff or 0x85b2bb)
    end
end

local function row(ui, inbox, list, first, n, middle)
    local size, step = ui.phone and 50 or 64, ui.phone and 76 or 108
    for index = 1, n do
        local name = list[first + index]
        local app = Apps.screens[name]
        local x = ui.w/2 + (index - (n + 1)/2) * step
        local hot = ui:area(name, x - step/2, middle - size/2 - 7, step, size + 38)
        overlay.rect(x-size/2, middle-size/2, size, size, size*0.28, app.color)
        if hot then overlay.rect(x-size/2, middle-size/2, size, size, size*0.28, 0x30ffffff) end
        Icons.draw(app.icon or name, x, middle, size*0.60, 0xffffff)
        ui:text(app.label or app.title, x, middle + size/2 + 17, ui.phone and 14 or 17, 0xffffff, step - 3, "center")
        if name == "messages" then Icons.badge(ui, inbox:unread(), x + size/2, middle - size/2) end
        if name == "contacts" and inbox.invite then Icons.badge(ui, 1, x + size/2, middle - size/2) end
    end
end

-- Balance two rows before paginating optional Lua apps.
local function apps(ui, inbox, hud)
    local list = Apps[hud.device]
    local capacity, gap = ui.phone and 8 or 12, ui.phone and 96 or 110
    local count = math.ceil(#list / capacity)
    hud.page = math.max(1, math.min(hud.page, count))
    local first = (hud.page - 1) * capacity
    local n, middle = math.min(capacity, #list-first), ui.h - (ui.phone and 106 or 116)
    local upper = n > capacity/2 and math.ceil(n/2) or 0
    if upper > 0 then row(ui, inbox, list, first, upper, middle-gap) end
    row(ui, inbox, list, first+upper, n-upper, middle)
    pages(ui, hud, count)
    return middle - (upper > 0 and gap or 0)
end

function Home.draw(ui, view, hud)
    wallpaper(ui)
    local now = view.stamp and os.date("!*t", math.floor(view.stamp)) or os.date("*t")
    local date = ("%s, %d. %s"):format(days[now.wday], now.day, months[now.month])
    local x, y = ui.phone and ui.w/2 or 46, ui.h * 0.22
    local align = ui.phone and "center" or nil
    ui:text(date, x, y-44, ui.phone and 17 or 22, 0xf2eee6, ui.w-50, align, "bold")
    ui:text(ui.time, x, y+5, ui.phone and 75 or 91, 0xffffff, ui.w-50, align, "bold")
    local inbox = view.inbox
    local firstRow = apps(ui, inbox, hud)
    local label = view.location .. "   ·   " .. (inbox.number or "Lindenholm")
    if inbox.call then label = inbox.call.contact.name .. "   ·   Zum Anruf" end
    local width = math.min(ui.fonts.bold:width(label, 17, 0) + 32, ui.w-30)
    local top = (y + firstRow)/2 - 13
    overlay.rect((ui.w-width)/2, top, width, 36, 18, inbox.call and 0x16785e or 0xc4081e2c)
    ui:text(label, ui.w/2, top+18, 17, 0xf6f8f6, width-18, "center", "bold")
    ui:area(inbox.call and "call" or "contacts", (ui.w-width)/2, top, width, 36)
end

return Home
