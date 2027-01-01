-- Private cars in the files of the police: who owns them, having one towed and giving it free again. The menu on the street
-- has them towed by the same rules.
local Desk = require("games.linden.records.desk")
local Impound = require("games.linden.ownership.impound")
local Ownership = require("games.linden.ownership.service")
local Wire = require("games.linden.records.wire")
local Towing = {reach = 30, verbs = {}}

-- How far a car stands from an officer, unless it is out of reach.
local function distance(player, car)
    local meters = math.sqrt((car.x - player.x)^2 + (car.z - player.z)^2)
    return meters <= Towing.reach and meters or nil
end

local function row(self, deed, meters)
    local owner = self.directory.figures[deed.owner]
    local held = deed.impound
    return Wire.row(deed.plate, deed.kind, meters and math.floor(meters + 0.5) or "", held and held.reason or "",
        held and held.locked and 1 or 0, owner and owner.number or "", owner and owner.name or "")
end

-- The cars around the officer, the nearest one first, and behind them all cars in the yard.
function Towing.verbs.yard(self, player)
    local near, held, rows = {}, {}, {}
    for _, deed in pairs(self.sim.world.deeds.plates) do
        local meters = deed.car and distance(player, deed.car)
        if meters then near[#near + 1] = {deed = deed, meters = meters} end
        if deed.impound then held[#held + 1] = {deed = deed} end
    end
    table.sort(near, function(a, b) return a.meters < b.meters end)
    table.sort(held, function(a, b) return a.deed.plate < b.deed.plate end)
    for _, list in ipairs({near, held}) do
        for _, entry in ipairs(list) do rows[#rows + 1] = row(self, entry.deed, entry.meters) end
    end
    Desk.answer(self, player, "yard", unpack(Wire.fit(rows)))
end

-- Both the register and the yard show towed cars.
local function report(self, player, action, subject)
    self.police:note(player, action, subject)
    self.police:refresh()
    Desk.refresh(self, 1, "yard")
end

-- An order names the reason, whether the police keeps the car, and the plate. Without a valid one there is nothing to do.
function Towing.read(world, data)
    local reason, locked, plate = data:match("^(%l+) ([01]) (.+)$")
    local deed = plate and world.deeds.plates[plate]
    return deed and Impound.reasons[reason] and {deed = deed, reason = Impound.reasons[reason], locked = locked == "1"} or nil
end

function Towing.carry(self, player, order)
    Ownership.tow(self.sim.world.exchange, order.deed, order.reason.id, order.locked)
    report(self, player, "abgeschleppt", order.deed.plate .. " · " .. order.reason.name)
end

function Towing.verbs.tow(self, player, data)
    local order = Towing.read(self.sim.world, data)
    if not order then return "invalid" end
    if not Desk.may(player, "tow") then return "rights" end
    local car = order.deed.car
    if not car or not distance(player, car) then return "away" end
    if car.speed ~= 0 or next(car.riders or {}) then return "occupied" end
    Towing.carry(self, player, order)
    Desk.answer(self, player, "towed", order.deed.plate)
end

-- Allow the owner to fetch a car that the police kept.
function Towing.verbs.free(self, player, plate)
    local deed = self.sim.world.deeds.plates[plate]
    if not deed or not deed.impound or not deed.impound.locked then return "gone" end
    if not Desk.may(player, "tow") then return "rights" end
    Ownership.free(self.sim.world.exchange, deed)
    report(self, player, "freigegeben", plate)
end

return Towing
