local Cells = require("games.linden.ground.cells")
local Record = require("games.linden.economy.record")
-- What people own according to the last saved state, as one line of text to compare.
local Wealth = {}

local function count(tally, bag)
    for _, thing in pairs(bag.slots) do
        tally[thing.id] = (tally[thing.id] or 0) + (thing.count or 1)
        if thing.slots then count(tally, thing) end
    end
end

local function line(name, tally)
    local words = {}
    for id, units in pairs(tally) do words[#words + 1] = units .. " " .. id end
    table.sort(words)
    return name .. ": " .. table.concat(words, ", ")
end

local function person(store, name)
    local record, closet = assert(store:read(name)):gsub("^linden8 %d ", ""):match("^(%S+ %d %S+) [^\n]*\n[^\n]*\n[^\n]*\n[^\n]*\n(.*)$")
    local e = assert(Record.decode(record:match("%S+$")))
    local tally = {}
    for _, root in ipairs({"pocket", "worn", "locker"}) do if e[root] then count(tally, e[root]) end end
    local _, pieces = closet:gsub("\n", "")
    return line(name, tally) .. (" | cash %d bank %d pieces %d rents %s effect %s"):format(e.cash, e.bank, pieces,
        e.lease and e.lease.kind or "-", e.effect or "-")
end

-- Saved records come from the store. The database only repeats what its owners hold in memory, and wounds and the state of
-- the car in question live nowhere else.
function Wealth.saved(f, spot, car)
    local lines = {}
    for _, player in pairs(f.sim.players) do
        local bonds = f.sim.service.police.bonds.kept[player.number]
        lines[#lines + 1] = person(f.store, player.name) .. (player.injury and player.injury.dressed and " dressed" or "")
            .. (bonds and bonds.cuffs and " cuffed" or "")
    end
    table.sort(lines)
    if car then lines[#lines + 1] = ("serviced car %.3f %.3f %d"):format(car.energy, car.damage, car.dents) end
    local tally, square = {}, f.store:read(Cells.name(Cells.index(spot.x, spot.z)))
    for _, entry in pairs(square and Cells.decode(square) or {}) do count(tally, {slots = {entry.bag}}) end
    lines[#lines + 1] = line("ground", tally)
    for _, deed in pairs(f.sim.world.deeds.plates) do
        lines[#lines + 1] = ("car %d %s %s"):format(deed.kind, deed.garage, deed.impound and "held" or "free")
    end
    for _, entry in ipairs(f.sim.service.police.exhibits.list) do
        lines[#lines + 1] = ("exhibit %s %s %d"):format(entry.kind, entry.good, entry.amount)
    end
    for _, ticket in ipairs(f.sim.service.records.tickets.list) do lines[#lines + 1] = "ticket " .. tostring(ticket.paid or false) end
    return table.concat(lines, "\n")
end

-- What a remedy does to somebody. It is never saved, so this also reads a person who has lost the connection.
function Wealth.treatment(player)
    local relief, remedy, injury = player.relief, player.remedy, player.injury
    return ("\nrelief %d salve %d lasting %d"):format(relief and relief.levels or 0, remedy and remedy.times or 0,
        injury and injury.lasting or 0)
end

return Wealth
