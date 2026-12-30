local Zones = {front = 1, rear = 16, left = 256, right = 4096}

-- Local -Z is forward. Measure closing speed and select the face in the same frame.
function Zones.project(car, nx, nz)
    local c, s = math.cos(car.yaw), math.sin(car.yaw)
    local right, forward = nx*c - nz*s, -nx*s - nz*c
    if math.abs(right) > math.abs(forward) then
        return forward, right < 0 and Zones.left or Zones.right
    end
    return forward, forward < 0 and Zones.rear or Zones.front
end

function Zones.read(dents, zone)
    return math.floor(dents / zone) % 16
end

-- A dent costs one lamp of that end first and dims the other one when it is crushed. Return the sides that still work.
function Zones.lamps(dents, zone)
    local dent = Zones.read(dents, zone)
    if dent < 4 then return {-1, 1}, 1 end
    return {zone == Zones.front and 1 or -1}, dent >= 10 and 0.4 or 1
end

-- Give a first scratch one visible step without rounding repeated minor contacts up to deep dents.
function Zones.add(car, zone, amount)
    local dents = car.dents or 0
    local before = Zones.read(dents, zone)
    local total = 15 * (car.damage or 0)
    local steps = math.floor(total + 15*amount + 0.5) - math.floor(total + 0.5)
    local after = math.min(15, math.max(1, before + steps))
    car.dents = dents + (after - before)*zone
end

return Zones
