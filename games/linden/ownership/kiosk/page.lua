-- The screen of a machine: the list of cars, or the order for one of them.
local Garages = require("games.linden.ownership.garages")
local Impound = require("games.linden.ownership.impound")
local Look = require("games.linden.ownership.kiosk.look")
local Money = require("games.linden.economy.money")
local Panel = require("games.linden.ui.panel")
local Page = {}
local paper = 0xfff9ee
local width, height, rows = 412, 452, 5
local right = width - 22

-- Buttons are hit in window coordinates but drawn in those of the page.
local function button(kiosk, fonts, id, label, x, y, w, main)
    local box = Panel.rect(kiosk.left + x*kiosk.scale, kiosk.top + y*kiosk.scale, w*kiosk.scale, 36*kiosk.scale)
    kiosk.buttons[id] = box
    local look = kiosk.look
    local color = main and look.accent or Panel.hit(box, input.position()) and look.hover or look.field
    overlay.rect(x, y, w, 36, 8, color)
    Panel.label(fonts.bold, label, x + w/2, y + 18, 15, main and look.ground or paper, w - 12, "center")
end

local function place(kiosk, entry)
    local towed = entry.impound
    if towed and kiosk.lot ~= Impound then return "Abgeschleppt  ·  Hookline" end
    if towed then return towed.name .. "  ·  " .. Money.format(towed.fee) end
    if entry.car then return "Unterwegs" end
    if entry.arrives then
        local target = entry.garage == kiosk.lot.id and "Kommt hierher" or "Nach " .. Garages[entry.garage].name
        return ("%s  ·  %d min"):format(target, kiosk.cars.minutes(entry))
    end
    return entry.garage == kiosk.lot.id and "Steht hier" or Garages[entry.garage].name
end

-- What can be done with a car right now. The police may keep a towed one.
local function offer(kiosk, fonts, entry, y)
    if kiosk:here(entry) then
        if entry.impound and entry.impound.locked then
            return Panel.label(fonts.bold, "Gesperrt", right, y + 25, 15, kiosk.look.accent, 90, "right")
        end
        return button(kiosk, fonts, entry.plate, entry.impound and "Auslösen" or "Holen", right - 90, y + 7, 90, true)
    end
    if not entry.car and not entry.arrives and not entry.impound then
        button(kiosk, fonts, entry.plate, "Bestellen", right - 90, y + 7, 90)
    end
end

local function row(kiosk, fonts, entry, y)
    local here, soft = kiosk:here(entry), kiosk.look.soft
    Panel.label(fonts.bold, entry.plate, 22, y + 21, 19, here and paper or soft, 100)
    Panel.label(fonts.bold, entry.spec.name, 130, y + 14, 16, here and paper or soft, 160)
    Panel.label(fonts.body, place(kiosk, entry), 130, y + 36, 14, soft, 160)
    offer(kiosk, fonts, entry, y)
    overlay.rect(22, y + 58, width - 44, 1, 0, kiosk.look.rule)
end

local function list(kiosk, fonts)
    local cars, look = kiosk:list(), kiosk.look
    kiosk.first = math.max(0, math.min(kiosk.first, #cars - rows))
    if #cars == 0 then Panel.label(fonts.bold, look.empty, 22, 92, 17, paper, width - 44) end
    for i = 1, math.min(rows, #cars) do row(kiosk, fonts, cars[kiosk.first + i], 2 + i*66) end
    if #cars > rows then
        local count = ("%d - %d / %d"):format(kiosk.first + 1, kiosk.first + rows, #cars)
        Panel.label(fonts.body, count, right, 425, 14, look.soft, 90, "right")
    end
    Panel.label(fonts.body, kiosk.note or kiosk.last ~= nil and "Einen Moment" or "", 150, 425, 14,
        kiosk.note and look.accent or look.soft, 160)
    button(kiosk, fonts, "close", "Schließen", 22, 406, 112)
end

local function review(kiosk, fonts)
    local order, look = kiosk.order, kiosk.look
    Panel.label(fonts.bold, order.entry.plate, 22, 100, 30, paper, 170)
    Panel.label(fonts.bold, order.entry.spec.name, right, 100, 17, look.soft, 190, "right")
    for i, line in ipairs(order:lines()) do
        local y = 116 + i*40
        Panel.label(fonts.body, line[1], 22, y, 16, look.soft, 130)
        Panel.label(fonts.bold, line[2], right, y, 17, paper, 230, "right")
        overlay.rect(22, y + 20, width - 44, 1, 0, look.rule)
    end
    Panel.label(fonts.body, order.note or "", width/2, 372, 15, look.accent, width - 44, "center")
    button(kiosk, fonts, "back", "Zurück", 22, 406, 112)
    button(kiosk, fonts, "pay", order.waiting and "Einen Moment" or look.pay, right - 180, 406, 180, true)
end

-- The title already names Hookline.
local function address(lot)
    return lot == Impound and lot.place or lot.name .. "  ·  " .. lot.place
end

function Page.draw(kiosk, fonts)
    local w, h = window.size()
    kiosk.scale = math.min(1.18, (w - 32)/width, (h - 40)/height)
    kiosk.left, kiosk.top = w - width*kiosk.scale - 16, (h - height*kiosk.scale)/2
    kiosk.buttons, kiosk.look = {}, Look.of(kiosk.lot)
    local look = kiosk.look
    overlay.push(kiosk.left, kiosk.top, kiosk.scale)
    overlay.rect(0, 0, width, height, 14, look.ground)
    Panel.label(fonts.bold, look.title, 22, 32, 24, look.accent, 120)
    Panel.label(fonts.body, address(kiosk.lot), right, 32, 15, look.soft, 240, "right")
    overlay.rect(22, 58, width - 44, 1, 0, look.hover)
    if kiosk.order then review(kiosk, fonts) else list(kiosk, fonts) end
    overlay.pop()
end

return Page
