local symbols = require("games.linden.symbols")
local Tuning = require("games.linden.vehicles.tuning")
local Windows = require("games.linden.vehicles.windows")
local Garage = {}
local travel = 3

-- Only a stopped driver can operate the roof. Both ends animate from a single reliable event.
function Garage.toggle(world, player, tick)
    local car = world.vehicles and world.vehicles:riding(player)
    if not car or car.driver ~= player.id or not car.spec.roof or car.speed ~= 0 then return end
    if car.changedAt and tick - car.changedAt < 60 * travel then return end
    car.open, car.changedAt = not car.open, tick
end

local function row(car, tick)
    local phase = car.changedAt and math.min(1, (tick - car.changedAt) / (60*travel)) or 1
    local roof = car.open and 32 + math.floor(phase * 31 + 0.5) or math.floor((1 - phase) * 31 + 0.5)
    return symbols[car.id] .. car.code .. symbols[roof] .. symbols[car.windows]
end

-- Keep the common motion packet untouched. Only a joining observer needs intermediate roof positions.
local function packet(tick, cars, initial)
    if not cars then return end
    local rows = {}
    for i, car in ipairs(cars) do rows[i] = row(car, tick) end
    return (initial and "obj GI" or "obj G") .. tick .. " " .. table.concat(rows)
end

function Garage.diff(sender, tick, joining)
    local changes, initial
    for _, car in ipairs(sender.fleet.list) do
        if car.code then
            local prior = sender.garage[car]
            local dirty = prior and (prior.code ~= car.code or prior.open ~= car.open or prior.windows ~= car.windows)
            if not prior then
                prior = {}
                sender.garage[car] = prior
            end
            prior.code, prior.open, prior.windows = car.code, car.open, car.windows
            if dirty then
                changes = changes or {}
                changes[#changes+1] = car
            end
            if joining and (car.code ~= Tuning.stock or car.open or car.windows ~= 0
                or car.changedAt and tick - car.changedAt < 60*travel) then
                initial = initial or {}
                initial[#initial+1] = car
            end
        end
    end
    return packet(tick, changes), packet(tick, initial, true)
end

function Garage.reset(cars)
    for _, car in pairs(cars) do
        if car.spec then
            Tuning.apply(car, Tuning.stock)
            car.roof, car.open, car.crank, car.preview = 0, nil, 0, nil
            car.windows, car.panes = 0, nil
        end
    end
end

function Garage.receive(receiver, data)
    if #data > 586 then return false end
    local initial, tick, rows = data:match("^obj G(I?)(%d+) ([%w_%-]+)$")
    if not tick or #tick > 12 or #rows % 9 ~= 0 then return false end
    local updates = {}
    for i = 1, #rows, 9 do
        local car = receiver.cars[symbols.index[rows:byte(i)]]
        local code, roof = rows:sub(i+1, i+6), symbols.index[rows:byte(i+7)]
        local windows = symbols.index[rows:byte(i+8)]
        if not car or updates[car] or not Tuning.decode(car.spec, code)
            or not roof or roof > 0 and not car.spec.roof
            or not windows or windows >= 2^car.spec.windows then return false end
        updates[car] = {code = code, roof = roof, windows = windows}
    end
    local applied = false
    tick = tonumber(tick)
    for car, state in pairs(updates) do
        if tick > (receiver.fittings[car] or -1) then
            receiver.fittings[car], applied = tick, true
            if car.code ~= state.code then Tuning.apply(car, state.code) end
            Windows.receive(receiver, car, state.windows, initial == "I")
            car.open, car.roof = state.roof >= 32, (state.roof % 32) / 31
            if car.spec.roof then receiver.roofs[car] = true end
        end
    end
    return applied
end

function Garage.update(receiver, dt)
    Windows.update(receiver, dt)
    for car in pairs(receiver.roofs) do
        car.roof = car.open and math.min(1, car.roof + dt/travel) or math.max(0, car.roof - dt/travel)
        if car.roof == (car.open and 1 or 0) then receiver.roofs[car] = nil end
    end
end

return Garage
