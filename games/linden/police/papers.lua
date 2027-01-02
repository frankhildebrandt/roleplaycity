-- The ankle monitor, licences and registered firearms, as the first rows on the page of a person.
local Desk = require("games.linden.records.desk")
local Firearms = require("games.linden.police.firearms")
local Licences = require("games.linden.police.licences")
local Wire = require("games.linden.records.wire")

return function(self, number)
    local rows, zone = {}, self.police.bonds:zone(number)
    if zone then
        local state = 0
        for _, player in pairs(self.sim.players) do if player.number == number then state = player.state.monitor or 0 end end
        rows[1] = "monitor\t" .. Wire.row(zone.radius, state, Desk.age(zone.at), zone.officer, zone.place)
    end
    for _, kind in ipairs(Licences) do
        local valid, entry = self.police.licences:valid(number, kind.key)
        rows[#rows + 1] = "licence\t" .. Wire.row(kind.key, valid and 1 or 0, entry and Desk.age(entry.at) or "", entry and entry.officer or "")
    end
    for _, entry in ipairs(self.police.firearms:owned(number)) do
        rows[#rows + 1] = "arm\t" .. Wire.row(entry.serial, Firearms.name(entry))
    end
    return rows
end
