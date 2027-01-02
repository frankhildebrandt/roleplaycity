-- Which figure owns which car and who else has a key. The plate names a car for good. While it is on the road, `car` is
-- its place in the fleet, otherwise it waits in its garage. `arrives` is the Unix time at which a driver of Berth brings it
-- there, and `hauls` holds these cars. A towed car has the reason and the lock of the police in `impound`. `history` knows
-- who sold a car to whom. `job` is the last change of the owner on its way to the database.
local Dealers = require("games.linden.ownership.dealers")
local Garages = require("games.linden.ownership.garages")
local Impound = require("games.linden.ownership.impound")
local History = require("games.linden.ownership.sale.history")
local Registration = require("games.linden.vehicles.registration")
local Tuning = require("games.linden.vehicles.tuning")
local Condition = require("games.linden.replication.condition")
local models = require("games.linden.vehicles.catalog")
local fleet = require("games.linden.posture").maxCar
local Register = {}
Register.__index = Register

function Register.new()
    return setmetatable({plates = {}, road = {}, hauls = {}, history = History.new()}, Register)
end

-- An update can withdraw a part or close a garage. Such a car leaves its garage as the factory built it or waits at the
-- first dealer.
function Register:load(database)
    self.database = database
    for _, row in ipairs(database:read([[SELECT plate, owner, kind, code, condition, doors, garage, arrives, impound,
            locked FROM cars]])) do
        local plate, owner, kind, code, condition, doors, garage, arrives, impound, locked = unpack(row)
        kind, garage = tonumber(kind), (Garages[garage] or Dealers[1]).id
        local deed = {
            plate = plate, owner = owner, kind = kind, condition = condition, doors = tonumber(doors), garage = garage,
            code = Tuning.decode(models[kind], code) and code or Tuning.stock, keys = {},
        }
        self.plates[plate] = deed
        if Impound.reasons[impound] then deed.impound = {reason = impound, locked = locked == "t"} end
        if tonumber(arrives) > 0 then deed.arrives, self.hauls[deed] = tonumber(arrives), true end
    end
    for _, row in ipairs(database:read("SELECT plate, figure FROM car_keys")) do self.plates[row[1]].keys[row[2]] = true end
    self.history = History.load(database)
end

local function write(self, ...)
    return self.database and self.database:write(...)
end

-- Nobody pays for a change that a restart would forget.
function Register:offline()
    return self.database ~= nil and self.database.failed == true
end

-- The numbers of the fleet already stand for the plates of all other cars.
local function free(self)
    local plate
    repeat plate = Registration.of(math.random(fleet + 1, Registration.count - 1)) until not self.plates[plate]
    return plate
end

function Register:issue(owner, kind, code, condition, garage)
    local deed = {plate = free(self), owner = owner, kind = kind, code = code, condition = Condition.write(condition), doors = 0,
                  garage = garage, keys = {}}
    self.plates[deed.plate] = deed
    deed.job = write(self, [[INSERT INTO cars (plate, owner, kind, code, condition, doors, garage) VALUES ($1, $2, $3, $4, $5, $6, $7)
        ON CONFLICT DO NOTHING]], deed.plate, owner, kind, code, deed.condition, deed.doors, garage)
    return deed
end

-- Write down what changed on a car since the last look at it.
function Register:note(deed)
    local car = deed.car
    local condition, doors = Condition.write(Condition.sample(car)), car.doors or 0
    if deed.code == car.code and deed.condition == condition and deed.doors == doors then return end
    deed.code, deed.condition, deed.doors = car.code, condition, doors
    write(self, "UPDATE cars SET code = $2, condition = $3, doors = $4 WHERE plate = $1", deed.plate, deed.code, condition, doors)
end

-- Give a car another garage. With a time, a driver is on the way there.
function Register:move(deed, garage, arrives)
    if deed.garage == garage and deed.arrives == arrives then return end
    deed.garage, deed.arrives, self.hauls[deed] = garage, arrives, arrives and true
    write(self, "UPDATE cars SET garage = $2, arrives = $3 WHERE plate = $1", deed.plate, garage, arrives or 0)
end

-- Keep a car for a reason and maybe until the police agrees, or end that without a reason.
function Register:impound(deed, reason, locked)
    deed.impound = reason and {reason = reason, locked = locked}
    write(self, "UPDATE cars SET impound = $2, locked = $3 WHERE plate = $1", deed.plate, reason or "", locked and "t" or "f")
end

-- The ordered cars that have reached their garage by now.
function Register:land(now)
    local list = {}
    for deed in pairs(self.hauls) do if deed.arrives <= now then list[#list + 1] = deed end end
    for _, deed in ipairs(list) do self:move(deed, deed.garage) end
    return list
end

function Register:grant(deed, figure)
    deed.keys[figure] = true
    write(self, "INSERT INTO car_keys (plate, figure) VALUES ($1, $2) ON CONFLICT DO NOTHING", deed.plate, figure)
end

function Register:revoke(deed, figure)
    deed.keys[figure] = nil
    write(self, "DELETE FROM car_keys WHERE plate = $1 AND figure = $2", deed.plate, figure)
end

-- Whether the database still has to hear who owns a car. Nobody can sell it before that.
function Register.pending(deed)
    return deed.job and not deed.job.done
end

-- A paid sale gives the car to the buyer and ends every key. Returns the job of the database, if there is one.
function Register:sell(sale)
    local deed = self.plates[sale.plate]
    deed.owner, deed.keys = sale.buyer, {}
    self.history:add(sale)
    deed.job = write(self, History.statement, sale.id, sale.plate, sale.seller, sale.buyer, sale.sellerName, sale.buyerName, sale.at)
    return deed.job
end

-- A new figure of the same account keeps its money and its cars. Borrowed keys stay behind.
function Register:inherit(from, to)
    for _, deed in pairs(self.plates) do
        if deed.owner == from then
            deed.owner = to
            write(self, "UPDATE cars SET owner = $2 WHERE plate = $1", deed.plate, to)
        end
        if deed.keys[from] then self:revoke(deed, from) end
    end
end

function Register.opens(deed, figure)
    return deed.owner == figure or deed.keys[figure] == true
end

-- The cars a figure may drive, the own ones first.
function Register:of(figure)
    local list = {}
    for _, deed in pairs(self.plates) do if Register.opens(deed, figure) then list[#list + 1] = deed end end
    table.sort(list, function(a, b)
        local mine = a.owner == figure
        if mine ~= (b.owner == figure) then return mine end
        return a.plate < b.plate
    end)
    return list
end

return Register
