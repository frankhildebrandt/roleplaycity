-- The machine of a car park lists the cars that wait here and where all others stand.
local Panel = require("games.linden.ui.panel")
local Garages = require("games.linden.ownership.garages")
local Kiosk = {}
Kiosk.__index = Kiosk
local petrol, field, gold, paper, soft = 0x12323b, 0x1f4b57, 0xf3c969, 0xfff9ee, 0xaac8cb
local width, height, rows = 412, 452, 5

function Kiosk.open(hud, view, lot)
    return setmetatable({hud = hud, cars = view.inbox.cars, lot = lot, first = 0}, Kiosk)
end

-- Cars that wait here come first.
function Kiosk:list()
    local here, away = {}, {}
    for _, entry in ipairs(self.cars.list) do
        local list = entry.garage == self.lot.id and not entry.car and here or away
        list[#list + 1] = entry
    end
    for _, entry in ipairs(away) do here[#here + 1] = entry end
    return here
end

function Kiosk:press(id)
    if id == "close" then return self.hud:dismiss() end
    if self.last ~= nil then return end
    self.last, self.note = self.cars.reply or false, nil
    self.hud:send("cars fetch " .. id)
end

-- A delivered car closes the machine, so its driver sees the way to the bay.
function Kiosk:sync()
    local reply = self.cars.reply
    if self.last == nil or (reply or false) == self.last then return end
    self.last, self.note = nil, reply.reason
    if reply.done then self.hud:dismiss() end
end

function Kiosk:control(view)
    if Garages.at(view.me) ~= self.lot then return self.hud:dismiss() end
    self:sync()
    if not window.focused() then return end
    if input.pressed(key.escape) or input.pressed(string.byte("E")) then return self.hud:dismiss() end
    local wheel = input.wheel()
    if wheel ~= 0 then self.first = self.first + (wheel > 0 and -1 or 1) end
    if not input.clicked(0) then return end
    for id, box in pairs(self.buttons or {}) do
        if Panel.hit(box, input.position()) then return self:press(id) end
    end
end

local function place(entry, lot)
    if entry.car then return "Unterwegs" end
    return entry.garage == lot.id and "Steht hier" or Garages[entry.garage].name
end

function Kiosk:draw()
    local w, h = window.size()
    local scale = math.min(1.18, (w - 32)/width, (h - 40)/height)
    local left, top, fonts = w - width*scale - 16, (h - height*scale)/2, self.hud.fonts
    self.buttons = {}
    local function button(id, label, x, y, size, main)
        local box = Panel.rect(left + x*scale, top + y*scale, size*scale, 36*scale)
        self.buttons[id] = box
        local color = main and gold or Panel.hit(box, input.position()) and 0x2d6270 or field
        overlay.rect(x, y, size, 36, 8, color)
        Panel.label(fonts.bold, label, x + size/2, y + 18, 15, main and petrol or paper, size - 12, "center")
    end
    overlay.push(left, top, scale)
    overlay.rect(0, 0, width, height, 14, petrol)
    Panel.label(fonts.bold, "Berth", 22, 32, 24, gold, 120)
    Panel.label(fonts.body, self.lot.name .. "  ·  " .. self.lot.place, width - 22, 32, 15, soft, 240, "right")
    overlay.rect(22, 58, width - 44, 1, 0, 0x3c6570)
    local list = self:list()
    self.first = math.max(0, math.min(self.first, #list - rows))
    if #list == 0 then Panel.label(fonts.bold, "Du hast noch keinen eigenen Wagen", 22, 92, 17, paper, width - 44) end
    for i = 1, math.min(rows, #list) do
        local entry, y = list[self.first + i], 2 + i*66
        local here = not entry.car and entry.garage == self.lot.id
        Panel.label(fonts.bold, entry.plate, 22, y + 21, 19, here and paper or soft, 100)
        Panel.label(fonts.bold, entry.spec.name, 130, y + 14, 16, here and paper or soft, 160)
        Panel.label(fonts.body, place(entry, self.lot), 130, y + 36, 14, soft, 160)
        if here then button(entry.plate, "Holen", width - 112, y + 7, 90, true) end
        overlay.rect(22, y + 58, width - 44, 1, 0, 0x2a5260)
    end
    if #list > rows then
        Panel.label(fonts.body, ("%d - %d / %d"):format(self.first + 1, self.first + rows, #list), width - 22, 425, 14, soft, 90, "right")
    end
    Panel.label(fonts.body, self.note or self.last ~= nil and "Einen Moment" or "", 150, 425, 14, self.note and gold or soft, 160)
    button("close", "Schließen", 22, 406, 112)
    overlay.pop()
end

return Kiosk
