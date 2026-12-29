local Chassis = require("games.linden.vehicles.chassis")
local mesh = require("games.linden.vehicles.articulation").mesh
local Zones = require("games.linden.vehicles.damage.zones")
local body = require("games.linden.vehicles.damage.body")
local Cycles = require("games.linden.vehicles.damage.cycles")
local Materials = require("games.linden.scenery.materials")
local palette = require("games.linden.palette").palette
local truck = require("games.linden.vehicles.transit").truck
local factory = {0x168083, 0xcc5032, 0xeaa53d, 0x415b9a}
local faces = {Zones.front, Zones.rear, Zones.left, Zones.right}
local cache = setmetatable({}, {__mode = "k"})

-- Keep at most one close and one simplified mesh per damaged face and active car.
local function parts(car, zone, stage, detail)
    local s = car.spec
    local entry = cache[car]
    if not entry or entry.spec ~= s then
        entry = {spec = s}
        cache[car] = entry
    end
    local paint = car.fit and palette[car.fit.paint] or s.paint or factory[car.model or 1]
    if s == truck and (zone == Zones.left or zone == Zones.right) then
        paint = car.fit and palette[car.fit.accent] or s.accent
    end
    local key = detail and zone or -zone
    local part = entry[key]
    if not part or part.stage ~= stage or part.paint ~= paint then
        part = {stage = stage, paint = paint}
        part.panel = mesh(s.cycle and Cycles.build or body, s, zone, stage, Materials.lacquer + paint, detail)
        if s.cycle and (zone == Zones.front or zone == Zones.rear) and stage > 1 then
            part.rim = mesh(Cycles.rim, s, zone, stage, paint, detail)
        end
        entry[key] = part
    end
    return part
end

local function draw(renderer, car, pitch, roll, zone, part)
    local s = car.spec
    local front = zone == Zones.front
    if s.cycle and front then
        local x, y, z = Chassis.mount(car, pitch, roll, 0, s.handleY, s.handleZ)
        renderer:draw(part.panel, x,y,z, car.yaw-car.steer,pitch,roll)
    else
        local y = Chassis.bodyY and Chassis.bodyY(car) or car.y
        renderer:draw(part.panel, car.x,y,car.z, car.yaw,pitch,roll)
    end
    if part.rim then
        local axle = front and -s.axle or s.axle
        local x, y, z
        if Chassis.hub then x,y,z = Chassis.hub(car, pitch, roll, 0, axle)
        else x,y,z = Chassis.mount(car, pitch, roll, 0, s.radius, axle) end
        local yaw = front and car.yaw-car.steer or car.yaw
        renderer:draw(part.rim, x,y,z, Chassis.swing(yaw, pitch, roll, car.wheel))
    end
end

return function(renderer, car, pitch, roll, level, shadow)
    local detail = level == 0 and not shadow
    local heavy = 10
    if (car.damage or 0) >= 1 then
        local worst = 0
        for _, zone in ipairs(faces) do worst = math.max(worst, Zones.read(car.dents, zone)) end
        heavy = math.min(heavy, worst)
    end
    for _, zone in ipairs(faces) do
        local amount = Zones.read(car.dents, zone)
        if amount > 0 and (detail or amount >= math.min(4, heavy)) then
            local stage = amount >= heavy and 3 or amount >= 4 and 2 or 1
            draw(renderer, car, pitch, roll, zone, parts(car, zone, stage, detail))
        end
    end
end
