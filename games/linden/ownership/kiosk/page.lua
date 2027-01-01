-- The screen of a machine: the list of cars, or the order for one of them.
local Garages = require("games.linden.ownership.garages")
local Panel = require("games.linden.ui.panel")
local Page = {}
local petrol, field, gold, paper, soft = 0x12323b, 0x1f4b57, 0xf3c969, 0xfff9ee, 0xaac8cb
local width, height, rows = 412, 452, 5
local right = width - 22

-- Buttons are hit in window coordinates but drawn in those of the page.
local function button(kiosk, fonts, id, label, x, y, w, main)
    local box = Panel.rect(kiosk.left + x*kiosk.scale, kiosk.top + y*kiosk.scale, w*kiosk.scale, 36*kiosk.scale)
    kiosk.buttons[id] = box
    local color = main and gold or Panel.hit(box, input.position()) and 0x2d6270 or field
    overlay.rect(x, y, w, 36, 8, color)
    Panel.label(fonts.bold, label, x + w/2, y + 18, 15, main and petrol or paper, w - 12, "center")
end

local function place(kiosk, entry)
    if entry.car then return "Unterwegs" end
    if entry.arrives then
        local target = entry.garage == kiosk.lot.id and "Kommt hierher" or "Nach " .. Garages[entry.garage].name
        return ("%s  ·  %d min"):format(target, kiosk.cars.minutes(entry))
    end
    return entry.garage == kiosk.lot.id and "Steht hier" or Garages[entry.garage].name
end

local function row(kiosk, fonts, entry, y)
    local here = kiosk:here(entry)
    Panel.label(fonts.bold, entry.plate, 22, y + 21, 19, here and paper or soft, 100)
    Panel.label(fonts.bold, entry.spec.name, 130, y + 14, 16, here and paper or soft, 160)
    Panel.label(fonts.body, place(kiosk, entry), 130, y + 36, 14, soft, 160)
    if here then button(kiosk, fonts, entry.plate, "Holen", right - 90, y + 7, 90, true)
    elseif not entry.car and not entry.arrives then button(kiosk, fonts, entry.plate, "Bestellen", right - 90, y + 7, 90) end
    overlay.rect(22, y + 58, width - 44, 1, 0, 0x2a5260)
end

local function list(kiosk, fonts)
    local cars = kiosk:list()
    kiosk.first = math.max(0, math.min(kiosk.first, #cars - rows))
    if #cars == 0 then Panel.label(fonts.bold, "Du hast noch keinen eigenen Wagen", 22, 92, 17, paper, width - 44) end
    for i = 1, math.min(rows, #cars) do row(kiosk, fonts, cars[kiosk.first + i], 2 + i*66) end
    if #cars > rows then
        local count = ("%d - %d / %d"):format(kiosk.first + 1, kiosk.first + rows, #cars)
        Panel.label(fonts.body, count, right, 425, 14, soft, 90, "right")
    end
    Panel.label(fonts.body, kiosk.note or kiosk.last ~= nil and "Einen Moment" or "", 150, 425, 14, kiosk.note and gold or soft, 160)
    button(kiosk, fonts, "close", "Schließen", 22, 406, 112)
end

local function review(kiosk, fonts)
    local order = kiosk.order
    Panel.label(fonts.bold, order.entry.plate, 22, 100, 30, paper, 170)
    Panel.label(fonts.bold, order.entry.spec.name, right, 100, 17, soft, 190, "right")
    for i, line in ipairs(order:lines()) do
        local y = 116 + i*40
        Panel.label(fonts.body, line[1], 22, y, 16, soft, 130)
        Panel.label(fonts.bold, line[2], right, y, 17, paper, 230, "right")
        overlay.rect(22, y + 20, width - 44, 1, 0, 0x2a5260)
    end
    Panel.label(fonts.body, order.note or "", width/2, 372, 15, gold, width - 44, "center")
    button(kiosk, fonts, "back", "Zurück", 22, 406, 112)
    button(kiosk, fonts, "pay", order.waiting and "Einen Moment" or "Jetzt bestellen", right - 180, 406, 180, true)
end

function Page.draw(kiosk, fonts)
    local w, h = window.size()
    kiosk.scale = math.min(1.18, (w - 32)/width, (h - 40)/height)
    kiosk.left, kiosk.top = w - width*kiosk.scale - 16, (h - height*kiosk.scale)/2
    kiosk.buttons = {}
    overlay.push(kiosk.left, kiosk.top, kiosk.scale)
    overlay.rect(0, 0, width, height, 14, petrol)
    Panel.label(fonts.bold, "Berth", 22, 32, 24, gold, 120)
    Panel.label(fonts.body, kiosk.lot.name .. "  ·  " .. kiosk.lot.place, right, 32, 15, soft, 240, "right")
    overlay.rect(22, 58, width - 44, 1, 0, 0x3c6570)
    if kiosk.order then review(kiosk, fonts) else list(kiosk, fonts) end
    overlay.pop()
end

return Page
