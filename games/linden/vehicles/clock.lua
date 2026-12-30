local Clock = {}

local function distance(from, to)
    return (to - from + 128) % 256 - 128
end

-- Count the forecast ticks of a driver on the server. The number says which of the driver's inputs the car has already
-- followed. It runs on by itself, and only a lasting lead or lag of the arriving stamps moves it.
function Clock.step(car, stamp)
    if stamp then
        local gap = car.clock and distance(car.clock, stamp - 1)
        if not gap or math.abs(gap) > 20 then
            car.clock, car.lead = (stamp - 1) % 256, 0
        else
            car.lead = car.lead * 0.95 + gap * 0.05
            if math.abs(car.lead) > 1 then
                car.clock, car.lead = car.clock + (car.lead > 0 and 1 or -1), 0
            end
        end
    end
    if car.clock then car.clock = (car.clock + 1) % 256 end
end

-- How many inputs the driver has given since the server's count.
function Clock.ahead(clock, stamp)
    return math.max(0, distance(clock, stamp))
end

return Clock
