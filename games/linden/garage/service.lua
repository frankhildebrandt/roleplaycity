-- The workshop app on the server. Mechanics on duty and the server team change cars, and every change is logged.
local Shift = require("games.linden.jobs.shift")
local Collision = require("games.linden.vehicles.collision")
local Damage = require("games.linden.vehicles.damage")
local Power = require("games.linden.vehicles.power")
local Tuning = require("games.linden.vehicles.tuning")
local Logbook = require("games.linden.garage.logbook")
local Reach = require("games.linden.garage.reach")
local Registration = require("games.linden.vehicles.registration")
local Shelf = require("games.linden.garage.shelf")
local Wire = require("games.linden.records.wire")
local Text = require("games.linden.social.text")
local Garage = {}
Garage.__index = Garage

function Garage.new(sim, send, database)
    local fleet = sim.world.vehicles
    if database and fleet then Shelf.load(database, fleet) end
    return setmetatable({sim = sim, send = send, database = database, logbook = Logbook:new(database)}, Garage)
end

-- In which role somebody may work on cars. A server without a gateway knows no roles and lets everybody.
function Garage:role(player)
    if player.admin then return "admin" end
    if Shift.base(player) == 3 and Shift.may(player, "apps") then return "tuner" end
    return self.sim.open and "local" or nil
end

-- The whole log is for the server team and the ranks of the workshop with that right.
function Garage:reads(player)
    local role = self:role(player)
    return role ~= nil and (role ~= "tuner" or Shift.may(player, "log"))
end

-- Tell a tablet when its owner gains or loses the app.
function Garage:update()
    for _, player in pairs(self.sim.players) do
        local role = player.phone and self:role(player)
        local state = role and role .. (self:reads(player) and " log" or "") or nil
        if player.garage ~= state then
            player.garage = state
            self.send(player.id, "garage role " .. (state or "-"))
        end
    end
end

-- Write down what was done, and what a private car is like from now on.
local function note(self, player, car, action, before, after)
    local deeds = self.sim.world.deeds
    if deeds and deeds.road[car] then deeds:note(deeds.road[car]) end
    local driver = car.driver and car.driver ~= player.id and self.sim.players[car.driver]
    self.logbook:add({
        name = player.characterName or player.name, account = player.account, role = self:role(player), car = car.id,
        kind = car.kind, driver = driver and (driver.characterName or driver.name) or "", action = action,
        before = tostring(before), after = tostring(after), plate = Registration.read(car),
    })
end

local work = {}

-- The old code goes along, so two mechanics never overwrite each other unseen.
function work.fit(self, player, car, data)
    local before, code = data:match("^([%w_%-]+) ([%w_%-]+)$")
    if not before then return "invalid" end
    if before ~= car.code then return "changed" end
    local fit = Tuning.decode(car.spec, code)
    if not fit or code == before then return "invalid" end
    if Collision.blocked(self.sim.world.vehicles, car, car.x, car.y, car.z, car.yaw, fit) then return "space" end
    Tuning.apply(car, code)
    if self.database then Shelf.keep(self.database, car) end
    note(self, player, car, "fit", before, code)
end

local function percent(share) return math.floor(100 * share + 0.5) end

function work.fuel(self, player, car, data)
    local amount = data:match("^%d%d?%d?$") and tonumber(data)
    if not amount or amount > 100 or Power.spec(car).kind == "pedal" then return "invalid" end
    local before = percent(car.energy)
    if before == amount then return "same" end
    car.energy = amount / 100
    note(self, player, car, "fuel", before, amount)
end

function work.repair(self, player, car)
    if car.damage == 0 and car.dents == 0 and car.doors == 0 then return "same" end
    local before = percent(car.damage)
    Damage.repair(car)
    note(self, player, car, "repair", before, 0)
end

-- The workshop reads the log without the accounts. They would tell which figures belong to the same person.
local function log(self, player, place, entries, more)
    local rows, blind = {}, self:role(player) == "tuner"
    for i, entry in ipairs(entries) do
        rows[i] = self.logbook:row(blind and setmetatable({account = ""}, {__index = entry}) or entry)
    end
    self.send(player.id, "garage log " .. place .. " " .. (more and 1 or 0) .. (#rows > 0 and "\n" .. table.concat(Wire.fit(rows), "\n") or ""))
end

local reading = {}

function reading.car(self, player, data)
    local id, before = data:match("^(%d+) (%d+)$")
    local car = id and self.sim.world.vehicles.list[tonumber(id)]
    if not car then return "gone" end
    log(self, player, "car " .. data, self.logbook:of(car, tonumber(before)))
end

function reading.all(self, player, data)
    local before, text = data:match("^(%d+) ?(.*)$")
    if not self:reads(player) then return "rights" end
    if not before or text ~= "" and not Text.valid(text, 32) then return "invalid" end
    log(self, player, "all " .. data, self.logbook:search(text, tonumber(before), self:role(player) ~= "tuner"))
end

local function change(self, player, verb, data)
    local id, detail = data:match("^(%d+) ?(.*)$")
    local car = id and self.sim.world.vehicles.list[tonumber(id)]
    if not car or not Reach.near(self.sim.world, player, car) then return "far" end
    if not Reach.still(car) or player.state.ragdoll then return "busy" end
    return work[verb](self, player, car, detail)
end

-- Ask for the role again with every request, since a shift can end between two of them.
function Garage:receive(player, data)
    local verb, detail = data:match("^(%l+) ?(.*)$")
    local reason
    if not self:role(player) then reason = "rights"
    elseif work[verb] then reason = change(self, player, verb, detail)
    elseif reading[verb] then
        reason = reading[verb](self, player, detail)
        if not reason then return end
    else return end
    self.send(player.id, reason and "garage refused " .. reason or "garage done " .. verb)
end

return Garage
