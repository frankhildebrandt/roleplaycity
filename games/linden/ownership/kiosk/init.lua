-- The machine of a car park brings the cars that wait here to a bay and orders all others from elsewhere. The counter of
-- Hookline Recovery works the same way, but it only has the cars in its yard and wants the fee for a towed one first.
local Garages = require("games.linden.ownership.garages")
local Impound = require("games.linden.ownership.impound")
local Order = require("games.linden.ownership.order")
local Page = require("games.linden.ownership.kiosk.page")
local Panel = require("games.linden.ui.panel")
local Kiosk = {}
Kiosk.__index = Kiosk

function Kiosk.open(hud, view, lot)
    return setmetatable({hud = hud, inbox = view.inbox, cars = view.inbox.cars, lot = lot, first = 0}, Kiosk)
end

function Kiosk:here(entry)
    return entry.garage == self.lot.id and not entry.car and not entry.arrives
end

-- Cars that wait here come first. Hookline brings none from elsewhere.
function Kiosk:list()
    local here, away = {}, {}
    for _, entry in ipairs(self.cars.list) do
        local list = self:here(entry) and here or away
        list[#list + 1] = entry
    end
    if self.lot == Impound then return here end
    for _, entry in ipairs(away) do here[#here + 1] = entry end
    return here
end

function Kiosk:press(id)
    if id == "close" then return self.hud:dismiss() end
    if id == "pay" then return self.order:pay() end
    if id == "back" then self.order = nil return end
    if self.last ~= nil then return end
    self.note = nil
    local entry = self.cars:find(id)
    if entry.impound then self.order = Order.redeem(self.hud, self.inbox, entry) return end
    if not self:here(entry) then self.order = Order.haul(self.hud, self.inbox, entry, self.lot) return end
    self.last = self.cars.reply or false
    self.hud:send("cars fetch " .. id)
end

-- A delivered car closes the screen, so its driver sees the way to the bay. An ordered one shows up in the list.
function Kiosk:sync()
    if self.order then
        self.order:sync()
        if self.order.done and self.lot == Impound then return self.hud:dismiss() end
        if self.order.done then self.order = nil end
    end
    local reply = self.cars.reply
    if self.last == nil or (reply or false) == self.last then return end
    self.last, self.note = nil, reply.reason
    if reply.done then self.hud:dismiss() end
end

function Kiosk:control(view)
    if Garages.at(view.me) ~= self.lot then return self.hud:dismiss() end
    self:sync()
    if not window.focused() then return end
    if input.pressed(key.escape) or input.pressed(string.byte("E")) then
        return self:press(self.order and "back" or "close")
    end
    local wheel = input.wheel()
    if wheel ~= 0 then self.first = self.first + (wheel > 0 and -1 or 1) end
    if not input.clicked(0) then return end
    for id, box in pairs(self.buttons or {}) do
        if Panel.hit(box, input.position()) then return self:press(id) end
    end
end

function Kiosk:draw()
    Page.draw(self, self.hud.fonts)
end

return Kiosk
