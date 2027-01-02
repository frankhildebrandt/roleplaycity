local Corrections = require("engine.corrections")
local symbols = require("games.linden.symbols")
local Tuning = require("games.linden.vehicles.tuning")
local Condition = require("games.linden.replication.condition")
local Doors = require("games.linden.vehicles.doors")
local Garage = {}
local travel = 3
local head = Tuning.width + 3                        -- the number, the code and the roof
local tail = Condition.width + 2                      -- the condition and two symbols for up to six doors
local most = math.floor((1024 - 24) / (head + tail))

-- The same key switches an ambulance from nothing to its blue lights, to the horns as well and off again. Only a stopped
-- driver can operate the roof. Both ends animate from a single reliable event.
function Garage.toggle(world, player, tick)
    local car = world.vehicles and world.vehicles.list[player.state.car]
    if car and car.driver == player.id and car.spec.emergency then
        car.horn = ((car.horn or 0) + 1) % 3
        return
    end
    if not car or car.driver ~= player.id or not car.spec.roof or car.speed ~= 0 then return end
    if car.changedAt and tick - car.changedAt < 60 * travel then return end
    car.open, car.changedAt = not car.open, tick
end

-- The highest number of the roof or the horn, and how many states the doors of a model have together.
local function positions(spec)
    return spec.emergency and 2 or spec.roof and 63 or 0, 4^#Doors.of(spec)
end

-- Use the value only if the receivers accept it, since one refused car takes its whole packet along.
local function checked(car, field, value, valid, otherwise)
    if valid then return value end
    Corrections.tell(car, "car " .. car.id, field, value)
    return otherwise
end

local function row(car, tick)
    local phase = car.changedAt and math.max(0, math.min(1, (tick - car.changedAt) / (60*travel))) or 1
    local roof = car.spec.emergency and (car.horn or 0) or car.open and 32 + math.floor(phase * 31 + 0.5)
        or math.floor((1 - phase) * 31 + 0.5)
    roof = checked(car, "roof", roof, roof >= 0 and roof <= positions(car.spec), 0)
    local code = checked(car, "tuning", car.code, Tuning.decode(car.spec, car.code), Tuning.stock)
    return symbols[math.floor(car.id / 64)] .. symbols[car.id % 64] .. Tuning.pad(code) .. symbols[roof]
end

-- Keep the common motion packet untouched. Only a joining observer needs intermediate roof positions.
local function packet(tick, cars)
    local rows, extended = {}, false
    for _, car in ipairs(cars) do
        if Condition.sample(car) ~= Condition.new or (car.doors or 0) > 0 then extended = true break end
    end
    for i, car in ipairs(cars) do
        rows[i] = row(car, tick)
        if extended then
            local doors, _, states = car.doors or 0, positions(car.spec)
            doors = checked(car, "doors", doors, doors >= 0 and doors < states and doors % 1 == 0, 0)
            rows[i] = rows[i] .. Condition.write(Condition.sample(car)) .. symbols[math.floor(doors / 64)] .. symbols[doors % 64]
        end
    end
    return "obj G" .. tick .. " " .. (extended and "!" or "") .. table.concat(rows)
end

-- Keep the 1024-byte datagram limit even at full occupancy.
local function add(pages, car)
    local last = pages[#pages]
    if not last or #last == most then
        last = {}
        pages[#pages+1] = last
    end
    last[#last+1] = car
end

local function packets(tick, pages)
    if not pages then return end
    local result = {}
    for _, cars in ipairs(pages) do result[#result+1] = packet(tick, cars) end
    return result
end

function Garage.diff(sender, tick, joining)
    local changes, initial
    for _, car in pairs(sender.fleet.list) do
        if car.code then
            local prior = sender.garage[car]
            local condition = Condition.sample(car)
            local dirty = prior and (prior.code ~= car.code or prior.open ~= car.open or prior.condition ~= condition
                or prior.doors ~= (car.doors or 0) or prior.horn ~= (car.horn or 0))
                or not prior and car.temporary
            if not prior then
                prior = {}
                sender.garage[car] = prior
            end
            prior.code, prior.open, prior.condition, prior.doors = car.code, car.open, condition, car.doors or 0
            prior.horn = car.horn or 0
            if dirty then
                changes = changes or {}
                add(changes, car)
            end
            if joining and (condition ~= Condition.new or prior.doors > 0 or car.code ~= Tuning.stock or car.open
                or prior.horn > 0
                or car.changedAt and tick - car.changedAt < 60*travel) then
                initial = initial or {}
                add(initial, car)
            end
        end
    end
    return packets(tick, changes), packets(tick, initial)
end

function Garage.reset(cars)
    for _, car in pairs(cars) do
        if car.spec then
            Tuning.apply(car, Tuning.stock)
            Condition.apply(car, Condition.new)
            car.doors, car.swing, car.shown = 0, nil, nil
            car.rpm, car.gear, car.suspension, car.previousSpeed = 0, 0, nil, nil
            car.roof, car.open, car.crank, car.preview, car.horn = 0, nil, 0, nil, nil
        end
    end
end

function Garage.receive(receiver, data)
    if #data > 1024 then return false end
    local tick, tag, rows = data:match("^obj G(%d+) (!?)([%w_%-]+)$")
    local width = head + (tag == "!" and tail or 0)
    if not tick or #tick > 12 or #rows % width ~= 0 then return false end
    local updates = {}
    for i = 1, #rows, width do
        local car = receiver.cars[64 * symbols.index[rows:byte(i)] + symbols.index[rows:byte(i+1)]]
        local code, roof = Tuning.trim(rows:sub(i+2, i+Tuning.width+1)), symbols.index[rows:byte(i+head-1)]
        if not car or updates[car] or not Tuning.decode(car.spec, code) then return false end
        local highest, states = positions(car.spec)
        if not roof or roof > highest then return false end
        local condition, doors = Condition.new, 0
        if tag == "!" then
            condition = Condition.read(rows, i+head)
            local place = i + head + Condition.width
            doors = symbols.index[rows:byte(place)] * 64 + symbols.index[rows:byte(place+1)]
        end
        if not condition or doors >= states then return false end
        updates[car] = {code = code, roof = roof, condition = condition, doors = doors}
    end
    local applied = false
    tick = tonumber(tick)
    for car, state in pairs(updates) do
        if tick > (receiver.fittings[car] or -1) then
            receiver.fittings[car], applied = tick, true
            if car.code ~= state.code then Tuning.apply(car, state.code) end
            Condition.apply(car, state.condition)
            car.doors = state.doors
            if car.spec.emergency then car.horn = state.roof
            else car.open, car.roof = state.roof >= 32, (state.roof % 32) / 31 end
            if car.spec.roof then receiver.roofs[car] = true end
        end
    end
    return applied
end

function Garage.update(receiver, dt)
    for car in pairs(receiver.roofs) do
        car.roof = car.open and math.min(1, car.roof + dt/travel) or math.max(0, car.roof - dt/travel)
        if car.roof == (car.open and 1 or 0) then receiver.roofs[car] = nil end
    end
end

return Garage
