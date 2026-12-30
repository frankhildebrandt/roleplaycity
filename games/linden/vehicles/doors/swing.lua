local Debris = require("games.linden.vehicles.doors.debris")
local Doors = require("games.linden.vehicles.doors")
local Hinges = require("games.linden.vehicles.doors.hinges")
local Swing = {}
local opening, closing = 0.42, 0.34

local function move(fleet, car, id, state, dt)
    local swing = car.swing
    local now = swing[id] or {time = 0, room = 1}
    swing[id] = now
    if state == Doors.open then
        if now.time == 0 then now.room = Hinges.room(fleet, car, id) end
        now.time = math.min(1, now.time + dt / opening)
    else
        now.time = math.max(0, now.time - dt / closing)
        if now.time == 0 then swing[id] = nil end
    end
end

-- How far a door stands open, from 0 to 1.
function Swing.amount(car, id)
    local now = car.swing and car.swing[id]
    if not now then return 0 end
    return now.room * now.time * now.time * (3 - 2 * now.time)
end

-- Let the drawn doors follow the state from the server. A lost one flies off, unless it was gone before we came.
function Swing.step(fleet, dt, fresh)
    for _, car in pairs(fleet.list) do
        local doors = car.doors or 0
        if doors ~= (car.shown or 0) or car.swing then
            car.swing = car.swing or {}
            for id = 1, #Doors.of(car.spec) do
                local state = Doors.read(car, id)
                if state == Doors.gone then
                    if not fresh and Doors.read({doors = car.shown}, id) ~= Doors.gone then Debris.throw(fleet, car, id) end
                    car.swing[id] = nil
                elseif state == Doors.open or car.swing[id] then move(fleet, car, id, state, dt) end
            end
            car.shown = doors
            if not next(car.swing) then car.swing = nil end
        end
    end
    Debris.step(fleet, dt)
end

return Swing
