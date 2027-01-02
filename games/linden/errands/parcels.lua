-- Find and remove parcels, wherever they are packed. A parcel only carries its name. What it is good for stands in the
-- list of orders, so one without an order is void.
local Bags = require("games.linden.economy.bags")
local Cells = require("games.linden.ground.cells")
local Parcels = {id = "parcel"}
local person, all = {"pocket", "worn"}, {"pocket", "worn", "locker"}

-- Visit the parcels on a person, with "stored" also those in the locker.
function Parcels.each(e, visit, stored)
    for _, root in ipairs(stored and all or person) do
        if e[root] then
            Bags.each(e[root], function(thing)
                if thing.id == Parcels.id then visit(thing.key) end
            end)
        end
    end
end

-- Take the parcels out of a container for which "gone" answers true. Returns how many there were.
function Parcels.take(bag, gone)
    local count = 0
    for slot, thing in pairs(bag.slots) do
        if thing.id == Parcels.id and gone(thing.key) then
            bag.slots[slot], count = nil, count + 1
        elseif thing.slots then
            count = count + Parcels.take(thing, gone)
        end
    end
    return count
end

-- The same for a person, usually a draft.
function Parcels.strip(e, gone)
    local count = 0
    for _, root in ipairs(all) do
        if e[root] then count = count + Parcels.take(e[root], gone) end
    end
    return count
end

-- The same for the bags of a square. Returns whether anything is different now.
function Parcels.sift(entries, gone)
    local changed = false
    for key, entry in pairs(entries) do
        if entry.bag.id == Parcels.id and gone(key) then
            entries[key], changed = nil, true
        elseif Parcels.take(entry.bag, gone) > 0 then
            entry.line, entry.revision, changed = Cells.line(entry.spot, entry.bag), entry.revision + 1, true
        end
    end
    return changed
end

return Parcels
