local Panel = require("games.linden.ui.panel")
local Goods = require("games.linden.economy.goods")
local Grid = require("games.linden.economy.ui.grid")
local Items = require("games.linden.economy.ui.items")
local Menu = require("games.linden.economy.ui.menu")
local Pointer = require("games.linden.economy.ui.pointer")
local Shop = require("games.linden.economy.ui.shop")
local Text = require("games.linden.social.text")
local summary = require("games.linden.economy.ui.summary")
local icon = require("games.linden.economy.ui.icons")
local mint, paper, soft, amber = 0x98e7c9, 0xfff9ee, 0xb5cdd0, 0xffc288
local label = Panel.label

local function header(ui, l, fonts)
    overlay.clear(0x0d2028)
    overlay.glow(l.w*.17, l.h*.08, l.w*.82, l.h*.87, 0x48217772)
    overlay.glow(l.w*.94, l.h*.94, l.w*.52, l.h*.71, 0x30245061)
    Panel.button(fonts.bold, l.switch, "P   Kleidung", false, l.small)
    Panel.button(fonts.bold, l.close, "Tab   Schließen", false, l.small)
    for i, area in ipairs(l.tabs) do
        local selected, hot = i == ui.tab, Panel.hit(area, input.position())
        if hot then overlay.rect(area.x, area.y, area.w, area.h, 6, 0x28484f) end
        label(fonts.bold, ui.tabs[i], area.cx, area.cy-1, l.small and 14 or 18,
            selected and mint or hot and paper or soft, area.w-8, "center")
        overlay.rect(area.x, area.y+area.h-2, area.w, 2, 0, selected and mint or 0x34535a)
    end
    label(fonts.serif, ui.title, l.x, l.titleY, l.small and 25 or 38, paper, l.main.w)
end

local function row(l, fonts, box, entry, selected)
    local size = l.small and 14 or 18
    local pad = l.small and 10 or 15
    local x, width = box.x+pad, box.w-2*pad
    local y = box.cy - (l.small and 8 or 10)
    local room = 0
    Panel.row(box, selected)
    if entry.icon then
        icon(entry.icon, x+box.h*.4, box.cy, box.h*.77)
        x, width = x+box.h, width-box.h
    end
    if entry.value then
        room = math.min(width*.47, fonts.bold:width(entry.value, size, 0) + 10)
        label(fonts.bold, entry.value, x+width, y, size, mint, room-6, "right")
    end
    label(fonts.bold, entry.name, x, y, size, paper, width-room)
    label(fonts.body, entry.detail, x, box.cy + (l.small and 8 or 12), size-1, soft, width)
end

local function list(ui, l, fonts, pending)
    for i, area in ipairs(l.rows) do
        local index = ui.page.first + i - 1
        row(l, fonts, area, ui.rows[index], index == ui.page.row)
    end
    if #ui.rows > #l.rows then
        label(fonts.bold, ui.page.row .. " / " .. #ui.rows, l.side.x+l.side.w, l.titleY,
            l.small and 15 or 19, mint, l.side.w, "right")
    end
    Panel.button(fonts.bold, l.back, ui.page.parent and "Zurück" or "Garderobe", false, l.small)
    if not pending and (ui.confirm or ui.rows[ui.page.row].action) then
        Panel.button(fonts.bold, l.next, ui.primary or "Auswählen", true, l.small)
    end
end

-- Without a side panel the last line describes what is selected.
local function detail(ui, l, r)
    local good = l.side.w == 0 and r and Goods[r.id]
    if not good then return end
    local text = ("%s · %s · %s"):format(good.name, Items.measure(r), Items.detail(ui, r))
    return good.created and Text.short(text, math.floor(l.width / 7)) or text
end

return function(ui)
    local l, fonts = ui:layout(), ui.editor.fonts
    local pending = ui.request or ui.pending
    local focus, target, action = Pointer.hover(ui, l)
    header(ui, l, fonts)
    if l.jacket and l.jacket.label then
        Panel.button(fonts.bold, l.jacket, "V   " .. l.jacket.label, false, l.small)
    end
    if l.market then
        Shop.draw(ui, l, focus, target)
    else
        if ui.state then summary(ui, l, focus) end
        if l.group then Grid.draw(ui, l, focus, target) else list(ui, l, fonts, pending) end
    end
    local warning = ui.inbox and ui.inbox.warning
    local urgent = warning and warning.untilTime > clock.now() and warning.text
    local note = urgent or pending and "Warte auf den Server ..." or ui.note or detail(ui, l, focus) or ui.hint
    if note then
        label(fonts.bold, note, l.w/2, l.note, l.small and 13 or 17, (urgent or ui.note) and amber or soft,
            l.width, "center")
    end
    if ui.menu then Menu.draw(ui, l) end
    if ui.drag and ui.drag.moved then Pointer.draw(ui, l, action, target) end
end
