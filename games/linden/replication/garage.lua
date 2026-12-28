local symbols = require("games.linden.symbols")
local Tuning = require("games.linden.vehicles.tuning")
local Garage = {}
local travel = 3

-- Only a stopped driver can operate the roof. Both ends animate from a single reliable event.
function Garage.toggle(world, player, tick)
    local car = world.vehicles and world.vehicles.list[player.state.car]
    if not car or car.driver ~= player.id or not car.spec.roof or car.speed ~= 0 then return end
    if car.changedAt and tick - car.changedAt < 60 * travel then return end
    car.open, car.changedAt = not car.open, tick
end

local function row(car, tick)
    local phase = car.changedAt and math.min(1, (tick - car.changedAt) / (60*travel)) or 1
    local roof = car.open and 32 + math.floor(phase * 31 + 0.5) or math.floor((1 - phase) * 31 + 0.5)
    return symbols[car.id] .. car.code .. symbols[roof]
end

-- Keep the common motion packet untouched. Only a joining observer needs intermediate roof positions.
local function packet(tick, cars)
    if not cars then return end
    local rows = {}
    for i, car in ipairs(cars) do rows[i] = row(car, tick) end
    return "obj G" .. tick .. " " .. table.concat(rows)
end

function Garage.diff(sender, tick, joining)
    local changes, initial
    for _, car in ipairs(sender.fleet.list) do
        if car.code then
            local prior = sender.garage[car]
            local dirty = prior and (prior.code ~= car.code or prior.open ~= car.open)
            if not prior then
                prior = {}
                sender.garage[car] = prior
            end
            prior.code, prior.open = car.code, car.open
            if dirty then
                changes = changes or {}
                changes[#changes+1] = car
            end
            if joining and (car.code ~= Tuning.stock or car.open
                or car.changedAt and tick - car.changedAt < 60*travel) then
                initial = initial or {}
                initial[#initial+1] = car
            end
        end
    end
    return packet(tick, changes), packet(tick, initial)
end

function Garage.reset(cars)
    for _, car in pairs(cars) do
        if car.spec then
            Tuning.apply(car, Tuning.stock)
            car.roof, car.open, car.crank, car.preview = 0, nil, 0, nil
        end
    end
end

function Garage.receive(receiver, data)
    if #data > 524 then return false end
    local tick, rows = data:match("^obj G(%d+) ([%w_%-]+)$")
    if not tick or #tick > 12 or #rows % 8 ~= 0 then return false end
    local updates = {}
    for i = 1, #rows, 8 do
        local car = receiver.cars[symbols.index[rows:byte(i)]]
        local code, roof = rows:sub(i+1, i+6), symbols.index[rows:byte(i+7)]
        if not car or updates[car] or not Tuning.decode(car.spec, code)
            or not roof or roof > 0 and not car.spec.roof then return false end
        updates[car] = {code = code, roof = roof}
    end
    local applied = false
    tick = tonumber(tick)
    for car, state in pairs(updates) do
        if tick > (receiver.fittings[car] or -1) then
            receiver.fittings[car], applied = tick, true
            Tuning.apply(car, state.code)
            car.open, car.roof = state.roof >= 32, (state.roof % 32) / 31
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
