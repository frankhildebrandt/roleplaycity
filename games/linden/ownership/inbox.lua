-- What the server told about the own cars and the borrowed ones. `keys` lists the plates, `handover` is the plate of the
-- car that was just brought to the door. A car with `arrives` is on the way to its garage until that time,
-- and `impound` tells why a car was towed. `holders` are the phone numbers of everybody with a borrowed key.
local Deal = require("games.linden.ownership.sale.inbox")
local Garages = require("games.linden.ownership.garages")
local Impound = require("games.linden.ownership.impound")
local Wire = require("games.linden.records.wire")
local models = require("games.linden.vehicles.catalog")
local Cars = {actions = {deal = Deal}}
Cars.__index = Cars

Cars.reasons = {
    far = "Dafür musst du vor Ort sein.", out = "Der Wagen ist schon unterwegs.",
    transit = "Der Wagen ist noch auf dem Weg hierher.",
    held = "Der Wagen muss erst ausgelöst werden.",
    sold = "Gerade ist kein Kennzeichen dieser Bauart frei.", full = "Alle Übergabeplätze sind belegt.",
    rights = "Der Wagen gehört dir nicht.", contact = "Dieser Kontakt ist nicht erreichbar.",
    near = "Ihr müsst euch sehen und nah beieinander stehen.", gone = "Der Schlüssel ist schon zurück.",
    stand = "Dafür musst du am Steuer sitzen und anhalten.", bay = "Stell den Wagen gerade in eine Bucht.",
    driven = "Erst müssen alle aussteigen.", pending = "Hier läuft schon ein Angebot.",
    busy = "Die Person kann gerade nicht antworten.",
    wait = "Bitte kurz warten.", cuffed = "Mit Handschellen geht das nicht.", invalid = "Das geht gerade nicht.",
}

function Cars.new()
    return setmetatable({list = {}, keys = {}}, Cars)
end

function Cars:find(plate)
    for _, entry in ipairs(self.list) do if entry.plate == plate then return entry end end
end

-- The car on the road behind an entry. Its plate can arrive a moment later than the list.
function Cars.located(entry, fleet)
    local car = entry and fleet and fleet.list[entry.car]
    return car and car.plate == entry.plate and car or nil
end

-- How long the driver of Berth still needs.
function Cars.minutes(entry)
    return math.max(1, math.ceil((entry.arrives - clock.now()) / 60))
end

-- The car that waits outside, until somebody gets in.
function Cars:awaited(fleet)
    local car = Cars.located(self:find(self.handover), fleet)
    if car and next(car.riders or {}) then self.handover = nil return end
    return car
end

local function read(line)
    local parts = Wire.split(line, "\t")
    local entry = {plate = parts[1], kind = tonumber(parts[2]), mine = parts[3] == "1", car = tonumber(parts[4]),
                   garage = parts[5], holders = {}}
    entry.spec = models[entry.kind]
    if entry.car == 0 then entry.car = nil end
    if parts[6] ~= "0" then entry.arrives = clock.now() + tonumber(parts[6]) end
    local reason = Impound.reasons[parts[7]]
    if reason then entry.impound = {name = reason.name, fee = reason.fee, locked = parts[8] == "1"} end
    for i = 9, #parts do entry.holders[#entry.holders + 1] = parts[i] end
    return entry
end

local actions = {}

function actions.list(cars, detail)
    cars.list, cars.keys = {}, {}
    for line in detail:gmatch("[^\n]+") do
        local entry = read(line)
        cars.list[#cars.list + 1], cars.keys[entry.plate] = entry, true
    end
end

function actions.ready(cars, plate)
    cars.handover = plate
end

function actions.done(cars, verb)
    cars.reply = {done = verb, at = clock.now()}
end

-- A very long list leaves out its last cars, so the name of a garage can be missing.
local function spot(cars, plate)
    local entry = cars:find(plate)
    return entry and plate .. " · " .. Garages[entry.garage].name or plate
end

-- Parking has no screen of its own, so its refusal comes as a message.
function actions.refused(cars, reason, inbox)
    cars.reply = {reason = Cars.reasons[reason] or Cars.reasons.invalid, at = clock.now()}
    if cars.parking then inbox:notify("Berth", cars.reply.reason, "cars") end
    cars.parking = nil
end

function actions.parked(cars, plate, inbox)
    cars.parking = nil
    inbox:notify("Eingeparkt", spot(cars, plate), "cars")
end

function actions.arrived(cars, plate, inbox)
    inbox:notify("Wagen angekommen", spot(cars, plate), "cars")
end

-- A car behind the door of a garage that nobody with a key to both can open any more.
function actions.moved(cars, plate, inbox)
    inbox:notify("Berth hat deinen Wagen umgestellt", spot(cars, plate), "cars")
end

-- The garage is open, but its car cannot come out on the road now.
function actions.stuck(_, plate, inbox)
    inbox:notify("Wagen noch nicht bereit", plate .. " · Schließ das Tor und versuch es gleich noch einmal", "cars")
end

function actions.towed(_, plate, inbox)
    inbox:notify("Abgeschleppt", plate .. " · " .. Impound.name, "cars")
end

function actions.freed(_, plate, inbox)
    inbox:notify("Von der Polizei freigegeben", plate .. " · " .. Impound.name, "cars")
end

function actions.given(_, plate, inbox)
    inbox:notify("Schlüssel erhalten", plate .. " · Du darfst den Wagen fahren", "cars")
end

function Cars.actions.cars(inbox, detail)
    local verb, rest = detail:match("^(%l+)%s(.*)$")
    if actions[verb] then actions[verb](inbox.cars, rest, inbox) end
end

return Cars
