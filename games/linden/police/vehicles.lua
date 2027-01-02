-- All cars for the register of the police: those on the road with whoever uses them, and the private ones with their owner,
-- also while they wait in a garage or in the yard.
local Impound = require("games.linden.ownership.impound")
local Registration = require("games.linden.vehicles.registration")
local models = require("games.linden.vehicles.catalog")

-- Who uses a car: whoever rents it, the job it belongs to, or whoever has its key.
local function keeper(world, car)
    local person = car.keeper or car.holder
    local job = car.job and world.jobs.list[car.job]
    if job then return "", job.name, "job" end
    if not person then return "", "", "" end
    return person.number or "", person.characterName or person.name, car.keeper and "rent" or "key"
end

local function entry(plate, model, yard, number, name, role, sales)
    return {plate = plate, model = model, yard = yard, number = number, name = name, role = role, sales = sales or 0}
end

-- A private car also knows how often it changed hands.
local function owned(world, directory, deed)
    local owner = directory.figures[deed.owner]
    return entry(deed.plate, models[deed.kind].name, deed.impound and Impound.name or "", owner and owner.number or "",
        owner and owner.name or "", owner and "owner" or "", #world.deeds.history:of(deed.plate))
end

-- Towed cars come first, then everything by its plate.
return function(world, directory)
    local list = {}
    for _, car in pairs(world.vehicles.list) do
        if not car.plate then
            list[#list + 1] = entry(Registration.read(car), car.spec.name, car.impound and car.impound.yard or "", keeper(world, car))
        end
    end
    for _, deed in pairs(world.deeds.plates) do list[#list + 1] = owned(world, directory, deed) end
    table.sort(list, function(a, b)
        if (a.yard ~= "") ~= (b.yard ~= "") then return a.yard ~= "" end
        return a.plate < b.plate
    end)
    return list
end
