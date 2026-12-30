local Crush = require("games.linden.vehicles.damage.crush")
local Doors = require("games.linden.vehicles.doors")
local Mesh = require("games.linden.vehicles.doors.mesh")
local Motion = require("games.linden.vehicles.doors.motion")
local Swing = require("games.linden.vehicles.doors.swing")
local Draw = {}

-- Whether the body has to be drawn in pieces. All cars with shut doors share one mesh.
function Draw.apart(car)
    if car.swing then return true end
    if (car.doors or 0) == 0 then return false end
    for id = 1, #Doors.of(car.spec) do
        if Doors.read(car, id) % 2 == 1 then return true end
    end
    return false
end

-- Separate the doors from a body that is not uploaded yet and fold them like the sheet metal around them.
function Draw.split(g, car, dents, bare)
    local parts = {}
    Mesh.split(g, car.spec, parts, bare)
    for id, part in ipairs(parts) do
        if part:vertexCount() == 0 then parts[id] = false
        else
            if dents > 0 then Crush.apply(part, car.spec, dents, car.id) end
            part:upload()
        end
    end
    return parts
end

function Draw.doors(renderer, parts, car, pitch, roll)
    for id, door in ipairs(Doors.of(car.spec)) do
        if parts[id] and Doors.read(car, id) ~= Doors.gone then
            renderer:draw(parts[id], Motion.place(car, door, Swing.amount(car, id), pitch, roll))
        end
    end
end

return Draw
